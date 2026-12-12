import Testing
@testable import LyricsCore

@Suite struct PlayerSnapshotTests {
    let full = RawSpotifyFields(state: "playing", id: "spotify:track:abc", name: "Song", artist: "Band",
                                album: "Album", durationMs: 215_000, position: 12.5)

    @Test func playing() {
        let s = PlayerSnapshot(raw: full)
        #expect(s.state == .playing)
        #expect(s.track == Track(id: "spotify:track:abc", title: "Song", artist: "Band", album: "Album", duration: 215))
        #expect(s.position == 12.5)
        #expect(!s.permissionDenied)
    }

    @Test func paused() {
        var raw = full
        raw.state = "paused"
        #expect(PlayerSnapshot(raw: raw).state == .paused)
    }

    @Test func stopped() {
        #expect(PlayerSnapshot(raw: RawSpotifyFields(state: "stopped")) == PlayerSnapshot(state: .stopped))
    }

    @Test func malformedInputIsStoppedWithoutTrack() {
        var missingID = full
        missingID.id = ""
        var missingDuration = full
        missingDuration.durationMs = nil
        for raw in [missingID, missingDuration, RawSpotifyFields(state: nil), RawSpotifyFields(state: "weird")] {
            let s = PlayerSnapshot(raw: raw)
            #expect(s.state == .stopped)
            #expect(s.track == nil)
        }
    }

    @Test func negativePositionClamped() {
        var raw = full
        raw.position = -1
        #expect(PlayerSnapshot(raw: raw).position == 0)
    }
}
