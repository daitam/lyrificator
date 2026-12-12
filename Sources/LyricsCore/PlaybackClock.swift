import Foundation

/// Turns sparse position samples into a smoothly advancing playback position.
///
/// Times are monotonic seconds (e.g. `ProcessInfo.processInfo.systemUptime`), passed in
/// explicitly so the clock can be tested.
public struct PlaybackClock: Sendable, Equatable {
    /// Differences above this between predicted and sampled position count as a seek.
    public static let seekThreshold: TimeInterval = 1.5

    private var position: TimeInterval = 0
    private var sampledAt: TimeInterval = 0
    public private(set) var isPlaying = false

    public init() {}

    /// Records a sample from the player. Returns true if it looks like a seek
    /// (or a play/pause change). The clock always resets to the sample, so drift cannot build up.
    @discardableResult
    public mutating func update(position newPosition: TimeInterval, isPlaying playing: Bool, at now: TimeInterval) -> Bool {
        let predicted = position(at: now)
        let jumped = abs(predicted - newPosition) > Self.seekThreshold || playing != isPlaying
        position = newPosition
        sampledAt = now
        isPlaying = playing
        return jumped
    }

    /// The interpolated position at monotonic time `now`.
    public func position(at now: TimeInterval) -> TimeInterval {
        guard isPlaying else { return position }
        return position + max(0, now - sampledAt)
    }
}
