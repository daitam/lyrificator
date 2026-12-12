# menu-bar-controls Specification

## Purpose

Gives the user a menu-bar menu for controlling the overlay and its settings, since the app has no Dock icon or main window.

## Requirements

### Requirement: Menu-bar presence
The app SHALL run as a menu-bar app with a status item and SHALL NOT show a Dock icon or main window.

#### Scenario: Launch
- **WHEN** the app launches
- **THEN** a menu-bar icon appears and no Dock icon appears

### Requirement: Now-playing status
The menu SHALL show the current track's title and artist plus the lyrics status: synced, plain only, instrumental, not found, loading, Spotify not running, or permission needed.

#### Scenario: Lyrics not found
- **WHEN** the current track has no lyrics on LRCLIB
- **THEN** the menu shows the track and "No lyrics found"

### Requirement: Show/hide toggle
The menu SHALL include a toggle that enables or disables the overlay.

#### Scenario: Hide overlay
- **WHEN** the user turns the overlay off
- **THEN** the overlay is hidden even while synced lyrics are playing

### Requirement: Font size control
The menu SHALL let the user adjust the base font size in steps of 2 points, between 12 and 36 points.

#### Scenario: Increase font size
- **WHEN** the user picks "Larger text" at 18 points
- **THEN** the overlay text becomes 20 points right away

### Requirement: Timing offset control
The menu SHALL let the user change the lyric timing offset in steps of 0.25 seconds, between -5 and +5 seconds, reset it to 0, and see the current value.

#### Scenario: Lyrics lag behind
- **WHEN** the user moves the offset earlier by one step, starting at 0
- **THEN** the offset becomes +0.25 seconds and lines switch 0.25 seconds sooner

### Requirement: Settings persistence
The system SHALL save the overlay toggle, font size and timing offset, and SHALL restore them on the next launch.

#### Scenario: Relaunch
- **WHEN** the user sets the font size to 24 and relaunches the app
- **THEN** the font size is 24

### Requirement: Quit
The menu SHALL include a Quit item that ends the app.

#### Scenario: Quit
- **WHEN** the user picks Quit
- **THEN** the app exits and the overlay disappears
