import AppKit

public enum Alert {
    public static func show(_ title: String, _ message: String) {
        make(title, message).runModal()
    }

    /// - Returns: true if the user chose `confirm`
    public static func ask(_ title: String, _ message: String, confirm: String, cancel: String) -> Bool {
        let alert = make(title, message)
        alert.addButton(withTitle: confirm)
        alert.addButton(withTitle: cancel)
        return alert.runModal() == .alertFirstButtonReturn
    }

    private static func make(_ title: String, _ message: String) -> NSAlert {
        // Accessory apps don't come to the front on their own; keep the alert from hiding behind other windows
        if #available(macOS 14, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        return alert
    }
}
