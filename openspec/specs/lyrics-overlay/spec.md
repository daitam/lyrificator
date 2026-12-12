# lyrics-overlay Specification

## Purpose

Shows the current lyric lines as unobtrusive, readable, always-on-top text in the bottom-right corner of the screen without getting in the way of other apps.

## Requirements

### Requirement: Three-line layout
The overlay SHALL show the previous, current and next lines right-aligned, with the current line larger and fully opaque, and the other two dimmed.

#### Scenario: Mid-song
- **WHEN** a song with synced lyrics is playing
- **THEN** three lines appear, with the middle one emphasized

### Requirement: Bottom-right placement
The overlay SHALL sit in the bottom-right corner of the main screen's visible area (excluding the Dock and menu bar), with a fixed margin, and SHALL move to stay there when the screen setup changes.

#### Scenario: Display change
- **WHEN** the screen resolution or display arrangement changes
- **THEN** the overlay moves back to the bottom-right corner of the main screen

### Requirement: Transparent and click-through
The overlay SHALL have no background, border or title bar, SHALL never take keyboard focus, and SHALL let all mouse events pass through to the windows below.

#### Scenario: Clicking under the overlay
- **WHEN** the user clicks where the overlay text is
- **THEN** the click goes to the window underneath, and the frontmost app doesn't change

### Requirement: Always on top across spaces
The overlay SHALL stay above normal app windows on every Space, including over full-screen apps.

#### Scenario: Switching Spaces
- **WHEN** the user switches to another Space or a full-screen app
- **THEN** the overlay is still visible

### Requirement: Legibility
Overlay text SHALL be white with a dark shadow so it stays readable on both light and dark backgrounds.

#### Scenario: Light background
- **WHEN** the overlay is over a white window
- **THEN** the text is still readable thanks to its shadow

### Requirement: Visibility rules
The overlay SHALL be shown only when the user has it enabled, Spotify is playing, and synced lyrics are available for the current track. Otherwise it SHALL be hidden.

#### Scenario: Playback paused
- **WHEN** Spotify is paused
- **THEN** the overlay is hidden, and it reappears when playback resumes

#### Scenario: No synced lyrics
- **WHEN** the current track's outcome is not found, plain lyrics only, or instrumental
- **THEN** the overlay is hidden

### Requirement: Line transitions
The overlay SHALL animate line changes with a short crossfade of no more than 0.3 seconds.

#### Scenario: Line advances
- **WHEN** the current line changes
- **THEN** the new lines fade in over no more than 0.3 seconds
