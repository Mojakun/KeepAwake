import Testing
@testable import KeepAwakeCore

private final class Store: KeyValueStore {
    var values: [String: Any] = [:]
    func object(forKey key: String) -> Any? { values[key] }
    func set(_ value: Any?, forKey key: String) { values[key] = value }
}

@Suite struct LanguageSettingTests {
    @Test func followsTheMacByDefault() {
        #expect(LanguageSetting(store: Store()).chosen == nil)
    }

    @Test func choosingALanguageSetsAppleLanguages() {
        let store = Store()
        let setting = LanguageSetting(store: store)
        setting.choose("ja")
        #expect(setting.chosen == "ja")
        #expect(store.values[LanguageSetting.appleLanguages] as? [String] == ["ja"])
    }

    @Test func followingTheMacAgainRemovesBoth() {
        let store = Store()
        let setting = LanguageSetting(store: store)
        setting.choose("de")
        setting.choose(nil)
        #expect(setting.chosen == nil)
        #expect(store.values[LanguageSetting.key] == nil)
        #expect(store.values[LanguageSetting.appleLanguages] == nil)
    }

    @Test func appleLanguagesAloneIsNotAChoice() {
        // The system-wide list shows through AppleLanguages, so it must not count as chosen
        let store = Store()
        store.values[LanguageSetting.appleLanguages] = ["fr", "en"]
        #expect(LanguageSetting(store: store).chosen == nil)
    }
}
