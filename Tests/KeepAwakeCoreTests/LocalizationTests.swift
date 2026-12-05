import Foundation
import Testing
@testable import KeepAwakeCore

/// Every value the app shows, through the public API
private let everyString: [String] = [
    Strings.statusOff, Strings.statusOnIndefinitely,
    Strings.statusOnUntilToday(time: "9:00"), Strings.statusOnUntilTomorrow(time: "9:00"),
    Strings.statusOnUntilDate(month: 12, day: 5, time: "9:00"), Strings.toolTipHint,
    Strings.menuTurnOff, Strings.menuKeepOnIndefinitely, Strings.menuTurnOnIndefinitely, Strings.menuTurnOnFor,
    Strings.menuDuration(minutes: 15), Strings.menuDuration(minutes: 60), Strings.menuDuration(minutes: 120),
    Strings.menuLaunchAtLogin, Strings.menuLaunchAtLoginNeedsApproval, Strings.menuQuit,
    Strings.menuUpdateAvailable(version: "1.2.0"), Strings.menuCheckForUpdates,
    Strings.menuCheckForUpdatesAutomatically,
    Strings.alertStartFailedTitle, Strings.alertLoginItemApprovalTitle, Strings.alertLoginItemApprovalMessage,
    Strings.alertLoginItemFailedTitle, Strings.alertUpdateAvailableTitle(version: "1.2.0"),
    Strings.alertUpdateAvailableMessage(currentVersion: "1.0.0"), Strings.alertViewRelease, Strings.alertLater,
    Strings.alertUpToDateTitle, Strings.alertUpToDateMessage(version: "1.0.0"),
    Strings.alertUpdateCheckFailedTitle, Strings.alertUpdateCheckFailedMessage,
    Strings.alertUpdateCheckRateLimitedMessage(retryTime: "9:00"), Strings.alertUnreadableReleaseMessage,
]

/// The placeholders of a format string as (position, type), so `%@ %@` equals `%1$@ %2$@`
private func placeholders(_ format: String) -> Set<String> {
    let regex = try! NSRegularExpression(pattern: #"%(?:(\d+)\$)?(@|ld)"#)
    var next = 0
    return Set(regex.matches(in: format, range: NSRange(format.startIndex..., in: format)).map { match in
        let position = Range(match.range(at: 1), in: format).map { Int(format[$0])! } ?? { next += 1; return next }()
        return "\(position):\(format[Range(match.range(at: 2), in: format)!])"
    })
}

@Suite struct LocalizationTests {
    private let english = Strings.table("en")

    @Test func englishIsTheSourceLanguage() {
        #expect(Strings.languages.contains("en"))
        #expect(!english.isEmpty)
    }

    @Test func everyStringHasText() {
        // A key missing from en.lproj would show up as the key itself
        for value in everyString {
            #expect(!value.isEmpty)
            #expect(english[value] == nil, "\(value) is a key without text")
        }
    }

    @Test func runsInEnglishWithoutAnAppBundle() {
        #expect(Strings.menuQuit == english["menu.quit"])
        #expect(Strings.menuDuration(minutes: 30) == "30 Minutes")
        #expect(Strings.statusOnUntilDate(month: 12, day: 5, time: "9:00") == "Sleep prevention: On (until 12/5 9:00)")
    }

    @Test func everyKeyIsUsed() {
        // Each key's text, with its placeholders, appears in what the app shows
        let shown = everyString.joined(separator: "\n")
        for (key, value) in english {
            // The longest piece of fixed text between placeholders, such as " Minutes" in "%ld Minutes"
            let fixedPart = value.replacingOccurrences(of: #"%(\d+\$)?(@|ld)"#, with: "\u{0}", options: .regularExpression)
                .components(separatedBy: "\u{0}").max { $0.count < $1.count }!
            #expect(shown.contains(fixedPart), "\(key) is not used")
        }
    }

    @Test func everyTranslationMatchesEnglish() {
        for language in Strings.languages where language != "en" {
            let table = Strings.table(language)
            #expect(Set(table.keys) == Set(english.keys), "\(language) has different keys from en")
            for (key, value) in table {
                #expect(!value.isEmpty, "\(language): \(key) is empty")
                if let source = english[key] {
                    #expect(placeholders(value) == placeholders(source),
                            "\(language): \(key) has different placeholders from en")
                }
            }
        }
    }

    @Test func placeholdersCompareByPosition() {
        #expect(placeholders("%@ at %ld") == placeholders("%1$@ at %2$ld"))
        #expect(placeholders("%2$ld %1$@") == placeholders("%@ %ld"))
        #expect(placeholders("%@") != placeholders("%ld"))
    }
}
