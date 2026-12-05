import AppKit  // RunLoop.Mode.eventTracking
import Testing
@testable import KeepAwakeSystem

private func spin(_ seconds: TimeInterval) {
    RunLoop.current.run(until: Date().addingTimeInterval(seconds))
}

@Suite struct RunLoopSchedulerTests {
    @Test func firesAfterInterval() {
        let scheduler = RunLoopScheduler(runLoop: .current)
        var fired = false
        _ = scheduler.schedule(after: 0.05) { fired = true }
        #expect(!fired)
        spin(0.3)
        #expect(fired)
    }

    @Test func doesNotFireBeforeInterval() {
        let scheduler = RunLoopScheduler(runLoop: .current)
        var fired = false
        let task = scheduler.schedule(after: 5) { fired = true }
        defer { task.cancel() }
        spin(0.1)
        #expect(!fired)
    }

    @Test func cancelPreventsFiring() {
        let scheduler = RunLoopScheduler(runLoop: .current)
        var fired = false
        let task = scheduler.schedule(after: 0.05) { fired = true }
        task.cancel()
        spin(0.3)
        #expect(!fired)
    }

    @Test func firesOnlyOnce() {
        let scheduler = RunLoopScheduler(runLoop: .current)
        var count = 0
        _ = scheduler.schedule(after: 0.02) { count += 1 }
        spin(0.3)
        #expect(count == 1)
    }

    @Test func firesInEventTrackingMode() {
        // On the main thread AppKit adds eventTracking to the common modes; reproduce that here
        CFRunLoopAddCommonMode(CFRunLoopGetCurrent(), CFRunLoopMode(RunLoop.Mode.eventTracking.rawValue as CFString))
        let scheduler = RunLoopScheduler(runLoop: .current)
        var fired = false
        _ = scheduler.schedule(after: 0.05) { fired = true }
        let deadline = Date().addingTimeInterval(0.5)
        while !fired && Date() < deadline {
            RunLoop.current.run(mode: .eventTracking, before: deadline)
        }
        #expect(fired)
    }
}
