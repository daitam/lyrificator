import Testing
@testable import LyricsCore

@Suite struct LRCParserTests {
    @Test func parsesTimestampFormats() {
        let lines = LRCParser.parse("""
        [00:01]One
        [00:02.5]Two
        [00:03.25]Three
        [00:04.125]Four
        [01:05:50]Five
        """)
        #expect(lines.map(\.time) == [1, 2.5, 3.25, 4.125, 65.5])
        #expect(lines.map(\.text) == ["One", "Two", "Three", "Four", "Five"])
    }

    @Test func multipleTimestampsProduceMultipleLines() {
        let lines = LRCParser.parse("[00:10.00][00:50.00]Chorus\n[00:20.00]Verse")
        #expect(lines == [
            LyricLine(time: 10, text: "Chorus"),
            LyricLine(time: 20, text: "Verse"),
            LyricLine(time: 50, text: "Chorus"),
        ])
    }

    @Test func ignoresMetadataAndMalformedLines() {
        let lines = LRCParser.parse("""
        [ar:Artist]
        [ti:Title]
        no timestamp here
        [xx:yy]bad
        [00:99.00]bad seconds
        [00:05.00]Good
        """)
        #expect(lines == [LyricLine(time: 5, text: "Good")])
    }

    @Test func keepsEmptyTextAndTrimsWhitespace() {
        let lines = LRCParser.parse("[00:01.00]  Hello  \r\n[00:02.00]\n")
        #expect(lines == [LyricLine(time: 1, text: "Hello"), LyricLine(time: 2, text: "")])
    }

    @Test func sortsOutOfOrderInput() {
        let lines = LRCParser.parse("[00:30.00]B\n[00:10.00]A")
        #expect(lines.map(\.text) == ["A", "B"])
    }
}
