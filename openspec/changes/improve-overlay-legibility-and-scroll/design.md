# Design

## Context

`LyricsOverlayView` currently renders three `Text`s (previous, current, next) from `LyricWindow`'s plain strings, with two soft shadows and `.contentTransition(.opacity)`. `LyricWindow` has the current line index but no identities for the other rows, so SwiftUI can't tell that "next" became "current". Motivation is in proposal.md, and the required behavior is in `specs/lyrics-overlay/spec.md`.

## Goals / Non-Goals

**Goals:**
- A crisp outline that works on any background without AppKit text views.
- Scroll on a single-line advance, crossfade otherwise, driven by a pure rule that is unit-tested.

**Non-Goals:**
- Continuous (time-proportional) scrolling or word-level karaoke.
- Making the outline width or color user-configurable.
- Changing the panel's position, the visibility rules, or the settings.

## Decisions

### Outline: 8-way offset copies behind the text
SwiftUI `Text` has no stroke modifier, and AttributedString stroke attributes are ignored by SwiftUI. The outline is drawn as eight black copies of the same `Text`, offset by ±w in x/y (including diagonals), stacked in a `ZStack` behind the white text. The two soft shadows stay on the composite.
- The width `w` is 1pt divided by the row's scale factor (see below), so the emphasized row's outline is still about 1pt on screen.
- Only the current row is outlined (a user decision during verification: the grey previous and next lines look better without it). The outline copies' opacity is 1 for the current role and 0 otherwise, so it fades in and out along with the scroll animation. The whole row gets the dimming opacity after `.compositingGroup()`, which stops the copies from blending through each other.
- *Alternatives:* a `Canvas` that resolves text and strokes its path (more code, and SwiftUI exposes no glyph paths); an `NSTextField` with `.strokeWidth` (brings AppKit text layout into the SwiftUI stack and breaks the animations). Eight copies of a single line is trivially cheap.
- "1px" from the request is read as 1pt (2 physical pixels on Retina). A literal 1 device pixel would be too thin to help on white.

### Stable rows with identities
`LyricWindow` gains `rows: [LyricRow]`, where each `LyricRow` has `lineIndex`, `text` and `role` (`.previous`, `.current`, `.next`). Before the first line it has a single `.next` row for line 0. The view does a `ForEach(rows, id: \.lineIndex)`, so when the index moves from N to N+1:
- row N−1 is removed (transition: move to the top + fade),
- rows N and N+1 stay, and only their role changes (they animate position, scale and opacity),
- row N+2 is inserted (transition: move from the bottom + fade).

All rows use the same font size. Emphasis is `scaleEffect(1.2, anchor: .trailing)` together with opacity and weight, because SwiftUI interpolates scale smoothly but switches font sizes abruptly. Each row has a fixed height (the base size × 1.2 × the line-height factor), so the stack's layout doesn't change when the roles move, and `OverlayPanel.height(forFontSize:)` becomes `3 × rowHeight + spacing + padding`.

### Scroll vs. crossfade rule
A pure `LyricTransition.kind(from: Int?, to: Int?) -> .scroll | .crossfade | .none` in LyricsCore:
- equal → `.none`
- `nil → 0` or `n → n+1` → `.scroll`
- anything else → `.crossfade`

The view keeps `@State var generation: Int`. On `.crossfade` it increments the generation, and the row stack is wrapped in `.id(generation)` with `.transition(.opacity)`, so SwiftUI swaps the whole stack with a 0.25s fade. On `.scroll` it animates with `.easeInOut(duration: 0.35)`. A track change resets the timeline: the controller sets `.empty` first, and the first window of a new track always crossfades because its generation changes on the transition from an empty window.

### Clipping
The row stack is `.clipped()` to the panel's content, so incoming and outgoing rows fade at the edges instead of drawing outside the panel bounds.

## Risks / Trade-offs

- [Eight copies with shadows per row could cost GPU time while animating] → Only three or four rows are shown at once. The shadows apply to the composited group (`.compositingGroup()`), not to each copy.
- [Scale-based emphasis makes the current line slightly softer than a native larger font] → 1.2× scaling of vector text is drawn after scaling by Core Animation, so it stays sharp. This is checked during manual verification.
- [The 10 Hz tick can land a single-line advance late, right after a seek] → `PlaybackClock` reports seeks, and the rule only compares indices, so a seek that lands exactly one line ahead scrolls. That's acceptable.
- [Very long lines are truncated by `minimumScaleFactor`] → Same as today, so this change doesn't make it worse.

## Migration Plan

Not applicable: rebuild and relaunch the app.
