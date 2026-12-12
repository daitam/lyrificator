# Tasks

## 1. LyricsCore: row identities and transition rule

- [x] 1.1 Add `LyricRow` (lineIndex, text, role) and `LyricWindow.rows` built by `LyricsTimeline.window(at:offset:)` (before-first → single `.next` row for line 0; last line → no `.next` row; "♪" placeholder preserved), keeping the existing string fields; verify with new `LyricsTimelineTests` cases for mid-song, before-first and last-line rows
- [x] 1.2 Add `LyricTransition.kind(from:to:)` (equal → none, nil→0 and n→n+1 → scroll, otherwise crossfade); verify with parameterized Swift Testing cases including backwards, +2 and nil transitions

## 2. Overlay rendering

- [x] 2.1 Add an outlined-text view (8 black copies offset by 1pt ÷ scale behind white text, compositing group, shared opacity, existing soft shadows) and use it for every row; outline only on the current row, fading with role changes; verify by building and checking the overlay over a white window (the current line has a 1pt black outline, and the dimmed lines have none)
- [x] 2.2 Rework `LyricsOverlayView` to `ForEach(rows, id: \.lineIndex)` with uniform font, role-based `scaleEffect(1.2, anchor: .trailing)`, opacity and fixed row height, move-and-fade insert/remove transitions, a 0.35s ease for `.scroll` and a generation-keyed 0.25s crossfade for `.crossfade`, plus clipping; update `OverlayPanel.height(forFontSize:)` to fit three fixed rows; verify by building and checking that a single-line advance scrolls up smoothly and that seeking with Spotify (`osascript -e 'tell application "Spotify" to set player position to 30'`) crossfades

## 3. Verification

- [x] 3.1 Run `swift test` and `scripts/build-app.sh`, relaunch the app, and confirm with the user over a white window and a dark window: outline readable, scroll smooth with no layout jumps, emphasis animates, seeks and new tracks crossfade, text-size changes still resize correctly; record the results in the README verification checklist
