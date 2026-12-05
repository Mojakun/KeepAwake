import Foundation
import Testing

private let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

/// Each translated language of the app, by the name its section in the release notes starts with
private let sectionNames = [
    "ja": "日本語", "zh-Hans": "简体中文", "zh-Hant": "繁體中文", "ko": "한국어", "es": "Español",
    "de": "Deutsch", "fr": "Français", "pt-BR": "Português (Brasil)", "it": "Italiano",
]

private func releaseHeader() throws -> String {
    try String(contentsOf: root.appendingPathComponent(".github/release-header.md"), encoding: .utf8)
}

@Suite struct ReleaseNotesTests {
    @Test func everyLanguageOfTheAppHasInstallSteps() throws {
        let header = try releaseHeader()
        let languages = try FileManager.default.contentsOfDirectory(atPath: root.appendingPathComponent("Resources").path)
            .filter { $0.hasSuffix(".lproj") }.map { String($0.dropLast(".lproj".count)) }
            .filter { $0 != "en" }
        #expect(Set(languages) == Set(sectionNames.keys), "Add a section to .github/release-header.md and a name here")
        let list = try #require(header.split(separator: "\n").first { $0.hasPrefix("Install steps in other languages") })
        let listed = Set(list.split(separator: ":", maxSplits: 1)[1].split(separator: "·")
            .map { $0.trimmingCharacters(in: .whitespaces) })
        #expect(listed == Set(sectionNames.values), "The list of languages at the top")
        for (language, name) in sectionNames {
            #expect(header.contains("<summary><b>\(name)</b>"), "\(language) has no section")
        }
    }

    @Test func sectionsRenderAsMarkdown() throws {
        let header = try releaseHeader()
        // GitHub only renders Markdown inside <details> after a blank line, and each section must be closed
        let opened = header.components(separatedBy: "<details>").count - 1
        let closed = header.components(separatedBy: "</details>").count - 1
        #expect(opened == sectionNames.count)
        #expect(opened == closed)
        let regex = try NSRegularExpression(pattern: #"</summary>\n(?!\n)"#)
        #expect(regex.numberOfMatches(in: header, range: NSRange(header.startIndex..., in: header)) == 0)
    }
}
