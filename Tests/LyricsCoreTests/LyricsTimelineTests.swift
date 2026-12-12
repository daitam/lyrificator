import Testing
@testable import LyricsCore

@Suite struct LyricsTimelineTests {
    let timeline = LyricsTimeline(lines: [
        LyricLine(time: 5, text: "First"),
        LyricLine(time: 10, text: "Second"),
        LyricLine(time: 15, text: ""),
        LyricLine(time: 20, text: "Last"),
    ])

    @Test func betweenTwoLinesPicksEarlier() {
        let w = timeline.window(at: 12)
        #expect(w == LyricWindow(index: 1, previous: "First", current: "Second", next: "♪"))
    }

    @Test func exactTimestampIsCurrent() {
        #expect(timeline.window(at: 10).index == 1)
    }

    @Test func beforeFirstLineShowsFirstAsNext() {
        #expect(timeline.window(at: 1) == LyricWindow(index: nil, previous: "", current: "", next: "First"))
    }

    @Test func positiveOffsetSwitchesEarlier() {
        #expect(timeline.window(at: 9.6, offset: 0.5).current == "Second")
        #expect(timeline.window(at: 9.6, offset: 0).current == "First")
    }

    @Test func negativeOffsetSwitchesLater() {
        #expect(timeline.window(at: 10.2, offset: -0.5).current == "First")
    }

    @Test func lastLineHasEmptyNext() {
        #expect(timeline.window(at: 300) == LyricWindow(index: 3, previous: "♪", current: "Last", next: ""))
    }

    @Test func emptyTextShowsPlaceholder() {
        #expect(timeline.window(at: 16).current == "♪")
    }

    @Test func emptyTimeline() {
        #expect(LyricsTimeline(lines: []).window(at: 10) == .empty)
    }
}
