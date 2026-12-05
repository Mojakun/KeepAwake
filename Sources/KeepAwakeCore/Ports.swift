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
