import LyricsCore
import SwiftUI

struct MenuContent: View {
    @ObservedObject var controller: LyricsController
    @ObservedObject var settings: Settings

    var body: some View {
        if let track = controller.track {
            Text("\(track.title) — \(track.artist)")
        }
        Text(controller.status.label)

        Divider()

        Toggle("Show Lyrics", isOn: $settings.overlayEnabled)

        Divider()

        Text("Text Size: \(Int(settings.fontSize)) pt")
        Button("Larger Text") { settings.largerText() }
            .keyboardShortcut("+")
            .disabled(settings.fontSize >= SettingsLimits.fontSizeRange.upperBound)
        Button("Smaller Text") { settings.smallerText() }
            .keyboardShortcut("-")
            .disabled(settings.fontSize <= SettingsLimits.fontSizeRange.lowerBound)

        Divider()

        Text("Timing Offset: \(SettingsLimits.formatOffset(settings.timingOffset))")
        Button("Lyrics Earlier (+0.25 s)") { settings.lyricsEarlier() }
            .disabled(settings.timingOffset >= SettingsLimits.offsetRange.upperBound)
        Button("Lyrics Later (−0.25 s)") { settings.lyricsLater() }
            .disabled(settings.timingOffset <= SettingsLimits.offsetRange.lowerBound)
        Button("Reset Offset") { settings.resetOffset() }
            .disabled(settings.timingOffset == 0)

        Divider()

        Text("Lyrics from LRCLIB")
        Button("Quit Lyrificator") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}
