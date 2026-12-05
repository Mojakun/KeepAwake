import Testing
@testable import KeepAwakeCore

@Suite struct SemanticVersionTests {
    @Test(arguments: ["1.2.3", "v1.2.3"])
    func parsesVersionsAndTags(_ text: String) {
        let v = SemanticVersion(text)
        #expect(v == SemanticVersion(major: 1, minor: 2, patch: 3))
        #expect(v?.description == "1.2.3")
    }

    @Test func acceptsZeros() {
        #expect(SemanticVersion("0.0.0") == SemanticVersion(major: 0, minor: 0, patch: 0))
        #expect(SemanticVersion("10.20.30") == SemanticVersion(major: 10, minor: 20, patch: 30))
    }

    @Test(arguments: ["", "1", "1.2", "1.2.3.4", "01.2.3", "1.02.3", "1.2.03", "1.2.3-beta",
                      "1.2.3+build", "V1.2.3", "vv1.2.3", " 1.2.3", "1..3", "a.b.c", "1.2.-3", "１.2.3"])
    func rejectsAnythingElse(_ text: String) {
        #expect(SemanticVersion(text) == nil)
    }

    @Test func comparesNumericallyPartByPart() {
        let v = { SemanticVersion($0)! }
        #expect(v("1.0.0") < v("1.0.1"))
        #expect(v("1.0.9") < v("1.0.10"))
        #expect(v("1.9.9") < v("1.10.0"))
        #expect(v("1.99.99") < v("2.0.0"))
        #expect(!(v("1.0.0") < v("1.0.0")))
    }
}
