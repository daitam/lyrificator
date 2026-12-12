# Tasks

## 1. Project scaffolding

- [x] 1.1 Create `Package.swift` (tools 6.0, macOS 14, targets `LyricsCore`, `SpotifyLyrics`, `LyricsCoreTests`), a `.gitignore`, and placeholder sources; verify with `swift build`
- [x] 1.2 Add `Resources/Info.plist` (bundle id `com.local.SpotifyLyricsOverlay`, `LSUIElement`, `NSAppleEventsUsageDescription`, min OS 14) and `scripts/build-app.sh` (release build → `build/SpotifyLyrics.app` → ad-hoc codesign); verify that the script produces an app bundle that passes `codesign --verify`

## 2. LyricsCore: parsing and sync

- [x] 2.1 Implement `LyricLine` and `LRCParser` (mm:ss, .xx, .xxx, multiple timestamps, metadata/malformed lines skipped, sorted output); verify with Swift Testing tests for each lyrics-sync parsing scenario
- [x] 2.2 Implement `LyricsTimeline` (binary search, offset, prev/current/next window, "♪" for empty text, empty before the first line and after the last); verify with tests for the between-lines, before-first, positive-offset, last-line and instrumental-gap scenarios
- [x] 2.3 Implement `PlaybackClock` interpolation with an injectable clock; verify with tests for advancing while playing, frozen when paused, and reset after a seek

## 3. LyricsCore: LRCLIB retrieval

- [x] 3.1 Implement `Track`, `LyricsResult`, and Codable LRCLIB response models; verify that decoding tests pass against sample JSON for the get and search responses
- [x] 3.2 Implement `LRCLibClient` (exact get → search fallback within ±3s, outcome mapping, 10s timeout, User-Agent, HTTP behind a protocol) and a caching actor (cache results but not transport errors); verify with tests using a stub HTTP client for exact hit, fallback, duration mismatch, instrumental, plain-only, cache hit (no second request) and a network error that isn't cached

## 4. Spotify playback tracking

- [x] 4.1 Implement `SpotifyMonitor`: a running check through `NSRunningApplication`, a compiled AppleScript run on a serial queue, snapshot parsing (duration ms → s), mapping -1743 to permission-denied, a 0.5s/2s poll, and an immediate re-poll on `com.spotify.client.PlaybackStateChanged`; verify by running the app with Spotify playing, pausing, skipping and quitting Spotify, and checking the logged snapshots
- [x] 4.2 Unit-test the pure AppleScript-result → `PlayerSnapshot` mapping (moved into LyricsCore) for playing/paused/stopped and malformed input; verify with `swift test`

## 5. Controller, overlay and menu

- [x] 5.1 Implement `Settings` (@AppStorage keys with clamping) and `LyricsController` (@MainActor: track-change → fetch with stale-result discard, 10 Hz timeline updates, the `shouldShowOverlay` rule, status text); verify that the unit-tested visibility rule (pure function in LyricsCore) covers the disabled, paused, no-synced and happy-path cases
- [x] 5.2 Implement `OverlayPanel` (borderless non-activating, clear, statusBar level, click-through, all Spaces + full-screen, bottom-right with a 24pt margin, re-placed on screen changes) and `LyricsOverlayView` (three right-aligned lines, emphasized current line, shadow, ≤0.3s crossfade); verify manually that it shows over full-screen apps, clicks pass through, and the frontmost app doesn't change
- [x] 5.3 Implement the `MenuBarExtra` menu (now playing, status, show toggle, larger/smaller text, offset earlier/later/reset showing the current value, Quit) and the `@main` app wiring; verify manually that there's no Dock icon, each control works right away, and settings persist after a relaunch

## 6. Integration and docs

- [x] 6.1 Run `swift test` and `scripts/build-app.sh` from a clean checkout; verify that all tests pass and `build/SpotifyLyrics.app` launches
- [x] 6.2 End-to-end check with real Spotify: lyrics appear in the bottom-right and stay in sync, are hidden when paused or for a song without lyrics, and the Automation permission prompt appears on first run; verify by noting the results in the README's verification checklist
- [x] 6.3 Write `README.md` (requirements, build/run, permissions and resetting Automation, settings, LRCLIB attribution, limitations); verify that the documented commands run as written
