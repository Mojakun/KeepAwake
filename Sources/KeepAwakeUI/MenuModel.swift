import Foundation
import KeepAwakeCore
import KeepAwakeSystem

public enum MenuAction: Equatable {
    case turnOff
    case turnOnIndefinite
    case turnOnTimed(minutes: Int)
    case toggleLoginItem
    case openUpdatePage
    case checkForUpdates
    case toggleAutomaticUpdateChecks
    case quit
}

/// What the menu shows about updates; nil when update checks are not available (e.g. not run as an app)
public struct UpdateMenuState: Equatable {
    public var availableVersion: String?
    public var checksAutomatically: Bool

    public init(availableVersion: String?, checksAutomatically: Bool) {
        self.availableVersion = availableVersion
        self.checksAutomatically = checksAutomatically
    }
}

public enum MenuEntry: Equatable {
    public enum Check: Equatable { case off, on, mixed }

    case label(String)
    case separator
    case action(String, MenuAction, check: Check = .off)
    case submenu(String, [MenuEntry])
}

public enum MenuModel {
    public static let durations = [30, 60, 120, 240, 480]

    public static func entries(statusText: String, isActive: Bool, hasEndDate: Bool,
                               loginStatus: LoginItem.Status, update: UpdateMenuState? = nil) -> [MenuEntry] {
        var entries: [MenuEntry] = [.label(statusText), .separator]
        if let version = update?.availableVersion {
            entries.append(.action(Strings.menuUpdateAvailable(version: version), .openUpdatePage))
            entries.append(.separator)
        }

        if isActive {
            entries.append(.action(Strings.menuTurnOff, .turnOff))
            if hasEndDate {
                entries.append(.action(Strings.menuKeepOnIndefinitely, .turnOnIndefinite))
            }
        } else {
            entries.append(.action(Strings.menuTurnOnIndefinitely, .turnOnIndefinite))
        }
        entries.append(.submenu(Strings.menuTurnOnFor,
                                durations.map { .action(Strings.menuDuration(minutes: $0), .turnOnTimed(minutes: $0)) }))
        entries.append(.separator)

        switch loginStatus {
        case .enabled:
            entries.append(.action(Strings.menuLaunchAtLogin, .toggleLoginItem, check: .on))
        case .requiresApproval:
            entries.append(.action(Strings.menuLaunchAtLoginNeedsApproval, .toggleLoginItem, check: .mixed))
        case .disabled:
            entries.append(.action(Strings.menuLaunchAtLogin, .toggleLoginItem, check: .off))
        }
        if let update {
            entries.append(.action(Strings.menuCheckForUpdates, .checkForUpdates))
            entries.append(.action(Strings.menuCheckForUpdatesAutomatically, .toggleAutomaticUpdateChecks,
                                   check: update.checksAutomatically ? .on : .off))
        }
        entries.append(.separator)
        entries.append(.action(Strings.menuQuit, .quit))
        return entries
    }
}
