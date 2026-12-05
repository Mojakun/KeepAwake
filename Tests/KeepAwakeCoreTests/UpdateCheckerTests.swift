import Foundation
import Testing
@testable import KeepAwakeCore

private final class FakeFetcher: ReleaseFetcher {
    var requests: [String?] = []
    private var completions: [(ReleaseFetchResult) -> Void] = []

    func fetchLatest(etag: String?, completion: @escaping (ReleaseFetchResult) -> Void) {
        requests.append(etag)
        completions.append(completion)
    }

    /// Answers the oldest request still waiting
    func answer(_ result: ReleaseFetchResult) {
        completions.removeFirst()(result)
    }

    var waiting: Int { completions.count }
}

private final class FakeScheduler: Scheduler {
    final class Task: Cancellable {
        let interval: TimeInterval
        let action: () -> Void
        var cancelled = false
        init(_ interval: TimeInterval, _ action: @escaping () -> Void) { self.interval = interval; self.action = action }
        func cancel() { cancelled = true }
    }
    var tasks: [Task] = []
    var live: [Task] { tasks.filter { !$0.cancelled } }

    func schedule(after interval: TimeInterval, _ action: @escaping () -> Void) -> Cancellable {
        let t = Task(interval, action)
        tasks.append(t)
        return t
    }

    /// A fired timer is done, like a real one-shot timer
    func fireNext() {
        let t = live[0]
        t.cancelled = true
        t.action()
    }
}

private final class MemoryStore: KeyValueStore {
    var values: [String: Any] = [:]
    func object(forKey key: String) -> Any? { values[key] }
    func set(_ value: Any?, forKey key: String) { values[key] = value }
}

private final class Clock {
    var now = Date(timeIntervalSince1970: 1_800_000_000)
    func advance(_ s: TimeInterval) { now = now.addingTimeInterval(s) }
}

private let day = UpdateChecker.interval
private let pageURL = URL(string: "https://github.com/Mojakun/KeepAwake/releases/tag/v1.1.0")!

private func release(_ v: String) -> Release {
    Release(version: SemanticVersion(v)!, pageURL: pageURL)
}

private struct Env {
    let checker: UpdateChecker
    let fetcher: FakeFetcher
    let scheduler: FakeScheduler
    let store: MemoryStore
    let clock: Clock
}

private func make(current: String = "1.0.0", store: MemoryStore = MemoryStore(), jitter: TimeInterval = 0) -> Env {
    let fetcher = FakeFetcher(), scheduler = FakeScheduler(), clock = Clock()
    let checker = UpdateChecker(currentVersion: SemanticVersion(current)!, fetcher: fetcher, scheduler: scheduler,
                                store: store, now: { clock.now }, jitter: { jitter })
    return Env(checker: checker, fetcher: fetcher, scheduler: scheduler, store: store, clock: clock)
}

@Suite struct UpdateCheckerTests {
    // MARK: Launch and results

    @Test func checksOnLaunch() {
        let e = make()
        e.checker.start()
        #expect(e.fetcher.requests == [nil])
    }

    @Test func newerReleaseIsAvailable() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.release(release("1.1.0"), etag: "\"abc\""))
        #expect(e.checker.availableUpdate == release("1.1.0"))
    }

    @Test(arguments: ["1.0.0", "0.9.9"])
    func sameOrOlderReleaseIsNotAnUpdate(_ latest: String) {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.release(release(latest), etag: nil))
        #expect(e.checker.availableUpdate == nil)
    }

    @Test func nextCheckIsADayLaterPlusJitter() {
        let e = make(jitter: 1234)
        e.checker.start()
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        #expect(e.scheduler.live.map(\.interval) == [day + 1234])
    }

    @Test func scheduledCheckSendsTheETag() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.release(release("1.0.0"), etag: "\"abc\""))
        e.scheduler.fireNext()
        #expect(e.fetcher.requests == [nil, "\"abc\""])
    }

    @Test func notModifiedReusesTheCachedRelease() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.release(release("1.1.0"), etag: "\"abc\""))
        e.scheduler.fireNext()
        e.fetcher.answer(.notModified)
        #expect(e.checker.availableUpdate == release("1.1.0"))
        #expect(e.scheduler.live.count == 1)
    }

    @Test func cachedUpdateIsShownBeforeTheFirstAnswer() {
        let store = MemoryStore()
        let first = make(store: store)
        first.checker.start()
        first.fetcher.answer(.release(release("1.1.0"), etag: "\"abc\""))

        let relaunched = make(store: store)
        #expect(relaunched.checker.availableUpdate == release("1.1.0"))
        relaunched.checker.start()
        #expect(relaunched.fetcher.requests == ["\"abc\""])
    }

    @Test func cachedReleaseIsDroppedOnceTheAppIsUpToDate() {
        let store = MemoryStore()
        let old = make(current: "1.0.0", store: store)
        old.checker.start()
        old.fetcher.answer(.release(release("1.1.0"), etag: nil))

        let updated = make(current: "1.1.0", store: store)
        #expect(updated.checker.availableUpdate == nil)
    }

    // MARK: Failures

    @Test func failureRetriesInAnHourWithoutChangingTheState() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.failed)
        #expect(e.checker.availableUpdate == nil)
        #expect(e.scheduler.live.map(\.interval) == [UpdateChecker.retryAfterFailure])
    }

    @Test func rateLimitWaitsAsLongAsAsked() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.rateLimited(retryAfter: 5000))
        #expect(e.scheduler.live.map(\.interval) == [5000])
    }

    @Test func rateLimitWithoutATimeWaitsAnHour() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.rateLimited(retryAfter: nil))
        #expect(e.scheduler.live.map(\.interval) == [UpdateChecker.retryAfterFailure])
    }

    @Test func rateLimitNeverRetriesImmediately() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.rateLimited(retryAfter: 0))
        #expect(e.scheduler.live.map(\.interval) == [60])
    }

    @Test func rateLimitWaitIsCappedAtADay() {
        let e = make()
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        e.fetcher.answer(.rateLimited(retryAfter: 30 * day))
        #expect(result == .rateLimited(until: e.clock.now.addingTimeInterval(UpdateChecker.maxRateLimitWait)))
        #expect(e.scheduler.live.map(\.interval) == [UpdateChecker.maxRateLimitWait])
    }

    @Test(arguments: [TimeInterval.infinity, -.infinity, .nan])
    func rateLimitWithANonFiniteTimeWaitsAnHour(_ retryAfter: TimeInterval) {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.rateLimited(retryAfter: retryAfter))
        #expect(e.scheduler.live.map(\.interval) == [UpdateChecker.retryAfterFailure])
    }

    @Test func aRateLimitFarInTheFutureIsIgnored() {
        // Set while the clock was years ahead, then the clock was corrected
        let e = make()
        e.store.values[UpdateChecker.Key.notBefore] = e.clock.now.addingTimeInterval(5 * 365 * day)
        e.checker.start()
        #expect(e.fetcher.requests.count == 1)
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        // Manual checks ask GitHub again too
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        #expect(result == .upToDate)
    }

    @Test func aRateLimitFarInTheFutureIsForgotten() {
        // Two days ahead: once ignored, it must not come back when it gets under a day
        let e = make()
        e.store.values[UpdateChecker.Key.notBefore] = e.clock.now.addingTimeInterval(2 * day)
        e.checker.start()
        #expect(e.store.values[UpdateChecker.Key.notBefore] == nil)
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        e.clock.advance(day + 60)
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        #expect(result == .upToDate)
    }

    @Test func theLongestRateLimitSurvivesTheClockMovingBackALittle() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.rateLimited(retryAfter: 30 * day))
        e.clock.advance(-60)
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        #expect(e.fetcher.requests.count == 1)
        #expect(result == .rateLimited(until: e.clock.now.addingTimeInterval(UpdateChecker.maxRateLimitWait + 60)))
    }

    @Test func anAnswerEndsTheRateLimitWait() {
        let e = make()
        e.store.values[UpdateChecker.Key.notBefore] = e.clock.now.addingTimeInterval(-1)
        e.checker.start()
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        #expect(e.store.values[UpdateChecker.Key.notBefore] == nil)
    }

    @Test func aPageOutsideGitHubFromTheFetcherIsNotUsed() {
        let e = make()
        e.checker.start()
        let bad = Release(version: SemanticVersion("9.9.9")!, pageURL: URL(string: "file:///Applications/Calculator.app")!)
        e.fetcher.answer(.release(bad, etag: nil))
        #expect(e.checker.availableUpdate == nil)
        #expect(e.store.values[UpdateChecker.Key.latestURL] == nil)
    }

    @Test(arguments: ["https://github.com/Mojakun/KeepAwake/releases/tag/v1.1.0"])
    func aGitHubReleasePageIsAllowed(_ page: String) {
        #expect(Release.isAllowedPage(URL(string: page)!))
    }

    @Test(arguments: ["https://user@github.com/Mojakun/KeepAwake/releases",
                      "https://github.com:8443/Mojakun/KeepAwake/releases",
                      "https://github.com.example.com/Mojakun/KeepAwake/releases"])
    func aGitHubLookalikeIsNotAllowed(_ page: String) {
        #expect(!Release.isAllowedPage(URL(string: page)!))
    }

    @Test(arguments: ["file:///Applications/Calculator.app",
                      "http://github.com/Mojakun/KeepAwake/releases/tag/v9.9.9",
                      "https://example.com/releases/tag/v9.9.9",
                      "x-other-app://open"])
    func aCachedPageOutsideGitHubIsNotUsed(_ page: String) {
        // The settings can be written by any process of the user, not only this app
        let store = MemoryStore()
        store.values[UpdateChecker.Key.latestVersion] = "9.9.9"
        store.values[UpdateChecker.Key.latestURL] = page
        store.values[UpdateChecker.Key.etag] = "\"cached\""
        let e = make(store: store)
        #expect(e.checker.availableUpdate == nil)
        e.checker.start()
        // Not treated as cached, so no ETag is sent and a 304 can't bring the page back
        #expect(e.fetcher.requests == [nil])
    }

    @Test func notModifiedWithoutACacheForgetsTheETagAndRetries() {
        let e = make()
        e.store.values[UpdateChecker.Key.etag] = "\"stale\""
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        e.fetcher.answer(.notModified)
        #expect(result == .failed)
        #expect(e.store.values[UpdateChecker.Key.etag] == nil)
        #expect(e.scheduler.live.map(\.interval) == [UpdateChecker.retryAfterFailure])
    }

    @Test func unusableReleaseWaitsTheUsualInterval() {
        let e = make()
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        e.fetcher.answer(.unusable)
        #expect(result == .unreadableRelease)
        #expect(e.scheduler.live.map(\.interval) == [day])
    }

    @Test func manualCheckReportsARateLimit() {
        let e = make()
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        e.fetcher.answer(.rateLimited(retryAfter: 600))
        #expect(result == .rateLimited(until: e.clock.now.addingTimeInterval(600)))
    }

    @Test func manualCheckDuringARateLimitDoesNotAsk() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.rateLimited(retryAfter: 7200))
        e.clock.advance(1000)
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        #expect(e.fetcher.requests.count == 1)
        #expect(result == .rateLimited(until: e.clock.now.addingTimeInterval(6200)))
        // The automatic check stays at the end of the wait
        #expect(e.scheduler.live.map(\.interval) == [7200])
    }

    @Test func aLastCheckInTheFutureDoesNotPostponeChecks() {
        let e = make()
        e.store.values[UpdateChecker.Key.lastCheck] = e.clock.now.addingTimeInterval(5 * 365 * day)
        e.checker.checksAutomatically = false
        e.checker.checksAutomatically = true
        // Counted as checked just now: the next check is a day away, not years
        #expect(e.scheduler.live.map(\.interval) == [day])
    }

    @Test func rateLimitIsKeptAcrossARelaunch() {
        let store = MemoryStore()
        let first = make(store: store)
        first.checker.start()
        first.fetcher.answer(.rateLimited(retryAfter: 5000))

        let relaunched = make(store: store)
        relaunched.clock.now = first.clock.now.addingTimeInterval(1000)
        relaunched.checker.start()
        #expect(relaunched.fetcher.requests.isEmpty)
        #expect(relaunched.scheduler.live.map(\.interval) == [4000])
    }

    // MARK: Wake

    @Test func wakeBeforeADayWaitsForTheRest() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        e.clock.advance(day - 100)
        e.checker.recheckSchedule()
        #expect(e.fetcher.waiting == 0)
        #expect(e.scheduler.live.map(\.interval) == [100])
    }

    @Test func wakeAfterADayChecksNow() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        e.clock.advance(day + 1)
        e.checker.recheckSchedule()
        #expect(e.fetcher.requests.count == 2)
        #expect(e.scheduler.live.isEmpty)
    }

    @Test func wakeKeepsAFailureRetry() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        e.scheduler.fireNext()
        e.fetcher.answer(.failed)
        e.clock.advance(600)
        e.checker.recheckSchedule()
        #expect(e.fetcher.waiting == 0)
        #expect(e.scheduler.live.map(\.interval) == [UpdateChecker.retryAfterFailure - 600])
    }

    @Test func wakeRespectsARateLimitWait() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.rateLimited(retryAfter: 3 * 3600))
        e.clock.advance(3600)
        e.checker.recheckSchedule()
        #expect(e.fetcher.waiting == 0)
        #expect(e.scheduler.live.map(\.interval) == [TimeInterval(2 * 3600)])
    }

    @Test func wakeWithoutAnyAnswerYetChecks() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.failed)
        e.clock.advance(UpdateChecker.retryAfterFailure + 1)
        e.checker.recheckSchedule()
        #expect(e.fetcher.requests.count == 2)
    }

    @Test func wakeWhileCheckingDoesNothing() {
        let e = make()
        e.checker.start()
        e.checker.recheckSchedule()
        #expect(e.fetcher.requests.count == 1)
    }

    // MARK: Automatic checks off

    @Test func automaticChecksAreOnByDefault() {
        #expect(make().checker.checksAutomatically)
    }

    @Test func offSkipsLaunchAndWakeChecks() {
        let e = make()
        e.checker.checksAutomatically = false
        e.checker.start()
        e.checker.recheckSchedule()
        #expect(e.fetcher.requests.isEmpty)
        #expect(e.scheduler.live.isEmpty)
    }

    @Test func turningOffCancelsTheScheduledCheck() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        e.checker.checksAutomatically = false
        #expect(e.scheduler.live.isEmpty)
        #expect(e.store.values[UpdateChecker.Key.automatic] as? Bool == false)
    }

    @Test func turningOnChecksIfDue() {
        let e = make()
        e.checker.checksAutomatically = false
        e.checker.checksAutomatically = true
        #expect(e.fetcher.requests.count == 1)
    }

    @Test func manualCheckWorksWhenOffAndSchedulesNothing() {
        let e = make()
        e.checker.checksAutomatically = false
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        e.fetcher.answer(.release(release("1.1.0"), etag: nil))
        #expect(result == .updateAvailable(release("1.1.0")))
        #expect(e.scheduler.live.isEmpty)
    }

    // MARK: Manual checks

    @Test func manualCheckReportsUpToDate() {
        let e = make()
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        #expect(result == .upToDate)
    }

    @Test func manualCheckReportsFailure() {
        let e = make()
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        e.fetcher.answer(.failed)
        #expect(result == .failed)
    }

    @Test func manualCheckDuringAnAutomaticOneSharesItsAnswer() {
        let e = make()
        e.checker.start()
        var result: UpdateChecker.ManualResult?
        e.checker.checkNow { result = $0 }
        #expect(e.fetcher.requests.count == 1)
        e.fetcher.answer(.release(release("1.1.0"), etag: nil))
        #expect(result == .updateAvailable(release("1.1.0")))
    }

    @Test func manualCheckReplacesTheScheduledOne() {
        let e = make()
        e.checker.start()
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        e.checker.checkNow { _ in }
        e.fetcher.answer(.release(release("1.0.0"), etag: nil))
        #expect(e.scheduler.live.count == 1)
    }
}
