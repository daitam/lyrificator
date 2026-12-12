import Foundation

/// What the menu shows about the current lyrics.
public enum LyricsStatus: Sendable, Equatable {
    case spotifyNotRunning
    case permissionNeeded
    case nothingPlaying
    case loading
    case synced
    case plainOnly
    case instrumental
    case notFound

    public var label: String {
        switch self {
        case .spotifyNotRunning: "Spotify is not running"
        case .permissionNeeded: "Permission needed: allow control of Spotify in System Settings → Privacy & Security → Automation"
        case .nothingPlaying: "Nothing playing"
        case .loading: "Loading lyrics…"
        case .synced: "Synced lyrics"
        case .plainOnly: "Only unsynced lyrics available"
        case .instrumental: "Instrumental"
        case .notFound: "No lyrics found"
        }
    }

    public init(result: LyricsResult) {
        switch result {
        case .synced: self = .synced
        case .plain: self = .plainOnly
        case .instrumental: self = .instrumental
        case .notFound: self = .notFound
        }
    }
}

public enum OverlayRules {
    /// The overlay is visible only when enabled, Spotify is playing, and synced lyrics exist
    /// for the current track.
    public static func shouldShow(enabled: Bool, state: PlayerState, status: LyricsStatus) -> Bool {
        enabled && state == .playing && status == .synced
    }
}

/// Ranges and steps for user settings.
public enum SettingsLimits {
    public static let fontSizeRange: ClosedRange<Double> = 12...36
    public static let fontSizeStep: Double = 2
    public static let defaultFontSize: Double = 18

    public static let offsetRange: ClosedRange<Double> = -5...5
    public static let offsetStep: Double = 0.25

    public static func clampFontSize(_ value: Double) -> Double {
        min(max(value, fontSizeRange.lowerBound), fontSizeRange.upperBound)
    }

    public static func clampOffset(_ value: Double) -> Double {
        // Snap to the step grid to avoid floating-point drift (e.g. 0.7500000001).
        let snapped = (value / offsetStep).rounded() * offsetStep
        return min(max(snapped, offsetRange.lowerBound), offsetRange.upperBound)
    }

    public static func formatOffset(_ value: Double) -> String {
        value == 0 ? "0 s" : String(format: "%+.2f s", value)
    }
}
