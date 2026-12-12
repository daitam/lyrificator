import Foundation

/// A minimal HTTP abstraction so the client can be tested without the network.
public protocol HTTPClient: Sendable {
    /// Performs a GET, returning the body and HTTP status code. Throws on transport errors.
    func get(_ url: URL) async throws -> (Data, Int)
}

public struct URLSessionHTTPClient: HTTPClient {
    public static let userAgent = "Lyrificator/0.1 (https://github.com/daitam/lyrificator)"
    private let session: URLSession

    public init(timeout: TimeInterval = 10) {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = timeout
        config.timeoutIntervalForResource = timeout
        config.httpAdditionalHeaders = ["User-Agent": Self.userAgent]
        session = URLSession(configuration: config)
    }

    public func get(_ url: URL) async throws -> (Data, Int) {
        let (data, response) = try await session.data(from: url)
        return (data, (response as? HTTPURLResponse)?.statusCode ?? 0)
    }
}

public enum LRCLibError: Error, Equatable {
    case badStatus(Int)
}

/// Looks up lyrics on LRCLIB: exact match first, then search within a duration tolerance.
public struct LRCLibClient: Sendable {
    public static let durationTolerance: TimeInterval = 3

    private let http: HTTPClient
    private let baseURL: URL

    public init(http: HTTPClient = URLSessionHTTPClient(), baseURL: URL = URL(string: "https://lrclib.net/api")!) {
        self.http = http
        self.baseURL = baseURL
    }

    /// Throws only for transport errors / unexpected statuses (callers must not cache those).
    public func lyrics(for track: Track) async throws -> LyricsResult {
        let exact = try await getExact(track)

        if let exact {
            if exact.instrumental == true { return .instrumental }
            if let lines = exact.parsedSyncedLines { return .synced(lines) }
        }

        let candidates = try await search(track).filter {
            guard let d = $0.duration else { return false }
            return abs(d - track.duration) <= Self.durationTolerance
        }
        if let lines = candidates.lazy.compactMap(\.parsedSyncedLines).first {
            return .synced(lines)
        }

        if let exact, exact.hasPlainLyrics { return .plain(exact.plainLyrics!) }
        if candidates.contains(where: { $0.instrumental == true }) { return .instrumental }
        if let plain = candidates.first(where: \.hasPlainLyrics)?.plainLyrics { return .plain(plain) }
        return .notFound
    }

    func getExact(_ track: Track) async throws -> LRCLibRecord? {
        let url = makeURL("get", [
            "track_name": track.title,
            "artist_name": track.artist,
            "album_name": track.album,
            "duration": String(Int(track.duration.rounded())),
        ])
        let (data, status) = try await http.get(url)
        switch status {
        case 200: return try JSONDecoder().decode(LRCLibRecord.self, from: data)
        case 404: return nil
        default: throw LRCLibError.badStatus(status)
        }
    }

    func search(_ track: Track) async throws -> [LRCLibRecord] {
        let url = makeURL("search", ["track_name": track.title, "artist_name": track.artist])
        let (data, status) = try await http.get(url)
        switch status {
        case 200: return try JSONDecoder().decode([LRCLibRecord].self, from: data)
        case 404: return []
        default: throw LRCLibError.badStatus(status)
        }
    }

    private func makeURL(_ path: String, _ query: KeyValuePairs<String, String>) -> URL {
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        return components.url!
    }
}

/// Caches lookup results per track ID for the app session. Errors are never cached.
public actor LyricsProvider {
    private let client: LRCLibClient
    private var cache: [String: LyricsResult] = [:]

    public init(client: LRCLibClient = LRCLibClient()) {
        self.client = client
    }

    public func lyrics(for track: Track) async throws -> LyricsResult {
        if let cached = cache[track.id] { return cached }
        let result = try await client.lyrics(for: track)
        cache[track.id] = result
        return result
    }
}
