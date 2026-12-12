import Testing
@testable import LyricsCore

@Suite struct OverlayRulesTests {
    @Test func happyPath() {
        #expect(OverlayRules.shouldShow(enabled: true, state: .playing, status: .synced))
    }

    @Test func disabledHides() {
        #expect(!OverlayRules.shouldShow(enabled: false, state: .playing, status: .synced))
    }

    @Test(arguments: [PlayerState.paused, .stopped, .notRunning])
    func notPlayingHides(state: PlayerState) {
        #expect(!OverlayRules.shouldShow(enabled: true, state: state, status: .synced))
    }

    @Test(arguments: [LyricsStatus.notFound, .plainOnly, .instrumental, .loading, .permissionNeeded])
    func noSyncedLyricsHides(status: LyricsStatus) {
        #expect(!OverlayRules.shouldShow(enabled: true, state: .playing, status: status))
    }

    @Test func statusFromResult() {
        #expect(LyricsStatus(result: .notFound).label == "No lyrics found")
        #expect(LyricsStatus(result: .synced([])) == .synced)
    }
}

@Suite struct SettingsLimitsTests {
    @Test func fontSizeClamped() {
        #expect(SettingsLimits.clampFontSize(40) == 36)
        #expect(SettingsLimits.clampFontSize(10) == 12)
        #expect(SettingsLimits.clampFontSize(20) == 20)
    }

    @Test func offsetClampedAndSnapped() {
        #expect(SettingsLimits.clampOffset(5.25) == 5)
        #expect(SettingsLimits.clampOffset(-6) == -5)
        #expect(SettingsLimits.clampOffset(0.1 + 0.15) == 0.25)
    }

    @Test func offsetFormatting() {
        #expect(SettingsLimits.formatOffset(0) == "0 s")
        #expect(SettingsLimits.formatOffset(0.25) == "+0.25 s")
        #expect(SettingsLimits.formatOffset(-1.5) == "-1.50 s")
    }
}
