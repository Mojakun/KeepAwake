import AppKit
import KeepAwakeCore
import KeepAwakeSystem
import KeepAwakeUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let session = AwakeSession(blocker: IOPMSleepBlocker(), scheduler: RunLoopScheduler())
    private var statusBar: StatusBarController?
    private var updateChecker: UpdateChecker?

    func applicationDidFinishLaunching(_ notification: Notification) {
        updateChecker = Self.makeUpdateChecker()
        // Only an app bundle can be relaunched in another language (not `swift run`)
        let languageSetting = Bundle.main.bundleURL.pathExtension == "app"
            ? LanguageSetting(store: UserDefaults.standard, appOnlyLanguages: Self.appOnlyLanguages) : nil
        statusBar = StatusBarController(session: session, updateChecker: updateChecker,
                                        languageSetting: languageSetting)
        updateChecker?.start()
        // Timers stop while the Mac is asleep
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(didWake), name: NSWorkspace.didWakeNotification, object: nil)
        for name in [Notification.Name.NSSystemClockDidChange, .NSSystemTimeZoneDidChange] {
            NotificationCenter.default.addObserver(
                self, selector: #selector(clockChanged), name: name, object: nil)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        session.deactivate()
    }

    @objc private func didWake() {
        session.recheckDeadline()
        updateChecker?.recheckSchedule()
    }

    /// Needs the version and KAUpdateRepository from Info.plist, so it is off when not run as an app bundle
    private static func makeUpdateChecker() -> UpdateChecker? {
        let info = Bundle.main.infoDictionary ?? [:]
        guard let v = info["CFBundleShortVersionString"] as? String, let version = SemanticVersion(v),
              let repository = info["KAUpdateRepository"] as? String,
              let fetcher = GitHubReleaseFetcher(repository: repository, appVersion: v)
        else { return nil }
        return UpdateChecker(currentVersion: version, fetcher: fetcher, scheduler: RunLoopScheduler(),
                             store: UserDefaults.standard)
    }

    /// AppleLanguages from this app's own defaults, without the system-wide list behind it
    private static func appOnlyLanguages() -> [String]? {
        guard let id = Bundle.main.bundleIdentifier else { return nil }
        return UserDefaults.standard.persistentDomain(forName: id)?[LanguageSetting.appleLanguages] as? [String]
    }

    @objc private func clockChanged() {
        DispatchQueue.main.async { [weak self] in
            self?.session.recheckDeadline()
            self?.statusBar?.refresh()
        }
    }
}
