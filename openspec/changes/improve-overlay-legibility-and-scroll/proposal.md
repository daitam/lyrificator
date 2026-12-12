# Proposal

## Why

Over white or very light windows, the overlay's white text relies only on a soft shadow and is hard to read. Line changes also crossfade in place, so the lyrics seem to jump instead of flowing the way you read them. Fixing both makes the overlay readable anywhere and easier on the eyes.

## What Changes

- The current (emphasized) lyric line gets a crisp 1pt black outline, on top of the existing soft shadow. The dimmed previous and next lines stay without one.
- When the lyrics advance by one line, the three-line view scrolls up smoothly: the new line enters from the bottom, the oldest line leaves at the top, and the emphasis (size and brightness) moves to the new current line in a smooth animation.
- Changes that aren't a single step forward (seeks, skipping back, jumping several lines, or a new track) keep a short crossfade, so the overlay doesn't scroll through many lines.

## Capabilities

### New Capabilities
<!-- None -->

### Modified Capabilities
- `lyrics-overlay`: the "Legibility" requirement now requires a 1pt black outline on the current line, in addition to the shadow, and the "Line transitions" requirement changes from crossfade-only to a smooth upward scroll for single-line advances, keeping the crossfade for jumps.

## Impact

- Code: `Sources/Lyrificator/LyricsOverlayView.swift` (rendering and animation), `Sources/Lyrificator/OverlayPanel.swift` (height, if row sizing changes), and small additions to `Sources/LyricsCore/LyricsTimeline.swift` (stable row identities and a pure transition-kind rule, both unit-tested).
- No changes to settings, the menu, the Spotify integration or lyrics retrieval. No new dependencies.
