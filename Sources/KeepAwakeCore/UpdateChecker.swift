import Foundation

/// Finds out whether a newer release than the running app has been published.
///
/// Checks on launch and then about once a day while automatic checks are on. Timers stop while
/// the Mac is asleep, so `recheckSchedule()` is called on wake to catch up on a missed check.
/// Failures are silent for automatic checks; only `checkNow` reports them.
public final class UpdateChecker {
    public enum ManualResult: Equatable {
        case updateAvailable(Release)
        case upToDate
        /// GitHub asked for a pause; ask again after this time
        case rateLimited(until: Date)
        /// GitHub answered, but its latest release isn't one this app can read
        case unreadableRelease
        case failed
    }

    /// Time between automatic checks
    public static let interval: TimeInterval = 24 * 60 * 60
    /// Up to this much is added to each automatic check, so users don't all ask at the same moment
    public static let maxJitter: TimeInterval = 60 * 60
    /// Wait after a failed check before trying again
    public static let retryAfterFailure: TimeInterval = 60 * 60
    /// The longest rate-limit wait, whatever the server asks, so a bad answer can't stop checks for good
    public static let maxRateLimitWait: TimeInterval = 24 * 60 * 60
    /// How far the clock may move back after a wait is stored before the wait counts as bad
    static let clockSlack: TimeInterval = 60 * 60

    enum Key {
        static let automatic = "updateCheck.automatic"
        static let lastCheck = "updateCheck.lastCheck"
        static let etag = "updateCheck.etag"
        static let latestVersion = "updateCheck.latestVersion"
        static let latestURL = "updateCheck.latestURL"
        /// Set by a rate limit: no automatic check before this time, even after a relaunch
        static let notBefore = "updateCheck.notBefore"
    }

    public let currentVersion: SemanticVersion
    /// A release newer than the running app, if one was found
    public private(set) var availableUpdate: Release?

    private let fetcher: ReleaseFetcher
    private let scheduler: Scheduler
    private let store: KeyValueStore
    private let now: () -> Date
    private let jitter: () -> TimeInterval
    private var pending: Cancellable?
    /// When the scheduled check is due, so a wake doesn't move a retry or a rate-limit wait
    private var pendingDue: Date?
    private var isChecking = false
    private var waitingForResult: [(ManualResult) -> Void] = []

    public init(currentVersion: SemanticVersion, fetcher: ReleaseFetcher, scheduler: Scheduler,
                store: KeyValueStore, now: @escaping () -> Date = Date.init,
                jitter: @escaping () -> TimeInterval = { .random(in: 0...UpdateChecker.maxJitter) }) {
        self.currentVersion = currentVersion
        self.fetcher = fetcher
        self.scheduler = scheduler
        self.store = store
        self.now = now
        self.jitter = jitter
        // Show what the last check found until the next one answers
        if let cached = cachedRelease, cached.version > currentVersion {
            availableUpdate = cached
        }
    }

    /// On by default; turning it off stops the scheduled checks, turning it on checks if one is due
    public var checksAutomatically: Bool {
        get { store.object(forKey: Key.automatic) as? Bool ?? true }
        set {
            store.set(newValue, forKey: Key.automatic)
            if newValue { recheckSchedule() } else { cancelPending() }
        }
    }

    /// Call once on launch
    public func start() {
        guard checksAutomatically else { return }
        if let wait = rateLimitWait { schedule(after: wait) } else { check(completion: nil) }
    }

    /// Call on wake: checks now if a check is due, else waits for the rest of the interval
    public func recheckSchedule() {
        guard checksAutomatically, !isChecking else { return }
        // A last check in the future (the clock was wrong then) counts as now, so it can't push checks years away
        let lastCheck = (store.object(forKey: Key.lastCheck) as? Date).map { min($0, now()) }
        // A retry or rate-limit wait already scheduled keeps its time; otherwise a day after the last answer
        let due = pendingDue ?? lastCheck?.addingTimeInterval(Self.interval) ?? now()
        let notBefore = rateLimitWait.map { now().addingTimeInterval($0) } ?? .distantPast
        let remaining = max(due, notBefore).timeIntervalSince(now())
        if remaining <= 0 {
            check(completion: nil)
        } else {
            schedule(after: remaining)
        }
    }

    /// "Check for Updates…": always asks, and reports the result
    public func checkNow(completion: @escaping (ManualResult) -> Void) {
        check(completion: completion)
    }

    // MARK: - Checking

    private func check(completion: ((ManualResult) -> Void)?) {
        if !isChecking, let wait = rateLimitWait {
            // Still inside a rate-limit wait: don't ask GitHub, not even for a manual check
            if completion == nil { schedule(after: wait) }
            completion?(.rateLimited(until: now().addingTimeInterval(wait)))
            return
        }
        if let completion { waitingForResult.append(completion) }
        guard !isChecking else { return }
        isChecking = true
        cancelPending()
        // Only send the ETag when the release it belongs to is cached, so a 304 always has an answer
        let etag = cachedRelease == nil ? nil : store.object(forKey: Key.etag) as? String
        fetcher.fetchLatest(etag: etag) { [weak self] result in
            self?.finish(result)
        }
    }

    private func finish(_ fetched: ReleaseFetchResult) {
        isChecking = false
        var result = fetched
        // The page is opened in the browser, so check it whichever fetcher found it
        if case let .release(release, _) = result, !Release.isAllowedPage(release.pageURL) { result = .unusable }
        let manual: ManualResult
        switch result {
        case let .release(release, etag):
            store.set(etag, forKey: Key.etag)
            store.set(release.version.description, forKey: Key.latestVersion)
            store.set(release.pageURL.absoluteString, forKey: Key.latestURL)
            manual = found(release)
        case .notModified:
            if let cached = cachedRelease {
                manual = found(cached)
            } else {
                // Nothing to reuse: forget the ETag so the next check gets the release again
                store.set(nil, forKey: Key.etag)
                manual = .failed
                if checksAutomatically { schedule(after: Self.retryAfterFailure) }
            }
        case let .rateLimited(retryAfter):
            let asked = retryAfter.flatMap { $0.isFinite ? $0 : nil } ?? Self.retryAfterFailure
            let wait = min(max(asked, 60), Self.maxRateLimitWait)
            store.set(now().addingTimeInterval(wait), forKey: Key.notBefore)
            manual = .rateLimited(until: now().addingTimeInterval(wait))
            if checksAutomatically { schedule(after: wait) }
        case .unusable:
            // Asking again soon won't change the answer, so wait the usual interval
            store.set(now(), forKey: Key.lastCheck)
            manual = .unreadableRelease
            if checksAutomatically { schedule(after: Self.interval + jitter()) }
        case .failed:
            manual = .failed
            if checksAutomatically { schedule(after: Self.retryAfterFailure) }
        }
        let callbacks = waitingForResult
        waitingForResult = []
        callbacks.forEach { $0(manual) }
    }

    private func found(_ latest: Release) -> ManualResult {
        store.set(now(), forKey: Key.lastCheck)
        // GitHub answered, so any rate-limit wait is over
        store.set(nil, forKey: Key.notBefore)
        let update = latest.version > currentVersion ? latest : nil
        availableUpdate = update
        if checksAutomatically { schedule(after: Self.interval + jitter()) }
        return update.map(ManualResult.updateAvailable) ?? .upToDate
    }

    /// Seconds left of a rate-limit wait, if one is running
    private var rateLimitWait: TimeInterval? {
        guard let notBefore = store.object(forKey: Key.notBefore) as? Date else { return nil }
        let wait = notBefore.timeIntervalSince(now())
        // A wait longer than this app ever sets (plus some slack for the clock moving back) means
        // the clock was ahead when it was set, like a last check in the future. Forget it, or it
        // could hold back even manual checks for years, or come back once it is under a day.
        if wait > Self.maxRateLimitWait + Self.clockSlack {
            store.set(nil, forKey: Key.notBefore)
            return nil
        }
        return wait > 0 ? wait : nil
    }

    /// Read back from the settings, so the page gets the same check as one from the API
    private var cachedRelease: Release? {
        guard let v = store.object(forKey: Key.latestVersion) as? String,
              let version = SemanticVersion(v),
              let u = store.object(forKey: Key.latestURL) as? String,
              let url = URL(string: u), Release.isAllowedPage(url) else { return nil }
        return Release(version: version, pageURL: url)
    }

    // MARK: - Scheduling

    /// Never earlier than the end of a rate-limit wait
    private func schedule(after requested: TimeInterval) {
        let interval = max(requested, rateLimitWait ?? 0)
        cancelPending()
        pendingDue = now().addingTimeInterval(interval)
        pending = scheduler.schedule(after: interval) { [weak self] in
            self?.pending = nil
            self?.pendingDue = nil
            self?.check(completion: nil)
        }
    }

    private func cancelPending() {
        pending?.cancel()
        pending = nil
        pendingDue = nil
    }
}
