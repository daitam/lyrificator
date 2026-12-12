import Foundation
import LyricsCore

/// User settings persisted in UserDefaults; values are clamped on write.
@MainActor
final class Settings: ObservableObject {
    private enum Key {
        static let overlayEnabled = "overlayEnabled"
        static let fontSize = "fontSize"
        static let timingOffset = "timingOffset"
    }

    private let defaults: UserDefaults

    @Published var overlayEnabled: Bool {
        didSet { defaults.set(overlayEnabled, forKey: Key.overlayEnabled) }
    }

    @Published var fontSize: Double {
        didSet {
            // Assigning inside didSet does not re-trigger it, so save after clamping.
            let clamped = SettingsLimits.clampFontSize(fontSize)
            if clamped != fontSize { fontSize = clamped }
            defaults.set(fontSize, forKey: Key.fontSize)
        }
    }

    @Published var timingOffset: Double {
        didSet {
            let clamped = SettingsLimits.clampOffset(timingOffset)
            if clamped != timingOffset { timingOffset = clamped }
            defaults.set(timingOffset, forKey: Key.timingOffset)
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Key.overlayEnabled: true,
            Key.fontSize: SettingsLimits.defaultFontSize,
            Key.timingOffset: 0.0,
        ])
        overlayEnabled = defaults.bool(forKey: Key.overlayEnabled)
        fontSize = SettingsLimits.clampFontSize(defaults.double(forKey: Key.fontSize))
        timingOffset = SettingsLimits.clampOffset(defaults.double(forKey: Key.timingOffset))
    }

    func largerText() { fontSize += SettingsLimits.fontSizeStep }
    func smallerText() { fontSize -= SettingsLimits.fontSizeStep }
    func lyricsEarlier() { timingOffset += SettingsLimits.offsetStep }
    func lyricsLater() { timingOffset -= SettingsLimits.offsetStep }
    func resetOffset() { timingOffset = 0 }
}
