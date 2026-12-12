import Foundation

/// A visible lyric row with a stable identity (its line index in the timeline).
public struct LyricRow: Sendable, Equatable, Identifiable {
    public enum Role: Int, Sendable, Equatable {
        case previous = 0, current = 1, next = 2
    }

    public let lineIndex: Int
    public let text: String
    public let role: Role

    public var id: Int { lineIndex }

    public init(lineIndex: Int, text: String, role: Role) {
        self.lineIndex = lineIndex
        self.text = text
        self.role = role
    }
}

extension LyricWindow {
    /// The rows to show, each keyed by its line index so a view can tell that
    /// "next" became "current". Missing lines (empty strings) have no row.
    public var rows: [LyricRow] {
        guard let i = index else {
            return next.isEmpty ? [] : [LyricRow(lineIndex: 0, text: next, role: .next)]
        }
        var rows: [LyricRow] = []
        if i > 0, !previous.isEmpty { rows.append(LyricRow(lineIndex: i - 1, text: previous, role: .previous)) }
        if !current.isEmpty { rows.append(LyricRow(lineIndex: i, text: current, role: .current)) }
        if !next.isEmpty { rows.append(LyricRow(lineIndex: i + 1, text: next, role: .next)) }
        return rows
    }
}

/// How the overlay should animate from one window to the next.
public enum LyricTransition: Sendable, Equatable {
    case none
    case scroll
    case crossfade

    /// Single-line advances (including reaching the first line) scroll. Everything else
    /// (seeks, going back, multi-line jumps, appearing from or going to nothing) crossfades.
    public static func kind(from old: LyricWindow, to new: LyricWindow) -> LyricTransition {
        if old == new { return .none }
        if old.rows.isEmpty || new.rows.isEmpty { return .crossfade }
        return kind(from: old.index, to: new.index)
    }

    public static func kind(from old: Int?, to new: Int?) -> LyricTransition {
        switch (old, new) {
        case let (a, b) where a == b: return .crossfade  // same line, different content
        case (nil, 0?): return .scroll
        case let (a?, b?) where b == a + 1: return .scroll
        default: return .crossfade
        }
    }
}
