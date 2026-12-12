# Lyrificator

A small macOS menu-bar app that shows time-synced lyrics for the song playing in the
Spotify desktop app. The lyrics appear as transparent, click-through, always-on-top text in
the bottom-right corner of the screen: previous line, **current line** (outlined for legibility),
next line. Lines scroll up smoothly as the song progresses.

Lyrics come from [LRCLIB](https://lrclib.net), a free, open lyrics database.

> Lyrificator is an independent project. It is not affiliated with, endorsed by or sponsored by
> Spotify. "Spotify" is a trademark of Spotify AB, used here only to say which app this works with.

## Download

Get the latest `Lyrificator-<version>.dmg` from
[Releases](https://github.com/daitam/lyrificator/releases), open it and drag **Lyrificator** into
**Applications**.

**The app is not notarized by Apple**, so macOS blocks the first launch ("Apple could not verify…").
Install it only if you accept that. To open it the first time:

1. Click **Done** in the dialog.
2. Open **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to
   Lyrificator.

You can check the download against the `.sha256` file published with each release:

```sh
shasum -a 256 -c Lyrificator-<version>.dmg.sha256
```

Prefer not to run an unverified binary? Build it yourself from source (below).

## Privacy

Lyrificator reads the current track, the playback position and the play/pause state from the Spotify
app on your Mac. To find lyrics it sends the **song title, artist, album and duration** to
`lrclib.net`. Nothing else leaves your Mac: no accounts, no analytics, no tracking.

## Requirements

- macOS 14 or later
- Xcode (or the Swift 6 toolchain) to build
- The Spotify desktop app

## Build and run

```sh
./scripts/build-app.sh          # builds build/Lyrificator.app (universal: Apple Silicon + Intel)
open build/Lyrificator.app
```

Optionally copy `build/Lyrificator.app` to `/Applications`.

For local builds the app is signed with the first **Apple Development** certificate in your
keychain, so macOS remembers the Spotify permission across rebuilds. Without one it falls back to ad-hoc signing.
Override with `SIGN_IDENTITY="<name or SHA-1>"` or `SIGN_IDENTITY=-` (ad-hoc).

The app icon is generated at build time from `Resources/AppIcon.png` (1024×1024, transparent
background).

## Releasing a DMG

```sh
./scripts/build-dmg.sh          # build/Lyrificator-<version>.dmg + .dmg.sha256
```

The DMG holds the app, an Applications shortcut (drag to install) and *Read Me First.txt* with
the first-launch steps. Release builds are **ad-hoc signed**. Bump `CFBundleShortVersionString`
in `Resources/Info.plist` for each release, then upload the `.dmg` and the `.dmg.sha256` to a
GitHub release.

Run the unit tests with:

```sh
swift test
```

## Permissions

On first use macOS asks to let **Lyrificator** control **Spotify**. Click **OK**.
The app only reads the current track, the playback position and the play/pause state.

If you denied it, or the menu says *Permission needed*, enable it in
**System Settings → Privacy & Security → Automation → Lyrificator → Spotify**.

If the app is ad-hoc signed, macOS may forget the permission after a rebuild. To reset it and
get the prompt again:

```sh
tccutil reset AppleEvents io.github.daitam.lyrificator
```

## Using it

Click the ♪ icon in the menu bar:

| Item | What it does |
| --- | --- |
| Track / status | Current song and lyrics status (synced, no lyrics found, instrumental, …) |
| Show Lyrics | Turn the overlay on or off |
| Larger / Smaller Text | Font size in 2 pt steps (12–36 pt) |
| Lyrics Earlier / Later | Timing offset in 0.25 s steps (±5 s), for lyrics that run late or early |
| Reset Offset | Set the offset back to 0 |
| Quit | Exit the app |

Settings are saved between launches. The overlay is hidden when Spotify is paused or not
running, or when the song has no synced lyrics.

## How it works

- **Spotify**: polled every 0.5 s through AppleScript (every 2 s when Spotify isn't running), plus Spotify's
  `PlaybackStateChanged` notification for instant track changes. The position is
  interpolated between polls. The app never launches Spotify itself.
- **Lyrics**: `GET https://lrclib.net/api/get` (title, artist, album, duration), falling back to
  `/api/search` for a result within ±3 s of the track length. Results are cached per track for
  the session. Only track metadata is sent.
- **Code layout**: `Sources/LyricsCore` (testable logic: LRC parsing, timeline, LRCLIB client,
  clock, rules) and `Sources/Lyrificator` (AppKit/SwiftUI app). Specs live in `openspec/`.

## Limitations

- Lyrics availability and timing depend on LRCLIB. Use the offset to fix small timing errors.
- The overlay sits on the screen that currently has keyboard focus (`NSScreen.main`).
- Only the Spotify desktop app is supported (not the web player).

## Verification checklist

Checked on macOS 27 with Spotify desktop (2026-12-12):

- [x] Automation prompt appears on first run, and snapshots flow after allowing it
- [x] Track changes picked up in under 1 s; synced lyrics found via LRCLIB
- [x] Overlay hidden while paused, shown again on play
- [x] Overlay at bottom-right of the visible frame (24 pt margin), status-bar level, doesn't steal focus
- [x] Font size setting persisted across launches
- [x] Lyrics stay in sync with the current line emphasized, and stay readable on light and dark backgrounds
- [x] Clicks pass through the overlay to the window underneath
- [x] Visible over full-screen apps and on every Space
- [x] Menu controls (show/hide, text size, timing offset) apply right away; no Dock icon
- [x] Quitting Spotify hides the lyrics; Spotify is never relaunched by the app
- [x] Current line has a 1 pt black outline and stays readable over white windows; dimmed lines have no outline
- [x] Single-line advances scroll up smoothly with the emphasis animating; seeks and track changes crossfade
- [x] Text-size changes still resize the overlay correctly

## License

[MIT](LICENSE)
