import Foundation

/// The outcome of a lyrics lookup.
public enum LyricsResult: Sendable, Equatable {
    case synced([LyricLine])
    case plain(String)
    case instrumental
    case notFound
}

/// A record from the LRCLIB API (`/api/get` returns one, `/api/search` returns an array).
public struct LRCLibRecord: Decodable, Sendable, Equatable {
    public let id: Int?
    public let trackName: String?
    public let artistName: String?
    public let albumName: String?
    public let duration: Double?
    public let instrumental: Bool?
    public let plainLyrics: String?
    public let syncedLyrics: String?

    public init(id: Int? = nil, trackName: String? = nil, artistName: String? = nil, albumName: String? = nil,
                duration: Double? = nil, instrumental: Bool? = nil, plainLyrics: String? = nil, syncedLyrics: String? = nil) {
        self.id = id
        self.trackName = trackName
        self.artistName = artistName
        self.albumName = albumName
        self.duration = duration
        self.instrumental = instrumental
        self.plainLyrics = plainLyrics
        self.syncedLyrics = syncedLyrics
    }

    /// Parsed synced lines, or nil if there are none.
    var parsedSyncedLines: [LyricLine]? {
        guard let synced = syncedLyrics, !synced.isEmpty else { return nil }
        let lines = LRCParser.parse(synced)
        return lines.isEmpty ? nil : lines
    }

    var hasPlainLyrics: Bool {
        !(plainLyrics?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }
}
