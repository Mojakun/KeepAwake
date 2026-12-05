import AppKit

public enum Alert {
    public static func show(_ title: String, _ message: String) {
        // Accessory apps don't come to the front on their own; keep the alert from hiding behind other windows
        if #available(macOS 14, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.runModal()
    }
}
