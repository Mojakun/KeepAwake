import Foundation

/// The app's own language list (`AppleLanguages` in the app's defaults), which macOS reads when
/// the app starts. Both the Language menu and System Settings > General > Language & Region >
/// Applications write it, so the menu shows whichever was set last. Unset means the app follows
/// the Mac's language list.
public final class LanguageSetting {
    public static let appleLanguages = "AppleLanguages"

    private let store: KeyValueStore
    private let appOnlyLanguages: () -> [String]?

    /// - Parameter appOnlyLanguages: AppleLanguages from the app's own defaults only. Reading
    ///   it through `store` would also return the system-wide list, which isn't a choice.
    public init(store: KeyValueStore, appOnlyLanguages: @escaping () -> [String]?) {
        self.store = store
        self.appOnlyLanguages = appOnlyLanguages
    }

    /// The app's first language, such as `ja` or `en-GB`, or nil when it follows the Mac
    public var chosen: String? {
        appOnlyLanguages()?.first
    }

    /// Takes effect the next time the app starts. nil removes the app's own list.
    public func choose(_ language: String?) {
        store.set(language.map { [$0] }, forKey: Self.appleLanguages)
    }

    /// Which of `available` a list of preferred languages ends up using, as macOS picks it
    /// (`en-GB` uses `en`, and a language without a translation falls back as macOS does)
    public static func match(_ preferred: [String], in available: [String]) -> String? {
        let match = Bundle.preferredLocalizations(from: available, forPreferences: preferred).first
        return match.flatMap { available.contains($0) ? $0 : nil }
    }
}
