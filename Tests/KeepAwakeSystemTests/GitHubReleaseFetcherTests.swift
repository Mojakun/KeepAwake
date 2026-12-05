import Foundation
import Testing
import KeepAwakeCore
@testable import KeepAwakeSystem

private let apiURL = URL(string: "https://api.github.com/repos/Mojakun/KeepAwake/releases/latest")!

private func response(_ status: Int, _ headers: [String: String] = [:]) -> HTTPURLResponse {
    HTTPURLResponse(url: apiURL, statusCode: status, httpVersion: "HTTP/1.1", headerFields: headers)!
}

private func body(tag: String, url: String) -> Data {
    Data(#"{"tag_name":"\#(tag)","html_url":"\#(url)","name":"\#(tag)","draft":false}"#.utf8)
}

private struct Offline: Error {}

@Suite struct GitHubReleaseFetcherTests {
    @Test func acceptsOwnerSlashName() {
        #expect(GitHubReleaseFetcher(repository: "Mojakun/KeepAwake", appVersion: "1.0.0") != nil)
        #expect(GitHubReleaseFetcher(repository: "a-b/c.d_e-f", appVersion: "1.0.0") != nil)
        #expect(GitHubReleaseFetcher(repository: "Mojakun/.github", appVersion: "1.0.0") != nil)
    }

    @Test(arguments: ["", "KeepAwake", "Mojakun/KeepAwake/extra", "../x/y", "a/b?c", "a b/c", "a/b#c", "a/.", "a/.."])
    func rejectsOtherRepositoryStrings(_ repository: String) {
        #expect(GitHubReleaseFetcher(repository: repository, appVersion: "1.0.0") == nil)
    }

    @Test func parsesTheLatestRelease() {
        let page = "https://github.com/Mojakun/KeepAwake/releases/tag/v1.1.0"
        let result = GitHubReleaseFetcher.result(data: body(tag: "v1.1.0", url: page),
                                                 response: response(200, ["ETag": "W/\"abc\""]), error: nil)
        #expect(result == .release(Release(version: SemanticVersion(major: 1, minor: 1, patch: 0),
                                           pageURL: URL(string: page)!), etag: "W/\"abc\""))
    }

    @Test func ignoresATagThatIsNotAVersion() {
        let result = GitHubReleaseFetcher.result(
            data: body(tag: "nightly", url: "https://github.com/Mojakun/KeepAwake/releases/tag/nightly"),
            response: response(200), error: nil)
        #expect(result == .unusable)
    }

    @Test(arguments: ["http://github.com/Mojakun/KeepAwake/releases/tag/v1.1.0",
                      "https://example.com/releases/tag/v1.1.0",
                      "https://github.com.example.com/x",
                      "javascript:alert(1)"])
    func onlyOpensReleasePagesOnGitHub(_ page: String) {
        let result = GitHubReleaseFetcher.result(data: body(tag: "v1.1.0", url: page),
                                                 response: response(200), error: nil)
        #expect(result == .unusable)
    }

    @Test func notModified() {
        #expect(GitHubReleaseFetcher.result(data: Data(), response: response(304), error: nil) == .notModified)
    }

    @Test func rateLimitedWithRetryAfter() {
        let result = GitHubReleaseFetcher.result(data: nil, response: response(429, ["Retry-After": "120"]), error: nil)
        #expect(result == .rateLimited(retryAfter: 120))
    }

    @Test(arguments: ["inf", "-inf", "nan", "infinity"])
    func aRetryAfterThatIsNotATimeIsIgnored(_ value: String) {
        let result = GitHubReleaseFetcher.result(data: nil, response: response(429, ["Retry-After": value]), error: nil)
        #expect(result == .rateLimited(retryAfter: nil))
    }

    @Test func aResetThatIsNotATimeIsIgnored() {
        let headers = ["X-RateLimit-Remaining": "0", "X-RateLimit-Reset": "inf"]
        let result = GitHubReleaseFetcher.result(data: nil, response: response(403, headers), error: nil)
        #expect(result == .rateLimited(retryAfter: nil))
    }

    @Test func rateLimitedUntilTheReset() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let headers = ["X-RateLimit-Remaining": "0", "X-RateLimit-Reset": "1800000600"]
        let result = GitHubReleaseFetcher.result(data: nil, response: response(403, headers), error: nil, now: now)
        #expect(result == .rateLimited(retryAfter: 600))
    }

    @Test func forbiddenWithRetryAfterIsARateLimit() {
        let result = GitHubReleaseFetcher.result(data: nil, response: response(403, ["Retry-After": "60"]), error: nil)
        #expect(result == .rateLimited(retryAfter: 60))
    }

    @Test func otherForbiddenIsAFailure() {
        #expect(GitHubReleaseFetcher.result(data: nil, response: response(403), error: nil) == .failed)
    }

    @Test func tooManyRequestsWithoutATime() {
        #expect(GitHubReleaseFetcher.result(data: nil, response: response(429), error: nil) == .rateLimited(retryAfter: nil))
    }

    @Test(arguments: [404, 500, 502])
    func otherStatusesFail(_ status: Int) {
        #expect(GitHubReleaseFetcher.result(data: nil, response: response(status), error: nil) == .failed)
    }

    @Test func networkErrorFails() {
        #expect(GitHubReleaseFetcher.result(data: nil, response: nil, error: Offline()) == .failed)
    }

    @Test func malformedBodyFails() {
        #expect(GitHubReleaseFetcher.result(data: Data("{".utf8), response: response(200), error: nil) == .failed)
    }
}
