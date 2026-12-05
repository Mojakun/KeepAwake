import Foundation
import Testing
@testable import KeepAwakeCore


private struct StartFailed: Error {}

private final class FakeBlocker: SleepBlocker {
    var isBlocking = false
    var startCount = 0
    var stopCount = 0
    var failNextStart = false

    func start() throws {
        if failNextStart { failNextStart = false; throw StartFailed() }
        if !isBlocking { startCount += 1 }
        isBlocking = true
    }

    func stop() {
        if isBlocking { stopCount += 1 }
        isBlocking = false
    }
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

    func fire(_ task: Task) { if !task.cancelled { task.action() } }
}

private final class Clock {
    var now = Date(timeIntervalSince1970: 1_800_000_000)
    func advance(_ s: TimeInterval) { now = now.addingTimeInterval(s) }
}

private func makeSession() -> (AwakeSession, FakeBlocker, FakeScheduler, Clock) {
    let blocker = FakeBlocker(), scheduler = FakeScheduler(), clock = Clock()
    let session = AwakeSession(blocker: blocker, scheduler: scheduler, now: { clock.now })
    return (session, blocker, scheduler, clock)
}


@Suite struct AwakeSessionTests {
    @Test func initiallyOff() {
        let (session, _, _, _) = makeSession()
        #expect(!session.isActive)
        #expect(session.endDate == nil)
    }

    @Test func activateIndefinite() throws {
        let (session, blocker, scheduler, _) = makeSession()
        try session.activate(duration: nil)
        #expect(session.isActive)
        #expect(session.endDate == nil)
        #expect(blocker.startCount == 1)
        #expect(scheduler.tasks.isEmpty)
    }

    @Test func activateTimedSetsDeadline() throws {
        let (session, _, scheduler, clock) = makeSession()
        try session.activate(duration: 3600)
        #expect(session.endDate == clock.now.addingTimeInterval(3600))
        #expect(scheduler.live.count == 1)
        #expect(scheduler.live.first?.interval == 3600)
    }

    @Test func deadlineFiresDeactivates() throws {
        let (session, blocker, scheduler, _) = makeSession()
        try session.activate(duration: 60)
        scheduler.fire(scheduler.tasks[0])
        #expect(!session.isActive)
        #expect(session.endDate == nil)
        #expect(blocker.stopCount == 1)
    }

    @Test func deactivateCancelsDeadline() throws {
        let (session, blocker, scheduler, _) = makeSession()
        try session.activate(duration: 60)
        session.deactivate()
        #expect(!session.isActive)
        #expect(scheduler.live.isEmpty)
        #expect(blocker.stopCount == 1)
    }

    @Test func switchTimedToIndefiniteKeepsBlocking() throws {
        let (session, blocker, scheduler, _) = makeSession()
        try session.activate(duration: 1800)
        try session.activate(duration: nil)
        #expect(session.isActive)
        #expect(session.endDate == nil)
        #expect(blocker.startCount == 1)
        #expect(blocker.stopCount == 0)
        #expect(scheduler.live.isEmpty)
    }

    @Test func oldDeadlineIsCancelledOnSwitch() throws {
        let (session, _, scheduler, _) = makeSession()
        try session.activate(duration: 60)
        let old = scheduler.tasks[0]
        try session.activate(duration: 3600)
        scheduler.fire(old)
        #expect(session.isActive)
        #expect(scheduler.live.count == 1)
        #expect(scheduler.live.first?.interval == 3600)
    }

    @Test func startFailureWhenOffStaysOff() {
        let (session, blocker, _, _) = makeSession()
        blocker.failNextStart = true
        #expect(throws: StartFailed.self) { try session.activate(duration: nil) }
        #expect(!session.isActive)
    }

    @Test func startFailureWhileBlockingKeepsState() throws {
        let (session, blocker, scheduler, _) = makeSession()
        try session.activate(duration: 600)
        let endBefore = session.endDate
        blocker.failNextStart = true
        // FakeBlocker can fail even when already started (the real start does nothing in that case)
        #expect(throws: StartFailed.self) { try session.activate(duration: nil) }
        #expect(session.isActive)
        #expect(session.endDate == endBefore)
        #expect(scheduler.live.count == 1)
    }

    @Test func startFailureAfterBlockLostBecomesOff() throws {
        let (session, blocker, scheduler, _) = makeSession()
        try session.activate(duration: 600)
        var changes = 0
        session.onChange = { changes += 1 }
        blocker.isBlocking = false  // The real assertion was lost
        blocker.failNextStart = true
        #expect(throws: StartFailed.self) { try session.activate(duration: nil) }
        #expect(!session.isActive)
        #expect(session.endDate == nil)
        #expect(scheduler.live.isEmpty)
        #expect(changes == 1)
    }

    @Test(arguments: [0.0, -60.0])
    func invalidDurationIsRejected(duration: TimeInterval) {
        let (session, blocker, _, _) = makeSession()
        var changes = 0
        session.onChange = { changes += 1 }
        #expect(throws: AwakeSessionError.invalidDuration) { try session.activate(duration: duration) }
        #expect(!session.isActive)
        #expect(blocker.startCount == 0)
        #expect(changes == 0)
    }

    @Test func recheckAfterDeadlineDeactivates() throws {
        let (session, blocker, _, clock) = makeSession()
        try session.activate(duration: 3600)
        clock.advance(7200)
        session.recheckDeadline()
        #expect(!session.isActive)
        #expect(blocker.stopCount == 1)
    }

    @Test func recheckBeforeDeadlineReschedules() throws {
        let (session, _, scheduler, clock) = makeSession()
        try session.activate(duration: 3600)
        clock.advance(1000)
        session.recheckDeadline()
        #expect(session.isActive)
        #expect(scheduler.tasks[0].cancelled)
        #expect(scheduler.live.count == 1)
        #expect(scheduler.live.first?.interval == 2600)
    }

    @Test func recheckIndefiniteDoesNothing() throws {
        let (session, _, scheduler, clock) = makeSession()
        try session.activate(duration: nil)
        clock.advance(100_000)
        session.recheckDeadline()
        #expect(session.isActive)
        #expect(scheduler.tasks.isEmpty)
    }

    @Test func recheckWhenOffDoesNothing() {
        let (session, _, scheduler, _) = makeSession()
        session.recheckDeadline()
        #expect(!session.isActive)
        #expect(scheduler.tasks.isEmpty)
    }

    @Test func onChangeIsCalled() throws {
        let (session, _, _, _) = makeSession()
        var count = 0
        session.onChange = { count += 1 }
        try session.activate(duration: 60)
        session.deactivate()
        #expect(count == 2)
    }
}
