import Foundation

public protocol SleepBlocker: AnyObject {
    var isBlocking: Bool { get }
    /// Does nothing if already started
    func start() throws
    /// Does nothing if not started
    func stop()
}

public protocol Scheduler {
    func schedule(after interval: TimeInterval, _ action: @escaping () -> Void) -> Cancellable
}

public protocol Cancellable {
    func cancel()
}

// MARK: - Update checks

/// A published release on GitHub
public struct Release: Equatable, Sendable {
    public let version: SemanticVersion
    public let pageURL: URL

    public init(version: SemanticVersion, pageURL: URL) {
        self.version = version
        self.pageURL = pageURL
    }

    /// The app opens a release's page in the browser, so only https pages on github.com are accepted,
    /// both from the API and when read back from the settings
    public static func isAllowedPage(_ url: URL) -> Bool {
        url.scheme == "https" && url.host == "github.com" && url.user == nil && url.port == nil
    }
}

public enum ReleaseFetchResult: Equatable, Sendable {
    /// The latest release, with the ETag to send next time
    case release(Release, etag: String?)
    /// Nothing changed since the ETag that was sent
    case notModified
    /// The server asked to wait; `retryAfter` in seconds, if it said how long
    case rateLimited(retryAfter: TimeInterval?)
    /// The server answered, but the latest release can't be used (e.g. its tag isn't MAJOR.MINOR.PATCH)
    case unusable
    case failed
}

public protocol ReleaseFetcher {
    /// Calls `completion` once, on the main thread
    func fetchLatest(etag: String?, completion: @escaping (ReleaseFetchResult) -> Void)
}

/// Where small settings are kept (UserDefaults in the app)
public protocol KeyValueStore: AnyObject {
    func object(forKey key: String) -> Any?
    func set(_ value: Any?, forKey key: String)
}
