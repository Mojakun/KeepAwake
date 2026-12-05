import Foundation

/// The app's language as chosen in the menu. Unset means it follows the Mac's language settings.
///
/// macOS reads the app's languages from `AppleLanguages` in its defaults when it starts, so a
/// change takes effect the next time the app opens. The choice is also kept under its own key:
/// `AppleLanguages` falls back to the system-wide list, so it can't tell "follow the Mac" apart.
public final class LanguageSetting {
    static let key = "language"
    static let appleLanguages = "AppleLanguages"

    private let store: KeyValueStore

    public init(store: KeyValueStore) {
        self.store = store
    }

    /// A language code such as `ja`, or nil to follow the Mac
    public var chosen: String? {
        store.object(forKey: Self.key) as? String
    }

    /// Takes effect the next time the app starts
    public func choose(_ language: String?) {
        store.set(language, forKey: Self.key)
        // Removing the app's own AppleLanguages makes it use the Mac's list again
        store.set(language.map { [$0] }, forKey: Self.appleLanguages)
    }
}
