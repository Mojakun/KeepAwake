import Foundation

public enum AwakeSessionError: Error, Equatable {
    case invalidDuration
}

public final class AwakeSession {
    public private(set) var endDate: Date?
    public var isActive: Bool { blocker.isBlocking }
    public var onChange: (() -> Void)?

    private let blocker: SleepBlocker
    private let scheduler: Scheduler
    private let now: () -> Date
    private var pending: Cancellable?

    public init(blocker: SleepBlocker, scheduler: Scheduler, now: @escaping () -> Date = Date.init) {
        self.blocker = blocker
        self.scheduler = scheduler
        self.now = now
    }

    /// Called while already on, this only changes the deadline (sleep prevention is not interrupted).
    /// If starting fails and sleep prevention is not in effect, the end date and timer are cleared too, so the state is consistently off.
    public func activate(duration: TimeInterval?) throws {
        if let duration, duration <= 0 { throw AwakeSessionError.invalidDuration }
        do {
            try blocker.start()
        } catch {
            if !blocker.isBlocking && (endDate != nil || pending != nil) {
                cancelDeadline()
                endDate = nil
                onChange?()
            }
            throw error
        }
        endDate = duration.map { now().addingTimeInterval($0) }
        scheduleDeadline()
        onChange?()
    }

    public func deactivate() {
        cancelDeadline()
        endDate = nil
        blocker.stop()
        onChange?()
    }

    /// Timers stop while the Mac is asleep, so check the deadline against the clock again on wake
    public func recheckDeadline() {
        guard isActive, endDate != nil else { return }
        scheduleDeadline()
    }

    private func scheduleDeadline() {
        cancelDeadline()
        guard let end = endDate else { return }
        guard let remaining = AwakeState.remaining(until: end, now: now()) else {
            deactivate()
            return
        }
        pending = scheduler.schedule(after: remaining) { [weak self] in self?.deactivate() }
    }

    private func cancelDeadline() {
        pending?.cancel()
        pending = nil
    }
}
