import Testing
@testable import KeepAwakeCore

private final class Store: KeyValueStore {
    var values: [String: Any] = [:]
    func object(forKey key: String) -> Any? { values[key] }
    func set(_ value: Any?, forKey key: String) { values[key] = value }
}

private func setting(_ store: Store) -> LanguageSetting {
    LanguageSetting(store: store, appOnlyLanguages: { store.values[LanguageSetting.appleLanguages] as? [String] })
}

@Suite struct LanguageSettingTests {
    @Test func followsTheMacByDefault() {
        #expect(setting(Store()).chosen == nil)
    }

    @Test func choosingALanguageSetsAppleLanguages() {
        let store = Store()
        setting(store).choose("ja")
        #expect(setting(store).chosen == "ja")
        #expect(store.values[LanguageSetting.appleLanguages] as? [String] == ["ja"])
    }

    @Test func followingTheMacAgainRemovesIt() {
        let store = Store()
        setting(store).choose("de")
        setting(store).choose(nil)
        #expect(setting(store).chosen == nil)
        #expect(store.values[LanguageSetting.appleLanguages] == nil)
    }

    @Test func aChoiceMadeInSystemSettingsShows() {
        // System Settings writes the same key, sometimes with a region
        let store = Store()
        store.values[LanguageSetting.appleLanguages] = ["fr-CA"]
        #expect(setting(store).chosen == "fr-CA")
    }

    @Test func matchesLikeMacOS() {
        let available = ["de", "en", "ja", "pt-BR", "zh-Hans"]
        #expect(LanguageSetting.match(["ja-JP", "en"], in: available) == "ja")
        #expect(LanguageSetting.match(["en-GB"], in: available) == "en")
        #expect(LanguageSetting.match(["zh-Hans-CN"], in: available) == "zh-Hans")
        #expect(LanguageSetting.match(["pt-BR"], in: available) == "pt-BR")
        // Like macOS, a language without a translation still ends up with one of them
        #expect(LanguageSetting.match(["sv"], in: available) != nil)
    }
}
