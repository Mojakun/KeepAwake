import AppKit
import KeepAwakeCore
import KeepAwakeSystem

public final class StatusBarController: NSObject {
    private let session: AwakeSession
    private let updateChecker: UpdateChecker?
    private let languageSetting: LanguageSetting?
    private var isCheckingManually = false
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    public init(session: AwakeSession, updateChecker: UpdateChecker? = nil, languageSetting: LanguageSetting? = nil) {
        self.session = session
        self.updateChecker = updateChecker
        self.languageSetting = languageSetting
        super.init()
        if let button = statusItem.button {
            button.target = self
            button.action = #selector(clicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        session.onChange = { [weak self] in self?.refresh() }
        NotificationCenter.default.addObserver(
            self, selector: #selector(dayChanged), name: .NSCalendarDayChanged, object: nil)
        refresh()
    }

    private var statusText: String {
        AwakeState.statusText(isActive: session.isActive, endDate: session.endDate)
    }

    public func refresh() {
        let name = session.isActive ? "cup.and.saucer.fill" : "cup.and.saucer"
        let image = NSImage(systemSymbolName: name,
                            accessibilityDescription: Strings.statusItemAccessibilityDescription)
        image?.isTemplate = true
        statusItem.button?.image = image
        statusItem.button?.toolTip = statusText + "\n" + Strings.toolTipHint
    }

    @objc private func dayChanged() {
        DispatchQueue.main.async { [weak self] in self?.refresh() }
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        let flags = event?.modifierFlags ?? []
        if AwakeState.opensMenu(isRightClick: event?.type == .rightMouseUp,
                                option: flags.contains(.option), control: flags.contains(.control)) {
            showMenu()
        } else {
            perform(session.isActive ? .turnOff : .turnOnIndefinite)
        }
    }

    private func showMenu() {
        let entries = MenuModel.entries(statusText: statusText, isActive: session.isActive,
                                        hasEndDate: session.endDate != nil, loginStatus: LoginItem.status,
                                        update: updateChecker.map {
                                            UpdateMenuState(availableVersion: $0.availableUpdate?.version.description,
                                                            checksAutomatically: $0.checksAutomatically)
                                        },
                                        language: languageSetting.map { setting in
                                            // A choice such as en-GB (from System Settings) shows as English
                                            LanguageMenuState(available: Strings.languages,
                                                              chosen: setting.chosen.flatMap {
                                                                  LanguageSetting.match([$0], in: Strings.languages)
                                                              })
                                        })
        statusItem.menu = makeMenu(entries)
        statusItem.button?.performClick(nil)
        statusItem.menu = nil  // So the next left click toggles again
    }

    // MARK: - MenuEntry → NSMenu

    private func makeMenu(_ entries: [MenuEntry]) -> NSMenu {
        let menu = NSMenu()
        entries.forEach { menu.addItem(makeItem($0)) }
        return menu
    }

    private func makeItem(_ entry: MenuEntry) -> NSMenuItem {
        switch entry {
        case .separator:
            return .separator()
        case .label(let title):
            let mi = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            mi.isEnabled = false
            return mi
        case let .action(title, action, check):
            let mi = NSMenuItem(title: title, action: #selector(menuItemSelected(_:)), keyEquivalent: "")
            mi.target = self
            mi.representedObject = ActionBox(action)
            mi.state = switch check { case .off: .off; case .on: .on; case .mixed: .mixed }
            return mi
        case let .submenu(title, children):
            let mi = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            mi.submenu = makeMenu(children)
            return mi
        }
    }

    @objc private func menuItemSelected(_ sender: NSMenuItem) {
        guard let box = sender.representedObject as? ActionBox else { return }
        perform(box.action)
    }

    // MARK: - Actions

    private func perform(_ action: MenuAction) {
        switch action {
        case .turnOff: session.deactivate()
        case .turnOnIndefinite: activate(duration: nil)
        case .turnOnTimed(let minutes): activate(duration: TimeInterval(minutes * 60))
        case .toggleLoginItem: toggleLoginItem()
        case .openUpdatePage:
            if let page = updateChecker?.availableUpdate?.pageURL { NSWorkspace.shared.open(page) }
        case .checkForUpdates: checkForUpdates()
        case .toggleAutomaticUpdateChecks: updateChecker?.checksAutomatically.toggle()
        case .chooseLanguage(let language): chooseLanguage(language)
        case .quit: NSApp.terminate(nil)
        }
    }

    private func activate(duration: TimeInterval?) {
        do {
            try session.activate(duration: duration)
        } catch {
            Alert.show(Strings.alertStartFailedTitle, error.localizedDescription)
        }
    }

    private func chooseLanguage(_ language: String?) {
        guard let setting = languageSetting else { return }
        setting.choose(language)
        // Only ask to restart if the text would actually change
        let next = language ?? LanguageSetting.match(Self.systemLanguages, in: Strings.languages) ?? "en"
        guard next != Strings.language else { return }
        let message = session.isActive ? Strings.alertRestartForLanguageWhileOnMessage
                                       : Strings.alertRestartForLanguageMessage
        if Alert.ask(Strings.alertRestartForLanguageTitle, message,
                     confirm: Strings.alertRestartNow, cancel: Strings.alertLater) {
            Relaunch.now()
        }
    }

    /// The Mac's language list, without this app's own choice
    private static var systemLanguages: [String] {
        UserDefaults.standard.persistentDomain(forName: UserDefaults.globalDomain)?["AppleLanguages"] as? [String] ?? []
    }

    private func checkForUpdates() {
        // Choosing it again while a check runs would show the same alert twice
        guard let checker = updateChecker, !isCheckingManually else { return }
        isCheckingManually = true
        checker.checkNow { [weak self] result in
            self?.isCheckingManually = false
            let current = checker.currentVersion.description
            switch result {
            case .updateAvailable(let release):
                if Alert.ask(Strings.alertUpdateAvailableTitle(version: release.version.description),
                             Strings.alertUpdateAvailableMessage(currentVersion: current),
                             confirm: Strings.alertViewRelease, cancel: Strings.alertLater) {
                    NSWorkspace.shared.open(release.pageURL)
                }
            case .upToDate:
                Alert.show(Strings.alertUpToDateTitle, Strings.alertUpToDateMessage(version: current))
            case .rateLimited(let until):
                let time = DateFormatter.localizedString(from: until, dateStyle: .none, timeStyle: .short)
                Alert.show(Strings.alertUpdateCheckFailedTitle,
                           Strings.alertUpdateCheckRateLimitedMessage(retryTime: time))
            case .unreadableRelease:
                Alert.show(Strings.alertUpdateCheckFailedTitle, Strings.alertUnreadableReleaseMessage)
            case .failed:
                Alert.show(Strings.alertUpdateCheckFailedTitle, Strings.alertUpdateCheckFailedMessage)
            }
        }
    }

    private func toggleLoginItem() {
        do {
            if try LoginItem.toggle() {
                Alert.show(Strings.alertLoginItemApprovalTitle, Strings.alertLoginItemApprovalMessage)
            }
        } catch {
            Alert.show(Strings.alertLoginItemFailedTitle, error.localizedDescription)
        }
    }
}

private final class ActionBox {
    let action: MenuAction
    init(_ action: MenuAction) { self.action = action }
}
