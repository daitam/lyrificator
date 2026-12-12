import Testing
@testable import LyricsCore

@Suite struct LyricRowsTests {
    let timeline = LyricsTimeline(lines: [
        LyricLine(time: 5, text: "First"),
        LyricLine(time: 10, text: ""),
        LyricLine(time: 15, text: "Last"),
    ])

    @Test func midSongRows() {
        #expect(timeline.window(at: 11).rows == [
            LyricRow(lineIndex: 0, text: "First", role: .previous),
            LyricRow(lineIndex: 1, text: "♪", role: .current),
            LyricRow(lineIndex: 2, text: "Last", role: .next),
        ])
    }

    @Test func beforeFirstLineHasSingleNextRow() {
        #expect(timeline.window(at: 0).rows == [LyricRow(lineIndex: 0, text: "First", role: .next)])
    }

    @Test func firstLineHasNoPreviousRow() {
        #expect(timeline.window(at: 6).rows.map(\.role) == [.current, .next])
    }

    @Test func lastLineHasNoNextRow() {
        #expect(timeline.window(at: 99).rows == [
            LyricRow(lineIndex: 1, text: "♪", role: .previous),
            LyricRow(lineIndex: 2, text: "Last", role: .current),
        ])
    }

    @Test func emptyWindowHasNoRows() {
        #expect(LyricWindow.empty.rows.isEmpty)
    }
}

@Suite struct LyricTransitionTests {
    let timeline = LyricsTimeline(lines: (0..<10).map { LyricLine(time: Double($0) * 5 + 5, text: "L\($0)") })

    @Test(arguments: [
        (Int?.none, Int?.some(0), LyricTransition.scroll),
        (Int?.some(3), Int?.some(4), .scroll),
        (Int?.some(3), Int?.some(5), .crossfade),
        (Int?.some(4), Int?.some(3), .crossfade),
        (Int?.some(4), Int?.none, .crossfade),
        (Int?.none, Int?.some(2), .crossfade),
    ])
    func indexRule(from: Int?, to: Int?, expected: LyricTransition) {
        #expect(LyricTransition.kind(from: from, to: to) == expected)
    }

    @Test func unchangedWindowIsNone() {
        let w = timeline.window(at: 12)
        #expect(LyricTransition.kind(from: w, to: w) == .none)
    }

    @Test func singleAdvanceScrolls() {
        #expect(LyricTransition.kind(from: timeline.window(at: 12), to: timeline.window(at: 16)) == .scroll)
    }

    @Test func reachingFirstLineScrolls() {
        #expect(LyricTransition.kind(from: timeline.window(at: 1), to: timeline.window(at: 6)) == .scroll)
    }

    @Test func seekCrossfades() {
        #expect(LyricTransition.kind(from: timeline.window(at: 12), to: timeline.window(at: 40)) == .crossfade)
    }

    @Test func appearingFromEmptyCrossfades() {
        #expect(LyricTransition.kind(from: .empty, to: timeline.window(at: 12)) == .crossfade)
    }
}
