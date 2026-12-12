# Proposal

## Why

The Spotify desktop app shows lyrics only inside its own window, so you can't follow along while working in other apps or watching full-screen content. A small, unobtrusive overlay that always shows the current lyric lines in a corner of the screen fixes this without changing how the user works.

## What Changes

- New macOS menu-bar app (no Dock icon), built from a Swift Package with a script that produces a runnable `.app` bundle.
- Detects the track currently playing in the Spotify desktop app, along with its playback position and play/pause state.
- Fetches time-synced lyrics for that track from the public LRCLIB service and caches them for the session.
- Shows three lyric lines (previous, current, next) as transparent, click-through, always-on-top text in the bottom-right corner of the screen, with the current line highlighted and kept in sync with playback.
- Menu-bar controls: show/hide the overlay, adjust font size, adjust a lyric timing offset, and quit. Settings persist across launches.

## Capabilities

### New Capabilities
- `spotify-playback-tracking`: detecting the Spotify desktop app's current track, playback position and play/pause/stopped state.
- `lyrics-retrieval`: finding time-synced lyrics for a track from LRCLIB, including fallbacks, caching and the "no lyrics" outcome.
- `lyrics-sync`: deciding which lyric line is current for a given playback position (including the user offset), plus the surrounding lines to show.
- `lyrics-overlay`: the on-screen transparent, click-through, always-on-top three-line lyric display, and when it is visible.
- `menu-bar-controls`: the menu-bar menu for user settings (visibility, font size, timing offset, quit) and how they persist.

### Modified Capabilities
<!-- None: this is a new project with no existing specs. -->

## Impact

- New code: Swift Package (`Package.swift`, `Sources/`, `Tests/`), build script `scripts/build-app.sh`, app `Info.plist`, README.
- External service: HTTPS calls to `https://lrclib.net/api` (no API key). Only track metadata (title, artist, album, duration) is sent.
- macOS permissions: Automation (Apple Events) permission to control Spotify, which macOS asks for on first use. The app is not sandboxed.
- No third-party dependencies. Requires macOS 14+ and the Spotify desktop app.
