import AppKit

enum Relaunch {
    /// Quits and opens the app again. A shell waits until this process has exited, so the new
    /// instance doesn't find the old one still running, then opens the app bundle.
    static func now() {
        // If the app was moved or renamed since it started, opening the old path would fail and
        // leave the user without the app; keep running instead (the language applies next launch)
        guard FileManager.default.fileExists(atPath: Bundle.main.bundlePath) else { return }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        // The bundle path and process ID are passed as arguments ($0, $1), never put into the script
        process.arguments = [
            "-c", #"while kill -0 "$1" 2>/dev/null; do sleep 0.1; done; exec /usr/bin/open "$0""#,
            Bundle.main.bundlePath, String(ProcessInfo.processInfo.processIdentifier),
        ]
        do {
            try process.run()
        } catch {
            return  // Without the helper the app would not come back, so keep running
        }
        NSApp.terminate(nil)
    }
}
