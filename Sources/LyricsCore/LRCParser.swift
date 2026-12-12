import Foundation

/// One timed lyric line.
public struct LyricLine: Sendable, Equatable {
    public let time: TimeInterval
    public let text: String

    public init(time: TimeInterval, text: String) {
        self.time = time
        self.text = text
    }
}

/// Parses LRC-formatted synced lyrics.
///
/// Supports `[mm:ss]`, `[mm:ss.xx]`, `[mm:ss.xxx]` (also `:` as the fraction separator)
/// and several leading timestamps per line. Metadata tags (`[ar:...]`) and lines
/// without a valid timestamp are ignored.
public enum LRCParser {
    public static func parse(_ text: String) -> [LyricLine] {
        var result: [LyricLine] = []
        for rawLine in text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline) {
            var rest = Substring(rawLine).drop(while: { $0 == " " || $0 == "\t" })
            var times: [TimeInterval] = []

            while rest.first == "[", let close = rest.firstIndex(of: "]") {
                let tag = rest[rest.index(after: rest.startIndex)..<close]
                guard let time = parseTimestamp(tag) else { break }
                times.append(time)
                rest = rest[rest.index(after: close)...]
            }

            guard !times.isEmpty else { continue }
            let lyric = rest.trimmingCharacters(in: .whitespaces)
            result.append(contentsOf: times.map { LyricLine(time: $0, text: lyric) })
        }
        // Stable sort by time: keeps the original order for equal timestamps.
        return result.enumerated()
            .sorted { $0.element.time != $1.element.time ? $0.element.time < $1.element.time : $0.offset < $1.offset }
            .map(\.element)
    }

    /// Parses `mm:ss`, `mm:ss.f`, `mm:ss.ff`, `mm:ss.fff` (or `:` before the fraction).
    static func parseTimestamp(_ tag: Substring) -> TimeInterval? {
        let parts = tag.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count == 2 || parts.count == 3 else { return nil }

        guard let minutes = Int(parts[0]), minutes >= 0 else { return nil }

        let secondsPart: Substring
        var fractionPart: Substring?
        if parts.count == 3 {
            secondsPart = parts[1]
            fractionPart = parts[2]
        } else {
            let sec = parts[1].split(separator: ".", omittingEmptySubsequences: false)
            guard sec.count == 1 || sec.count == 2 else { return nil }
            secondsPart = sec[0]
            fractionPart = sec.count == 2 ? sec[1] : nil
        }

        guard (1...2).contains(secondsPart.count), secondsPart.allSatisfy(\.isASCIIDigit),
              let seconds = Int(secondsPart), seconds < 60 else { return nil }

        var fraction = 0.0
        if let f = fractionPart {
            guard (1...3).contains(f.count), f.allSatisfy(\.isASCIIDigit),
                  let value = Double("0." + f) else { return nil }
            fraction = value
        }
        return Double(minutes * 60 + seconds) + fraction
    }
}

private extension Character {
    var isASCIIDigit: Bool { isASCII && isNumber }
}
