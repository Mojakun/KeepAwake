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

/// The anchor GitHub gives a heading: lowercase, punctuation dropped, spaces as hyphens
private func anchors(in text: String) -> Set<String> {
    Set(text.split(separator: "\n").filter { $0.hasPrefix("#") }.map { line in
        let title = line.drop { $0 == "#" }.trimmingCharacters(in: .whitespaces).lowercased()
        return String(title.unicodeScalars.filter {
            CharacterSet.alphanumerics.contains($0) || $0 == " " || $0 == "-" || $0 == "_"
        }.map(Character.init)).replacingOccurrences(of: " ", with: "-")
    })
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
                #expect(anchors(in: text).contains(parts[1]), "\(file.lastPathComponent): no heading for \(link)")
            }
        }
    }

    @Test func noOtherTranslations() throws {
        // A new README.<language>.md must be added to the list above (and so to every switcher)
        let files = try FileManager.default.contentsOfDirectory(atPath: root.appendingPathComponent("docs/readme").path)
        #expect(Set(files) == Set(translations.map { "README.\($0).md" }))
    }

    @Test func anchorsFollowGitHub() {
        #expect(anchors(in: "## Building from source\n### Tests") == ["building-from-source", "tests"])
    }
}
