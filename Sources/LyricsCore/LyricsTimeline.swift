import Foundation

/// The three lines shown on screen. Missing lines are empty strings.
public struct LyricWindow: Sendable, Equatable {
    public static let empty = LyricWindow(index: nil, previous: "", current: "", next: "")
    public static let gapPlaceholder = "♪"

    /// Index of the current line, or nil before the first line.
    public let index: Int?
    public let previous: String
    public let current: String
    public let next: String

    public init(index: Int?, previous: String, current: String, next: String) {
        self.index = index
        self.previous = previous
        self.current = current
        self.next = next
    }
}

/// Picks the current lyric line for a playback position.
public struct LyricsTimeline: Sendable, Equatable {
    public let lines: [LyricLine]

    /// `lines` are expected sorted by time (as produced by `LRCParser`).
    public init(lines: [LyricLine]) {
        self.lines = lines
    }

    /// Index of the last line whose time is at or before `position`, or nil.
    public func currentIndex(at position: TimeInterval) -> Int? {
        var low = 0
        var high = lines.count  // first index with time > position
        while low < high {
            let mid = (low + high) / 2
            if lines[mid].time <= position { low = mid + 1 } else { high = mid }
        }
        return low == 0 ? nil : low - 1
    }

    /// The previous / current / next lines for `position + offset`.
    public func window(at position: TimeInterval, offset: TimeInterval = 0) -> LyricWindow {
        guard !lines.isEmpty else { return .empty }
        guard let i = currentIndex(at: position + offset) else {
            return LyricWindow(index: nil, previous: "", current: "", next: display(0))
        }
        return LyricWindow(
            index: i,
            previous: i > 0 ? display(i - 1) : "",
            current: display(i),
            next: i + 1 < lines.count ? display(i + 1) : ""
        )
    }

    private func display(_ i: Int) -> String {
        let text = lines[i].text
        return text.isEmpty ? LyricWindow.gapPlaceholder : text
    }
}
