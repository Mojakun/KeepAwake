import Testing
@testable import KeepAwakeUI
import KeepAwakeSystem

private func actions(_ entries: [MenuEntry]) -> [MenuAction] {
    entries.compactMap { if case let .action(_, a, _) = $0 { a } else { nil } }
}

private func loginEntry(_ entries: [MenuEntry]) -> MenuEntry? {
    entries.first { if case .action(_, .toggleLoginItem, _) = $0 { true } else { false } }
}

@Suite struct MenuModelTests {
    @Test func firstEntryIsStatusLabel() {
        let e = MenuModel.entries(statusText: "Sleep prevention: Off", isActive: false, hasEndDate: false, loginStatus: .disabled)
        #expect(e.first == .label("Sleep prevention: Off"))
        #expect(e[1] == .separator)
    }

    @Test func offShowsTurnOn() {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: .disabled)
        #expect(e.contains(.action("Turn On Indefinitely", .turnOnIndefinite)))
        #expect(!actions(e).contains(.turnOff))
    }

    @Test func onIndefiniteShowsOnlyTurnOff() {
        let e = MenuModel.entries(statusText: "", isActive: true, hasEndDate: false, loginStatus: .disabled)
        #expect(actions(e).contains(.turnOff))
        #expect(!actions(e).contains(.turnOnIndefinite))
    }

    @Test func onTimedShowsSwitchToIndefinite() {
        let e = MenuModel.entries(statusText: "", isActive: true, hasEndDate: true, loginStatus: .disabled)
        #expect(e.contains(.action("Turn Off", .turnOff)))
        #expect(e.contains(.action("Keep On Indefinitely", .turnOnIndefinite)))
    }

    @Test func timedSubmenuHasAllDurations() {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: .disabled)
        let expected: [MenuEntry] = [
            .action("30 Minutes", .turnOnTimed(minutes: 30)),
            .action("1 Hour", .turnOnTimed(minutes: 60)),
            .action("2 Hours", .turnOnTimed(minutes: 120)),
            .action("4 Hours", .turnOnTimed(minutes: 240)),
            .action("8 Hours", .turnOnTimed(minutes: 480)),
        ]
        #expect(e.contains(.submenu("Turn On For", expected)))
    }

    @Test(arguments: [
        (LoginItem.Status.enabled, MenuEntry.action("Launch at Login", .toggleLoginItem, check: .on)),
        (.disabled, .action("Launch at Login", .toggleLoginItem, check: .off)),
        (.requiresApproval, .action("Launch at Login (Needs Approval, Click to Cancel)", .toggleLoginItem, check: .mixed)),
    ])
    func loginItem(status: LoginItem.Status, expected: MenuEntry) {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: status)
        #expect(loginEntry(e) == expected)
    }

    @Test func lastEntryIsQuit() {
        let e = MenuModel.entries(statusText: "", isActive: true, hasEndDate: true, loginStatus: .enabled)
        #expect(e.last == .action("Quit", .quit))
    }

    // MARK: Updates

    @Test func noUpdateEntriesWhenChecksAreUnavailable() {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: .disabled)
        #expect(!actions(e).contains(.checkForUpdates))
        #expect(!actions(e).contains(.toggleAutomaticUpdateChecks))
        #expect(!actions(e).contains(.openUpdatePage))
    }

    @Test func availableUpdateComesRightAfterTheStatus() {
        let e = MenuModel.entries(statusText: "S", isActive: false, hasEndDate: false, loginStatus: .disabled,
                                  update: UpdateMenuState(availableVersion: "1.1.0", checksAutomatically: true))
        #expect(Array(e.prefix(4)) == [.label("S"), .separator,
                                       .action("Update Available: Version 1.1.0…", .openUpdatePage), .separator])
    }

    @Test func noUpdateEntryWhenUpToDate() {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: .disabled,
                                  update: UpdateMenuState(availableVersion: nil, checksAutomatically: true))
        #expect(!actions(e).contains(.openUpdatePage))
        #expect(e.contains(.action("Check for Updates…", .checkForUpdates)))
    }

    @Test(arguments: [true, false])
    func automaticChecksShowTheirSetting(_ on: Bool) {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: .disabled,
                                  update: UpdateMenuState(availableVersion: nil, checksAutomatically: on))
        #expect(e.contains(.action("Check for Updates Automatically", .toggleAutomaticUpdateChecks,
                                   check: on ? .on : .off)))
    }

    @Test func updateEntriesSitBeforeQuit() {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: .disabled,
                                  update: UpdateMenuState(availableVersion: nil, checksAutomatically: true))
        #expect(Array(actions(e).suffix(4)) == [.toggleLoginItem, .checkForUpdates, .toggleAutomaticUpdateChecks, .quit])
    }

    // MARK: Language

    private func languageMenu(_ chosen: String?) -> [MenuEntry]? {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: .disabled,
                                  language: LanguageMenuState(available: ["en", "ja"], chosen: chosen))
        for entry in e { if case let .submenu("Language", children) = entry { return children } }
        return nil
    }

    @Test func noLanguageMenuWithoutASetting() {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: .disabled)
        #expect(!e.contains { if case .submenu("Language", _) = $0 { true } else { false } })
    }

    @Test func followingTheMacIsCheckedByDefault() {
        #expect(languageMenu(nil) == [
            .action("Same as System", .chooseLanguage(nil), check: .on),
            .separator,
            .action("English", .chooseLanguage("en")),
            .action("日本語", .chooseLanguage("ja")),
        ])
    }

    @Test func theChosenLanguageIsChecked() {
        let menu = languageMenu("ja")
        #expect(menu?.first == .action("Same as System", .chooseLanguage(nil), check: .off))
        #expect(menu?.last == .action("日本語", .chooseLanguage("ja"), check: .on))
    }

    @Test func languageMenuSitsRightBeforeQuit() {
        let e = MenuModel.entries(statusText: "", isActive: false, hasEndDate: false, loginStatus: .disabled,
                                  language: LanguageMenuState(available: ["en"], chosen: nil))
        guard case .submenu("Language", _) = e[e.count - 3] else {
            Issue.record("Language is not right before the Quit separator")
            return
        }
        #expect(e.suffix(2) == [.separator, .action("Quit", .quit)])
    }
}
