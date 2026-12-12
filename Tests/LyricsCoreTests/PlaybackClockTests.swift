import Testing
@testable import LyricsCore

@Suite struct PlaybackClockTests {
    @Test func advancesWhilePlaying() {
        var clock = PlaybackClock()
        clock.update(position: 10, isPlaying: true, at: 100)
        #expect(abs(clock.position(at: 100.3) - 10.3) < 1e-9)
    }

    @Test func frozenWhilePaused() {
        var clock = PlaybackClock()
        clock.update(position: 10, isPlaying: false, at: 100)
        #expect(clock.position(at: 105) == 10)
    }

    @Test func resetsOnSeek() {
        var clock = PlaybackClock()
        clock.update(position: 10, isPlaying: true, at: 100)
        let seek = clock.update(position: 60, isPlaying: true, at: 100.5)
        #expect(seek)
        #expect(abs(clock.position(at: 101) - 60.5) < 1e-9)
    }

    @Test func normalSampleIsNotASeek() {
        var clock = PlaybackClock()
        clock.update(position: 10, isPlaying: true, at: 100)
        let seek = clock.update(position: 10.52, isPlaying: true, at: 100.5)
        #expect(!seek)
    }
}
