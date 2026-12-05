import Foundation

/// Every piece of user-facing text in the app.
///
/// Kept in one place so it can be localized later by swapping these for
/// `String(localized:)` lookups. Each entry is a complete phrase with
/// placeholders; never build a sentence by concatenating entries, because
/// word order differs between languages.
public enum Strings {
    // MARK: Status (menu header and tooltip)

    public static let statusOff = "Sleep prevention: Off"
    public static let statusOnIndefinitely = "Sleep prevention: On (indefinitely)"
    public static func statusOnUntilToday(time: String) -> String {
        "Sleep prevention: On (until \(time))"
    }
    public static func statusOnUntilTomorrow(time: String) -> String {
        "Sleep prevention: On (until tomorrow \(time))"
    }
    public static func statusOnUntilDate(month: Int, day: Int, time: String) -> String {
        "Sleep prevention: On (until \(month)/\(day) \(time))"
    }

    public static let toolTipHint = "Click: turn on/off  Right-click: menu"

    // MARK: Menu

    public static let menuTurnOff = "Turn Off"
    public static let menuKeepOnIndefinitely = "Keep On Indefinitely"
    public static let menuTurnOnIndefinitely = "Turn On Indefinitely"
    public static let menuTurnOnFor = "Turn On For"
    public static func menuDuration(minutes: Int) -> String {
        switch minutes {
        case ..<60: return "\(minutes) Minutes"
        case 60: return "1 Hour"
        default: return "\(minutes / 60) Hours"
        }
    }
    public static let menuLaunchAtLogin = "Launch at Login"
    public static let menuLaunchAtLoginNeedsApproval = "Launch at Login (Needs Approval, Click to Cancel)"
    public static let menuQuit = "Quit"
    public static func menuUpdateAvailable(version: String) -> String {
        "Update Available: Version \(version)…"
    }
    public static let menuCheckForUpdates = "Check for Updates…"
    public static let menuCheckForUpdatesAutomatically = "Check for Updates Automatically"

    // MARK: Alerts

    public static let alertStartFailedTitle = "Couldn't Turn On Sleep Prevention"
    public static let alertLoginItemApprovalTitle = "Approval Needed"
    public static let alertLoginItemApprovalMessage =
        "Allow KeepAwake in System Settings > General > Login Items."
    public static let alertLoginItemFailedTitle = "Couldn't Change Launch at Login"
    public static func alertUpdateAvailableTitle(version: String) -> String {
        "KeepAwake \(version) Is Available"
    }
    public static func alertUpdateAvailableMessage(currentVersion: String) -> String {
        "You have version \(currentVersion). Open the release page to download the new version."
    }
    public static let alertViewRelease = "View Release"
    public static let alertLater = "Later"
    public static let alertUpToDateTitle = "You're Up to Date"
    public static func alertUpToDateMessage(version: String) -> String {
        "KeepAwake \(version) is the latest version."
    }
    public static let alertUpdateCheckFailedTitle = "Couldn't Check for Updates"
    public static let alertUpdateCheckFailedMessage = "Check your internet connection, or try again later."
    public static func alertUpdateCheckRateLimitedMessage(retryTime: String) -> String {
        "GitHub is limiting requests for now. Try again after \(retryTime)."
    }
    public static let alertUnreadableReleaseMessage = "The latest release on GitHub doesn't have a version number this app can read. Try again later."
    public static func ioKitError(code: Int32) -> String {
        String(format: "IOKit error: 0x%08x", code)
    }

    // MARK: Accessibility

    public static let statusItemAccessibilityDescription = "KeepAwake"
}
