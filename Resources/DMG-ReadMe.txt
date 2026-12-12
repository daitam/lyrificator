Lyrificator
===========

Shows synced lyrics for the song playing in the Spotify desktop app, in the
bottom-right corner of your screen. Needs macOS 14 or later.

INSTALL
1. Drag Lyrificator into the Applications folder.
2. Open it from Applications. A music-note icon appears in the menu bar
   (there is no Dock icon or window).

FIRST LAUNCH: "Apple could not verify..." / "cannot be opened"
This app is not notarized by Apple, so macOS blocks it the first time.
1. Click Done (or OK) in that dialog.
2. Open System Settings > Privacy & Security, scroll down, and click
   "Open Anyway" next to Lyrificator. Confirm with your password.
You only have to do this once.

(Terminal alternative: xattr -dr com.apple.quarantine /Applications/Lyrificator.app)

SPOTIFY PERMISSION
When asked to let "Lyrificator" control "Spotify", click OK.
If you clicked Don't Allow: System Settings > Privacy & Security > Automation >
Lyrificator > turn on Spotify.

USING IT
Click the menu-bar icon to show/hide lyrics, change text size, adjust timing
if lyrics run early or late, or quit. Lyrics come from lrclib.net.

MORE
Source, updates and issues: https://github.com/daitam/lyrificator
Lyrificator is not affiliated with or endorsed by Spotify.
