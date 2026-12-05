import AppKit
import KeepAwakeCore
import KeepAwakeSystem
import KeepAwakeUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let session = AwakeSession(blocker: IOPMSleepBlocker(), scheduler: RunLoopScheduler())
    private var statusBar: StatusBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusBar = StatusBarController(session: session)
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
    }

    @objc private func clockChanged() {
        DispatchQueue.main.async { [weak self] in
            self?.session.recheckDeadline()
            self?.statusBar?.refresh()
        }
    }
}
