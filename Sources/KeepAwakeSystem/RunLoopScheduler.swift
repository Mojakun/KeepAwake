import Foundation
import KeepAwakeCore

/// Registered in the common modes so timers also fire while a menu or modal is open
public struct RunLoopScheduler: Scheduler {
    private let runLoop: RunLoop

    public init(runLoop: RunLoop = .main) {
        self.runLoop = runLoop
    }

    public func schedule(after interval: TimeInterval, _ action: @escaping () -> Void) -> Cancellable {
        let timer = Timer(timeInterval: interval, repeats: false) { _ in action() }
        runLoop.add(timer, forMode: .common)
        return TimerCancellable(timer: timer)
    }
}

private struct TimerCancellable: Cancellable {
    let timer: Timer
    func cancel() { timer.invalidate() }
}
