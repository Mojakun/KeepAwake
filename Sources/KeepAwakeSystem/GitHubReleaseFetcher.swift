import Foundation
import KeepAwakeCore

extension UserDefaults: KeyValueStore {}

/// Asks the GitHub API for the latest published release of a repository.
/// Drafts and pre-releases are never returned by this endpoint.
public final class GitHubReleaseFetcher: ReleaseFetcher {
    private let url: URL
    private let userAgent: String
    private let session: URLSession

    /// - Parameter repository: `owner/name`, for example `Mojakun/KeepAwake`; nil if it isn't one
    public init?(repository: String, appVersion: String,
                 session: URLSession = URLSession(configuration: .ephemeral)) {
        guard repository.range(of: #"^[A-Za-z0-9-]+/(?!\.\.?$)[A-Za-z0-9._-]+$"#, options: .regularExpression) != nil,
              let url = URL(string: "https://api.github.com/repos/\(repository)/releases/latest")
        else { return nil }
        self.url = url
        self.userAgent = "KeepAwake/\(appVersion)"
        self.session = session
    }

    public func fetchLatest(etag: String?, completion: @escaping (ReleaseFetchResult) -> Void) {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        if let etag { request.setValue(etag, forHTTPHeaderField: "If-None-Match") }
        session.dataTask(with: request) { data, response, error in
            let result = Self.result(data: data, response: response, error: error)
            DispatchQueue.main.async { completion(result) }
        }.resume()
    }

    /// Turns an API response into a result. Only release pages on github.com are accepted,
    /// since the app opens this URL in the browser.
    static func result(data: Data?, response: URLResponse?, error: Error?,
                       now: Date = Date()) -> ReleaseFetchResult {
        guard error == nil, let http = response as? HTTPURLResponse else { return .failed }
        switch http.statusCode {
        case 200:
            struct Body: Decodable {
                let tag_name: String
                let html_url: String
            }
            guard let data, let body = try? JSONDecoder().decode(Body.self, from: data) else { return .failed }
            guard let version = SemanticVersion(body.tag_name),
                  let page = URL(string: body.html_url),
                  Release.isAllowedPage(page)
            else { return .unusable }
            return .release(Release(version: version, pageURL: page),
                            etag: http.value(forHTTPHeaderField: "ETag"))
        case 304:
            return .notModified
        case 429:
            return .rateLimited(retryAfter: retryAfter(http, now: now))
        case 403:
            // A 403 is only a rate limit when GitHub says so; otherwise it is an ordinary failure
            let limited = http.value(forHTTPHeaderField: "Retry-After") != nil
                || http.value(forHTTPHeaderField: "X-RateLimit-Remaining") == "0"
            return limited ? .rateLimited(retryAfter: retryAfter(http, now: now)) : .failed
        default:
            return .failed
        }
    }

    /// From Retry-After (seconds), else from the time the rate limit resets.
    /// TimeInterval(_:) also reads "inf" and "nan", which are no time at all, so those are ignored.
    private static func retryAfter(_ http: HTTPURLResponse, now: Date) -> TimeInterval? {
        if let s = http.value(forHTTPHeaderField: "Retry-After"), let seconds = TimeInterval(s), seconds.isFinite {
            return seconds
        }
        if http.value(forHTTPHeaderField: "X-RateLimit-Remaining") == "0",
           let r = http.value(forHTTPHeaderField: "X-RateLimit-Reset"), let reset = TimeInterval(r), reset.isFinite {
            return max(reset - now.timeIntervalSince1970, 0)
        }
        return nil
    }
}
