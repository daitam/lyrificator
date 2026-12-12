import Foundation

public enum PlayerState: String, Sendable, Equatable {
    case playing, paused, stopped, notRunning
}

/// One sample of Spotify's state.
public struct PlayerSnapshot: Sendable, Equatable {
    public var state: PlayerState
    public var track: Track?
    /// Playback position in seconds.
    public var position: TimeInterval
    /// True when macOS refused Automation permission (state is then `.notRunning`).
    public var permissionDenied: Bool

    public init(state: PlayerState, track: Track? = nil, position: TimeInterval = 0, permissionDenied: Bool = false) {
        self.state = state
        self.track = track
        self.position = position
        self.permissionDenied = permissionDenied
    }

    public static let notRunning = PlayerSnapshot(state: .notRunning)
    public static let permissionDeniedSnapshot = PlayerSnapshot(state: .notRunning, permissionDenied: true)
}

/// The raw values returned by the Spotify AppleScript, before validation.
public struct RawSpotifyFields: Sendable, Equatable {
    public var state: String?
    public var id: String?
    public var name: String?
    public var artist: String?
    public var album: String?
    public var durationMs: Double?
    public var position: Double?

    public init(state: String?, id: String? = nil, name: String? = nil, artist: String? = nil,
                album: String? = nil, durationMs: Double? = nil, position: Double? = nil) {
        self.state = state
        self.id = id
        self.name = name
        self.artist = artist
        self.album = album
        self.durationMs = durationMs
        self.position = position
    }
}

extension PlayerSnapshot {
    /// Maps raw AppleScript output to a snapshot. Malformed or incomplete data yields
    /// `.stopped` without a track rather than failing.
    public init(raw: RawSpotifyFields) {
        let state: PlayerState
        switch raw.state?.lowercased() {
        case "playing": state = .playing
        case "paused": state = .paused
        default: state = .stopped
        }

        guard state != .stopped,
              let id = raw.id, !id.isEmpty,
              let name = raw.name, !name.isEmpty,
              let durationMs = raw.durationMs, durationMs > 0
        else {
            self.init(state: .stopped)
            return
        }

        let track = Track(id: id, title: name, artist: raw.artist ?? "", album: raw.album ?? "",
                          duration: durationMs / 1000)
        self.init(state: state, track: track, position: max(0, raw.position ?? 0))
    }
}
