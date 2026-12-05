import Foundation
import Testing
@testable import KeepAwakeCore

/// Don't depend on the time zone of the machine running the tests
private let tokyo: Calendar = {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    return c
}()

private func date(_ y: Int, _ mo: Int, _ d: Int, _ h: Int, _ mi: Int) -> Date {
    tokyo.date(from: DateComponents(year: y, month: mo, day: d, hour: h, minute: mi))!
}

@Suite struct StatusTextTests {
    let now = date(2026, 12, 5, 14, 0)

    @Test func off() {
        #expect(AwakeState.statusText(isActive: false, endDate: nil, now: now, calendar: tokyo) == "Sleep prevention: Off")
    }

    @Test func offIgnoresEndDate() {
        let end = date(2026, 12, 5, 15, 0)
        #expect(AwakeState.statusText(isActive: false, endDate: end, now: now, calendar: tokyo) == "Sleep prevention: Off")
    }

    @Test func indefinite() {
        #expect(AwakeState.statusText(isActive: true, endDate: nil, now: now, calendar: tokyo) == "Sleep prevention: On (indefinitely)")
    }

    @Test func sameDay() {
        let end = date(2026, 12, 5, 15, 5)
        #expect(AwakeState.statusText(isActive: true, endDate: end, now: now, calendar: tokyo) == "Sleep prevention: On (until 15:05)")
    }

    @Test func tomorrow() {
        let late = date(2026, 12, 5, 23, 30)
        let end = date(2026, 12, 6, 7, 30)
        #expect(AwakeState.statusText(isActive: true, endDate: end, now: late, calendar: tokyo) == "Sleep prevention: On (until tomorrow 07:30)")
    }

    @Test func afterMidnightDropsTomorrow() {
        let end = date(2026, 12, 6, 2, 0)
        let afterMidnight = date(2026, 12, 6, 0, 30)
        #expect(AwakeState.statusText(isActive: true, endDate: end, now: afterMidnight, calendar: tokyo) == "Sleep prevention: On (until 02:00)")
    }

    @Test func monthBoundaryIsTomorrow() {
        let late = date(2026, 12, 31, 22, 0)
        let end = date(2027, 1, 1, 2, 0)
        #expect(AwakeState.statusText(isActive: true, endDate: end, now: late, calendar: tokyo) == "Sleep prevention: On (until tomorrow 02:00)")
    }

    @Test func twoOrMoreDaysShowsDay() {
        let end = date(2026, 12, 8, 9, 0)
        #expect(AwakeState.statusText(isActive: true, endDate: end, now: now, calendar: tokyo) == "Sleep prevention: On (until 12/8 09:00)")
    }
}

@Suite struct RemainingTests {
    let now = date(2026, 12, 5, 14, 0)

    @Test func future() {
        #expect(AwakeState.remaining(until: now.addingTimeInterval(90), now: now) == 90)
    }

    @Test func past() {
        #expect(AwakeState.remaining(until: now.addingTimeInterval(-1), now: now) == nil)
    }

    @Test func exactlyNow() {
        #expect(AwakeState.remaining(until: now, now: now) == nil)
    }
}

@Suite struct OpensMenuTests {
    @Test(arguments: [
        (false, false, false, false), // Plain left click toggles
        (true, false, false, true),   // Right click
        (false, true, false, true),   // Option-click
        (false, false, true, true),   // Control-click
    ])
    func click(isRight: Bool, option: Bool, control: Bool, expected: Bool) {
        #expect(AwakeState.opensMenu(isRightClick: isRight, option: option, control: control) == expected)
    }
}

@Suite struct DeadlineDayTests {
    let now = date(2026, 12, 5, 14, 0)

    @Test func today() {
        #expect(AwakeState.deadlineDay(for: date(2026, 12, 5, 23, 59), now: now, calendar: tokyo) == .today)
    }

    @Test func pastIsTreatedAsToday() {
        #expect(AwakeState.deadlineDay(for: date(2026, 12, 4, 10, 0), now: now, calendar: tokyo) == .today)
    }

    @Test func tomorrowJustAfterMidnight() {
        #expect(AwakeState.deadlineDay(for: date(2026, 12, 6, 0, 0), now: now, calendar: tokyo) == .tomorrow)
    }

    @Test func dayAfterTomorrow() {
        #expect(AwakeState.deadlineDay(for: date(2026, 12, 7, 0, 0), now: now, calendar: tokyo)
                == .later(month: 12, day: 7))
    }

    @Test func nextYear() {
        #expect(AwakeState.deadlineDay(for: date(2027, 1, 2, 9, 0), now: date(2026, 12, 31, 9, 0), calendar: tokyo)
                == .later(month: 1, day: 2))
    }
}

@Suite struct TimeStringTests {
    @Test(arguments: [
        ((0, 0), "00:00"),
        ((9, 5), "09:05"),
        ((23, 59), "23:59"),
    ])
    func format(hm: (Int, Int), expected: String) {
        #expect(AwakeState.timeString(date(2026, 12, 5, hm.0, hm.1), calendar: tokyo) == expected)
    }

    @Test func usesCalendarTimeZone() {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        #expect(AwakeState.timeString(date(2026, 12, 5, 9, 0), calendar: utc) == "00:00")
    }
}
