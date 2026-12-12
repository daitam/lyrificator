import Foundation
import Testing
@testable import LyricsCore

/// Stub HTTP client: routes by path (`get` / `search`) and records requests.
final class StubHTTP: HTTPClient, @unchecked Sendable {
    var responses: [String: (Data, Int)] = [:]
    var error: Error?
    private(set) var requests: [URL] = []
    private let lock = NSLock()

    func get(_ url: URL) async throws -> (Data, Int) {
        lock.withLock { requests.append(url) }
        if let error { throw error }
        return responses[url.lastPathComponent] ?? (Data(), 404)
    }

    func set(_ path: String, _ json: String, status: Int = 200) {
        responses[path] = (Data(json.utf8), status)
    }
}

let sampleTrack = Track(id: "spotify:track:1", title: "Song", artist: "Band", album: "Album", duration: 200.4)

@Suite struct LRCLibDecodingTests {
    @Test func decodesGetResponse() throws {
        let json = """
        {"id":1,"trackName":"Song","artistName":"Band","albumName":"Album","duration":200,
         "instrumental":false,"plainLyrics":"Hello","syncedLyrics":"[00:01.00]Hello"}
        """
        let r = try JSONDecoder().decode(LRCLibRecord.self, from: Data(json.utf8))
        #expect(r.duration == 200)
        #expect(r.parsedSyncedLines == [LyricLine(time: 1, text: "Hello")])
    }

    @Test func decodesSearchResponseWithNulls() throws {
        let json = """
        [{"id":2,"trackName":"Song","artistName":"Band","albumName":null,"duration":199.5,
          "instrumental":false,"plainLyrics":null,"syncedLyrics":null}]
        """
        let r = try JSONDecoder().decode([LRCLibRecord].self, from: Data(json.utf8))
        #expect(r.count == 1)
        #expect(r[0].parsedSyncedLines == nil)
        #expect(!r[0].hasPlainLyrics)
    }
}

@Suite struct LRCLibClientTests {
    @Test func exactHitWithSyncedLyrics() async throws {
        let http = StubHTTP()
        http.set("get", #"{"duration":200,"syncedLyrics":"[00:01.00]Hi"}"#)
        let result = try await LRCLibClient(http: http).lyrics(for: sampleTrack)
        #expect(result == .synced([LyricLine(time: 1, text: "Hi")]))
        #expect(http.requests.count == 1)

        let query = URLComponents(url: http.requests[0], resolvingAgainstBaseURL: false)!.queryItems!
        let dict = Dictionary(uniqueKeysWithValues: query.map { ($0.name, $0.value ?? "") })
        #expect(dict == ["track_name": "Song", "artist_name": "Band", "album_name": "Album", "duration": "200"])
    }

    @Test func fallsBackToSearchWithinTolerance() async throws {
        let http = StubHTTP()
        http.set("get", "{}", status: 404)
        http.set("search", """
        [{"duration":150,"syncedLyrics":"[00:01.00]Wrong"},
         {"duration":202,"syncedLyrics":"[00:02.00]Right"}]
        """)
        let result = try await LRCLibClient(http: http).lyrics(for: sampleTrack)
        #expect(result == .synced([LyricLine(time: 2, text: "Right")]))
    }

    @Test func searchDurationMismatchIsNotFound() async throws {
        let http = StubHTTP()
        http.set("search", #"[{"duration":210,"syncedLyrics":"[00:01.00]Far"}]"#)
        #expect(try await LRCLibClient(http: http).lyrics(for: sampleTrack) == .notFound)
    }

    @Test func instrumental() async throws {
        let http = StubHTTP()
        http.set("get", #"{"duration":200,"instrumental":true}"#)
        #expect(try await LRCLibClient(http: http).lyrics(for: sampleTrack) == .instrumental)
    }

    @Test func plainOnly() async throws {
        let http = StubHTTP()
        http.set("get", #"{"duration":200,"plainLyrics":"Just words"}"#)
        http.set("search", "[]")
        #expect(try await LRCLibClient(http: http).lyrics(for: sampleTrack) == .plain("Just words"))
    }

    @Test func serverErrorThrows() async {
        let http = StubHTTP()
        http.set("get", "", status: 500)
        await #expect(throws: LRCLibError.badStatus(500)) {
            try await LRCLibClient(http: http).lyrics(for: sampleTrack)
        }
    }
}

@Suite struct LyricsProviderTests {
    @Test func cachesResultsIncludingNotFound() async throws {
        let http = StubHTTP()  // everything 404 → notFound
        let provider = LyricsProvider(client: LRCLibClient(http: http))
        #expect(try await provider.lyrics(for: sampleTrack) == .notFound)
        let count = http.requests.count
        #expect(try await provider.lyrics(for: sampleTrack) == .notFound)
        #expect(http.requests.count == count)
    }

    @Test func doesNotCacheNetworkErrors() async throws {
        let http = StubHTTP()
        http.error = URLError(.timedOut)
        let provider = LyricsProvider(client: LRCLibClient(http: http))
        await #expect(throws: URLError.self) { try await provider.lyrics(for: sampleTrack) }

        http.error = nil
        http.set("get", #"{"duration":200,"syncedLyrics":"[00:01.00]Back"}"#)
        #expect(try await provider.lyrics(for: sampleTrack) == .synced([LyricLine(time: 1, text: "Back")]))
    }
}
