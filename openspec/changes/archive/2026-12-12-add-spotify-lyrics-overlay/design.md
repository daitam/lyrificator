# Design

## Context

This is a new, empty repository. The target is macOS 14+ on Apple Silicon, built with the Swift 6 toolchain (Xcode installed). Motivation is in proposal.md, and the required behavior is in `specs/*/spec.md`. Constraints: no third-party dependencies, buildable from the command line without an Xcode project, and usable as a personal tool (no App Store distribution).

## Goals / Non-Goals

**Goals:**
- Keep the logic that can be tested (LRC parsing, line selection, LRCLIB response handling, position interpolation) in a library target with no UI, covered by `swift test`.
- Keep the AppKit/SwiftUI/AppleScript code in the executable target as thin as possible.
- Produce a double-clickable `.app` with one script.

**Non-Goals:**
- Code signing beyond ad-hoc signing, notarization, sandboxing, or auto-update.
- Spotify Web API / OAuth, Spotify's private lyrics endpoint, and other lyrics providers.
- Dragging or repositioning the overlay, multi-monitor selection, karaoke word-level highlighting.
- Supporting other players (Apple Music, browsers).

## Decisions

### Package layout
```
Package.swift                 // swift-tools-version 6.0, platforms: .macOS(.v14)
Sources/LyricsCore/           // library: no AppKit
  LRCParser.swift             // String -> [LyricLine]
  LyricsTimeline.swift        // lines + position + offset -> LyricWindow(prev,current,next)
  LRCLibClient.swift          // URLSession-based; HTTP abstracted behind a protocol for tests
  LyricsResult.swift          // enum: synced([LyricLine]) / plain / instrumental / notFound
  PlaybackClock.swift         // sample + monotonic time -> interpolated position
  Track.swift, PlayerState.swift
Sources/SpotifyLyrics/        // executable: AppKit/SwiftUI
  App.swift                   // @main, MenuBarExtra, AppDelegate for the panel
  SpotifyMonitor.swift        // NSAppleScript poll + DistributedNotificationCenter
  LyricsController.swift      // @MainActor ObservableObject tying everything together
  OverlayPanel.swift, LyricsOverlayView.swift, MenuContent.swift
  Settings.swift              // @AppStorage-backed keys
Tests/LyricsCoreTests/        // Swift Testing (@Test)
Resources/Info.plist          // LSUIElement, NSAppleEventsUsageDescription, bundle id
scripts/build-app.sh          // swift build -c release → assemble .app → codesign -s -
```
**Why:** splitting into a library and an executable is the standard way to make SwiftPM code testable without an app host. *Alternative:* an Xcode project, which was rejected because it isn't reproducible from the CLI and produces noisy diffs.

### Spotify access: AppleScript poll + distributed notification
- Use `NSRunningApplication.runningApplications(withBundleIdentifier: "com.spotify.client")` to decide "not running" **before** any AppleScript, because `tell application "Spotify"` would launch it.
- A single AppleScript returns `id, name, artist, album, duration (ms), player position (s), player state` as a list. It's compiled once and run every 0.5s on a background serial queue (`NSAppleScript` isn't thread-safe, so all calls go through one queue).
- `com.spotify.client.PlaybackStateChanged` triggers an immediate re-poll, which handles fast track changes.
- Error `-1743` (errAEEventNotPermitted) is mapped to a `permissionDenied` state.

*Alternative:* ScriptingBridge, which was rejected because it needs generated headers and adds Obj-C glue for no real gain.

### Position interpolation (`PlaybackClock`)
Each sample stores `(position, monotonicTimestamp, isPlaying)`. The current position is `position + (now - timestamp)` while playing, and the sampled position when paused. The UI asks for it on a 10 Hz timer. If a sample differs from the predicted position by more than 1.5s, it counts as a seek and the clock simply resets to that sample. It always resets on every sample, so drift can't build up.

### Lyrics retrieval
- `GET /api/get?track_name&artist_name&album_name&duration` (duration rounded to whole seconds). If that returns 404 or has no `syncedLyrics`, call `GET /api/search?track_name&artist_name` and pick the first result that has `syncedLyrics` and `|duration - d| <= 3`.
- Result mapping: `instrumental == true` → `.instrumental`; `syncedLyrics` → `.synced`; only `plainLyrics` → `.plain`; otherwise `.notFound`.
- Send a `User-Agent: SpotifyLyricsOverlay/0.1` header, as LRCLIB asks, with no personal data. Use a 10s request timeout.
- Cache: an in-memory `[trackID: LyricsResult]` dictionary in an actor. Transport errors aren't cached.
- Stale results: the controller remembers the track ID it asked for and drops a result if the current track ID no longer matches.

### Sync
`LyricsTimeline` stores lines sorted by time and uses binary search for the last index with `time <= position + offset`. Empty text is mapped to "♪" when building the window, not during parsing.

### Overlay window
An `NSPanel` with `[.borderless, .nonactivatingPanel]`, `isOpaque=false`, `backgroundColor=.clear`, `hasShadow=false`, `level=.statusBar`, `ignoresMouseEvents=true`, `canBecomeKey/Main=false`, and `collectionBehavior=[.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]`. The content is an `NSHostingView` holding `LyricsOverlayView`. It's placed in `NSScreen.main.visibleFrame` with a 24pt margin and re-placed when `NSApplication.didChangeScreenParametersNotification` fires. Visibility uses `orderFrontRegardless()` / `orderOut(nil)`, driven by the controller's computed `shouldShowOverlay`. Line changes animate with `.transition(.opacity)` and `.animation(.easeInOut(duration: 0.25))`, keyed by line index.

*Alternative:* a SwiftUI `Window` scene, which was rejected because SwiftUI can't set click-through, non-activating behavior or the window level reliably.

### Menu bar
A `MenuBarExtra("Lyrics", systemImage: "music.note")` in `.menu` style with: a now-playing label, a status label, "Show Lyrics" (Toggle), "Larger Text" / "Smaller Text", "Lyrics Earlier (+0.25s)" / "Lyrics Later (−0.25s)" / "Reset Offset (current: X s)", and "Quit". Settings are `@AppStorage` keys `overlayEnabled` (default true), `fontSize` (default 18, clamped to 12…36), and `timingOffset` (default 0, clamped to −5…+5). The current line's font is `fontSize + 4`, and the dimmed lines are at 0.45 opacity.

### Concurrency
Swift 6 strict concurrency. The UI state lives in a `@MainActor` controller. `SpotifyMonitor` does AppleScript on its own queue and sends `PlayerSnapshot` values (Sendable) back to the main actor. The LRCLIB client and cache are `actor`s or `Sendable` structs.

## Risks / Trade-offs

- [Spotify drops or changes its AppleScript dictionary] → All of it lives in one script inside `SpotifyMonitor`, and failures show up as "not running" instead of crashing.
- [LRCLIB is missing a track, or its timing is off] → The search fallback, the user timing offset, and a clear "No lyrics found" status in the menu.
- [Ad-hoc signed app means the Automation permission resets whenever the binary signature changes] → Documented in the README (re-allow in System Settings → Privacy & Security → Automation). A stable bundle ID reduces the problem.
- [A 0.5s AppleScript poll uses CPU] → It's cheap (a few ms), it only polls while Spotify is running (otherwise every 2s), and there's a single compiled script.
- [`NSScreen.main` is the screen with keyboard focus, not always the built-in display] → Accepted for v1. Picking a display is a non-goal.

## Migration Plan

Not applicable (new app). Rollback means deleting the `.app`.
