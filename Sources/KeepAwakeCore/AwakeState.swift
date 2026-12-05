import Foundation

public enum AwakeState {
    /// Which day the deadline falls on, relative to today. Kept separate from the text so the wording can be localized.
    public enum DeadlineDay: Equatable {
        case today
        case tomorrow
        case later(month: Int, day: Int)
    }

    public static func statusText(isActive: Bool, endDate: Date?, now: Date = Date(),
                                  calendar: Calendar = .current) -> String {
        guard isActive else { return Strings.statusOff }
        guard let end = endDate else { return Strings.statusOnIndefinitely }
        let time = timeString(end, calendar: calendar)
        switch deadlineDay(for: end, now: now, calendar: calendar) {
        case .today: return Strings.statusOnUntilToday(time: time)
        case .tomorrow: return Strings.statusOnUntilTomorrow(time: time)
        case let .later(month, day): return Strings.statusOnUntilDate(month: month, day: day, time: time)
        }
    }

    public static func remaining(until endDate: Date, now: Date = Date()) -> TimeInterval? {
        let r = endDate.timeIntervalSince(now)
        return r > 0 ? r : nil
    }

    /// Control-click is included because trackpad users use it as a secondary click
    public static func opensMenu(isRightClick: Bool, option: Bool, control: Bool) -> Bool {
        isRightClick || option || control
    }

    /// A deadline in the past counts as today
    static func deadlineDay(for end: Date, now: Date, calendar: Calendar) -> DeadlineDay {
        let today = calendar.startOfDay(for: now)
        let endDay = calendar.startOfDay(for: end)
        let days = calendar.dateComponents([.day], from: today, to: endDay).day ?? 0
        switch days {
        case ...0: return .today
        case 1: return .tomorrow
        default:
            let c = calendar.dateComponents([.month, .day], from: end)
            return .later(month: c.month ?? 0, day: c.day ?? 0)
        }
    }

    static func timeString(_ date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0)
    }
}
