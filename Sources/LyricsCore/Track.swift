import Foundation

/// A track as reported by Spotify.
public struct Track: Sendable, Equatable, Hashable {
    /// Spotify URI, e.g. `spotify:track:…`.
    public let id: String
    public let title: String
    public let artist: String
    public let album: String
    /// Duration in seconds.
    public let duration: TimeInterval

    public init(id: String, title: String, artist: String, album: String, duration: TimeInterval) {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
    }
}
