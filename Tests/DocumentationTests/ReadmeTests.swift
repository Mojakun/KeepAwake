import Foundation
import Testing

/// The repository root, from this file's place in Tests/DocumentationTests
private let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

/// Every translation of README.md, by language code. Keep in step with the switcher at the top of each README
private let translations = ["ja", "zh-Hans", "zh-Hant", "ko", "es", "de", "fr", "pt-BR", "it"]

private func readme(_ language: String) -> URL {
    language == "en" ? root.appendingPathComponent("README.md")
        : root.appendingPathComponent("docs/readme/README.\(language).md")
}

private func contents(_ url: URL) throws -> String {
    try String(contentsOf: url, encoding: .utf8)
}

/// Markdown link targets: the (...) of [text](...)
private func links(in text: String) -> [String] {
    let regex = try! NSRegularExpression(pattern: #"\]\(([^)\s]+)\)"#)
    return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).map {
        String(text[Range($0.range(at: 1), in: text)!])
    }
}

/// The anchors GitHub gives the headings: lowercase, punctuation dropped, spaces as hyphens,
/// and -1, -2, ... added to repeats. Lines inside ``` code blocks are not headings.
private func anchors(in text: String) -> Set<String> {
    var result = Set<String>()
    var seen: [String: Int] = [:]
    var inCode = false
    for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
        if line.hasPrefix("```") { inCode.toggle(); continue }
        guard !inCode, let match = line.range(of: #"^#{1,6} "#, options: .regularExpression) else { continue }
        let title = line[match.upperBound...].trimmingCharacters(in: .whitespaces).lowercased()
        let slug = String(title.unicodeScalars.filter {
            CharacterSet.alphanumerics.contains($0) || $0 == " " || $0 == "-" || $0 == "_"
        }.map(Character.init)).replacingOccurrences(of: " ", with: "-")
        let count = seen[slug, default: 0]
        seen[slug] = count + 1
        result.insert(count == 0 ? slug : "\(slug)-\(count)")
    }
    return result
}

@Suite struct ReadmeTests {
    @Test(arguments: ["en"] + translations)
    func linksToEveryOtherLanguage(_ language: String) throws {
        let file = readme(language)
        let text = try contents(file)
        let targets = Set(links(in: text).map {
            file.deletingLastPathComponent().appendingPathComponent($0).standardizedFileURL.path
        })
        for other in ["en"] + translations where other != language {
            #expect(targets.contains(readme(other).standardizedFileURL.path),
                    "\(file.lastPathComponent) does not link to \(other)")
        }
    }

    @Test(arguments: ["en"] + translations)
    func relativeLinksPointToFilesAndHeadings(_ language: String) throws {
        let file = readme(language)
        for link in links(in: try contents(file)) where !link.contains("://") && !link.hasPrefix("mailto:") {
            let parts = link.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            let target = parts[0].isEmpty ? file
                : file.deletingLastPathComponent().appendingPathComponent(parts[0]).standardizedFileURL
            #expect(FileManager.default.fileExists(atPath: target.path), "\(file.lastPathComponent): \(link) is broken")
            if parts.count == 2, target.pathExtension == "md", let text = try? contents(target) {
                let anchor = parts[1].removingPercentEncoding ?? parts[1]
                #expect(anchors(in: text).contains(anchor), "\(file.lastPathComponent): no heading for \(link)")
            }
        }
    }

    @Test func noOtherTranslations() throws {
        // A new README.<language>.md must be added to the list above (and so to every switcher)
        let files = try FileManager.default.contentsOfDirectory(atPath: root.appendingPathComponent("docs/readme").path)
            .filter { $0.hasPrefix("README.") && $0.hasSuffix(".md") }   // not .DS_Store and the like
        #expect(Set(files) == Set(translations.map { "README.\($0).md" }))
    }

    @Test func anchorsFollowGitHub() {
        #expect(anchors(in: "## Building from source\n### Tests") == ["building-from-source", "tests"])
        #expect(anchors(in: "## Tests\n```sh\n# not a heading\n```\n## Tests") == ["tests", "tests-1"])
        #expect(anchors(in: "#hashtag\n## ダウンロード") == ["ダウンロード"])
    }
}
