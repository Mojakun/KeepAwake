import Foundation

/// Every piece of user-facing text in the app.
///
/// The text itself lives in `Resources/<language>.lproj/Localizable.strings`; English (`en`)
/// is the source. Each entry is a complete phrase with placeholders; never build a sentence by
/// concatenating entries, because word order differs between languages.
public enum Strings {
    // MARK: Status (menu header and tooltip)

    public static var statusOff: String { text("status.off") }
    public static var statusOnIndefinitely: String { text("status.onIndefinitely") }
    public static func statusOnUntilToday(time: String) -> String {
        format("status.onUntilToday", time)
    }
    public static func statusOnUntilTomorrow(time: String) -> String {
        format("status.onUntilTomorrow", time)
    }
    public static func statusOnUntilDate(month: Int, day: Int, time: String) -> String {
        format("status.onUntilDate", month, day, time)
    }

    public static var toolTipHint: String { text("toolTip.hint") }

    // MARK: Menu

    public static var menuTurnOff: String { text("menu.turnOff") }
    public static var menuKeepOnIndefinitely: String { text("menu.keepOnIndefinitely") }
    public static var menuTurnOnIndefinitely: String { text("menu.turnOnIndefinitely") }
    public static var menuTurnOnFor: String { text("menu.turnOnFor") }
    public static func menuDuration(minutes: Int) -> String {
        switch minutes {
        case ..<60: return format("menu.duration.minutes", minutes)
        case 60: return text("menu.duration.oneHour")
        default: return format("menu.duration.hours", minutes / 60)
        }
    }
    public static var menuLaunchAtLogin: String { text("menu.launchAtLogin") }
    public static var menuLaunchAtLoginNeedsApproval: String { text("menu.launchAtLoginNeedsApproval") }
    public static var menuQuit: String { text("menu.quit") }
    public static func menuUpdateAvailable(version: String) -> String {
        format("menu.updateAvailable", version)
    }
    public static var menuCheckForUpdates: String { text("menu.checkForUpdates") }
    public static var menuCheckForUpdatesAutomatically: String { text("menu.checkForUpdatesAutomatically") }
    public static var menuLanguage: String { text("menu.language") }
    public static var menuLanguageSameAsSystem: String { text("menu.language.sameAsSystem") }

    // MARK: Alerts

    public static var alertStartFailedTitle: String { text("alert.startFailed.title") }
    public static var alertLoginItemApprovalTitle: String { text("alert.loginItemApproval.title") }
    public static var alertLoginItemApprovalMessage: String { text("alert.loginItemApproval.message") }
    public static var alertLoginItemFailedTitle: String { text("alert.loginItemFailed.title") }
    public static func alertUpdateAvailableTitle(version: String) -> String {
        format("alert.updateAvailable.title", version)
    }
    public static func alertUpdateAvailableMessage(currentVersion: String) -> String {
        format("alert.updateAvailable.message", currentVersion)
    }
    public static var alertViewRelease: String { text("alert.viewRelease") }
    public static var alertLater: String { text("alert.later") }
    public static var alertUpToDateTitle: String { text("alert.upToDate.title") }
    public static func alertUpToDateMessage(version: String) -> String {
        format("alert.upToDate.message", version)
    }
    public static var alertUpdateCheckFailedTitle: String { text("alert.updateCheckFailed.title") }
    public static var alertUpdateCheckFailedMessage: String { text("alert.updateCheckFailed.message") }
    public static func alertUpdateCheckRateLimitedMessage(retryTime: String) -> String {
        format("alert.updateCheckRateLimited.message", retryTime)
    }
    public static var alertUnreadableReleaseMessage: String { text("alert.unreadableRelease.message") }
    public static var alertRestartForLanguageTitle: String { text("alert.restartForLanguage.title") }
    public static var alertRestartForLanguageMessage: String { text("alert.restartForLanguage.message") }
    public static var alertRestartForLanguageWhileOnMessage: String { text("alert.restartForLanguage.whileOn.message") }
    public static var alertRestartNow: String { text("alert.restartNow") }

    // MARK: Not translated

    /// A technical detail shown under an alert; the same in every language
    public static func ioKitError(code: Int32) -> String {
        String(format: "IOKit error: 0x%08x", code)
    }
    /// The app's name
    public static let statusItemAccessibilityDescription = "KeepAwake"
    /// A language's name in that language, such as 日本語 for `ja`, so anyone can find their own
    public static func languageName(_ code: String) -> String {
        let locale = Locale(identifier: code)
        guard let name = locale.localizedString(forIdentifier: code) else { return code }
        return name.prefix(1).uppercased(with: locale) + name.dropFirst()
    }

    // MARK: - Lookup

    /// Holds the `<language>.lproj` folders: the app bundle, or (in debug builds run without one,
    /// such as `swift run` and the tests) the source tree's `Resources` folder. A release build
    /// without an app bundle has no text and shows the keys.
    static let resources: Bundle? = {
        if Bundle.main.url(forResource: "en", withExtension: "lproj") != nil { return .main }
        #if DEBUG
        let sources = URL(fileURLWithPath: #filePath)   // Sources/KeepAwakeCore/Strings.swift
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        return Bundle(url: sources.appendingPathComponent("Resources"))
        #else
        return nil
        #endif
    }()

    /// The languages with a translation, such as `en` and `ja`
    public static var languages: [String] {
        (resources?.localizations ?? []).filter { $0 != "Base" }.sorted()
    }

    /// The text of one language, by key; empty if there is no such translation
    static func table(_ language: String) -> [String: String] {
        guard let url = resources?.url(forResource: "Localizable", withExtension: "strings",
                                       subdirectory: nil, localization: language),
              let table = NSDictionary(contentsOf: url) as? [String: String]
        else { return [:] }
        return table
    }

    private static let english = table("en")
    /// The app follows the Mac's language settings. Without an app bundle the text is always
    /// English, so the tests don't depend on the language of the Mac they run on.
    public static let language: String = {
        guard resources === Bundle.main, let language = Bundle.main.preferredLocalizations.first
        else { return "en" }
        return language
    }()
    private static let current = language == "en" ? english : table(language)
    /// Numbers in the text are written the way the text's language writes them
    private static let locale = Locale(identifier: language)

    /// A missing translation falls back to English, and a missing key shows the key
    static func text(_ key: String) -> String {
        current[key] ?? english[key] ?? key
    }

    private static func format(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: text(key), locale: locale, arguments: arguments)
    }
}
