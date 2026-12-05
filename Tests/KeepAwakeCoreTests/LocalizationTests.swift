import Foundation
import Testing
@testable import KeepAwakeCore

/// What the app shows for each key, through the public API
private let shownByKey: [String: String] = [
    "status.off": Strings.statusOff,
    "status.onIndefinitely": Strings.statusOnIndefinitely,
    "status.onUntilToday": Strings.statusOnUntilToday(time: "9:00"),
    "status.onUntilTomorrow": Strings.statusOnUntilTomorrow(time: "9:00"),
    "status.onUntilDate": Strings.statusOnUntilDate(month: 12, day: 5, time: "9:00"),
    "toolTip.hint": Strings.toolTipHint,
    "menu.turnOff": Strings.menuTurnOff,
    "menu.keepOnIndefinitely": Strings.menuKeepOnIndefinitely,
    "menu.turnOnIndefinitely": Strings.menuTurnOnIndefinitely,
    "menu.turnOnFor": Strings.menuTurnOnFor,
    "menu.duration.minutes": Strings.menuDuration(minutes: 15),
    "menu.duration.oneHour": Strings.menuDuration(minutes: 60),
    "menu.duration.hours": Strings.menuDuration(minutes: 120),
    "menu.launchAtLogin": Strings.menuLaunchAtLogin,
    "menu.launchAtLoginNeedsApproval": Strings.menuLaunchAtLoginNeedsApproval,
    "menu.quit": Strings.menuQuit,
    "menu.updateAvailable": Strings.menuUpdateAvailable(version: "1.2.0"),
    "menu.checkForUpdates": Strings.menuCheckForUpdates,
    "menu.checkForUpdatesAutomatically": Strings.menuCheckForUpdatesAutomatically,
    "alert.startFailed.title": Strings.alertStartFailedTitle,
    "alert.loginItemApproval.title": Strings.alertLoginItemApprovalTitle,
    "alert.loginItemApproval.message": Strings.alertLoginItemApprovalMessage,
    "alert.loginItemFailed.title": Strings.alertLoginItemFailedTitle,
    "alert.updateAvailable.title": Strings.alertUpdateAvailableTitle(version: "1.2.0"),
    "alert.updateAvailable.message": Strings.alertUpdateAvailableMessage(currentVersion: "1.0.0"),
    "alert.viewRelease": Strings.alertViewRelease,
    "alert.later": Strings.alertLater,
    "alert.upToDate.title": Strings.alertUpToDateTitle,
    "alert.upToDate.message": Strings.alertUpToDateMessage(version: "1.0.0"),
    "alert.updateCheckFailed.title": Strings.alertUpdateCheckFailedTitle,
    "alert.updateCheckFailed.message": Strings.alertUpdateCheckFailedMessage,
    "alert.updateCheckRateLimited.message": Strings.alertUpdateCheckRateLimitedMessage(retryTime: "9:00"),
    "alert.unreadableRelease.message": Strings.alertUnreadableReleaseMessage,
    "menu.language": Strings.menuLanguage,
    "menu.language.sameAsSystem": Strings.menuLanguageSameAsSystem,
    "alert.restartForLanguage.title": Strings.alertRestartForLanguageTitle,
    "alert.restartForLanguage.message": Strings.alertRestartForLanguageMessage,
    "alert.restartForLanguage.whileOn.message": Strings.alertRestartForLanguageWhileOnMessage,
    "alert.restartNow": Strings.alertRestartNow,
]

/// The arguments each format above was given, to rebuild the expected text
private let argumentsByKey: [String: [CVarArg]] = [
    "status.onUntilToday": ["9:00"], "status.onUntilTomorrow": ["9:00"], "status.onUntilDate": [12, 5, "9:00"],
    "menu.duration.minutes": [15], "menu.duration.hours": [2], "menu.updateAvailable": ["1.2.0"],
    "alert.updateAvailable.title": ["1.2.0"], "alert.updateAvailable.message": ["1.0.0"],
    "alert.upToDate.message": ["1.0.0"], "alert.updateCheckRateLimited.message": ["9:00"],
]

/// The placeholders of a format string as "position:type", so `%@ %@` equals `%1$@ %2$@`.
/// `%%` is a literal percent sign; any other use of `%` is reported as "invalid".
private func placeholders(_ format: String) -> [String] {
    let regex = try! NSRegularExpression(pattern: #"%(%|(?:(\d+)\$)?(@|ld)?)"#)
    var next = 0
    return regex.matches(in: format, range: NSRange(format.startIndex..., in: format)).compactMap { match in
        if Range(match.range(at: 1), in: format).map({ format[$0] }) == "%" { return nil }
        guard let type = Range(match.range(at: 3), in: format).map({ format[$0] }) else { return "invalid" }
        let position = Range(match.range(at: 2), in: format).map { Int(format[$0])! } ?? { next += 1; return next }()
        return "\(position):\(type)"
    }.sorted()
}

@Suite struct LocalizationTests {
    private let english = Strings.table("en")

    @Test func englishIsTheSourceLanguage() {
        #expect(Strings.languages.contains("en"))
        #expect(!english.isEmpty)
    }

    @Test func everyKeyIsShownThroughTheAPI() {
        // A key used in code but missing from en.lproj, or one in en.lproj nothing shows
        #expect(Set(shownByKey.keys) == Set(english.keys))
    }

    @Test func showsTheEnglishText() throws {
        for (key, shown) in shownByKey {
            let source = try #require(english[key], "\(key) has no English text")
            let arguments = argumentsByKey[key] ?? []
            let expected = arguments.isEmpty ? source
                : String(format: source, locale: Locale(identifier: "en"), arguments: arguments)
            #expect(shown == expected, "\(key)")
        }
    }

    @Test func englishUsesOnlySupportedPlaceholders() {
        for (key, value) in english {
            #expect(!placeholders(value).contains("invalid"), "\(key)")
        }
    }

    @Test func runsInEnglishWithoutAnAppBundle() {
        #expect(Strings.language == "en")
        #expect(Strings.menuDuration(minutes: 30) == "30 Minutes")
        #expect(Strings.statusOnUntilDate(month: 12, day: 5, time: "9:00") == "Sleep prevention: On (until 12/5 9:00)")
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

    @Test func languagesAreNamedInTheirOwnLanguage() {
        #expect(Strings.languageName("ja") == "日本語")
        #expect(Strings.languageName("de") == "Deutsch")
        #expect(Strings.languageName("en") == "English")
        // Capitalized for the menu, even where the name is lowercase in running text
        #expect(Strings.languageName("fr").hasPrefix("F"))
        for language in Strings.languages {
            #expect(Strings.languageName(language) != language, "\(language) has no name")
        }
    }

    @Test func placeholdersCompareByPosition() {
        #expect(placeholders("%@ at %ld") == placeholders("%1$@ at %2$ld"))
        #expect(placeholders("%2$ld %1$@") == placeholders("%@ %ld"))
        #expect(placeholders("%@") != placeholders("%ld"))
        #expect(placeholders("100%% of %@") == ["1:@"])
        #expect(placeholders("%1$s") == ["invalid"])
        #expect(placeholders("100% done") == ["invalid"])
    }
}
