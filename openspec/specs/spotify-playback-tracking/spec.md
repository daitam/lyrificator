# spotify-playback-tracking Specification

## Purpose

Reports what the Spotify desktop app is playing (track identity, playback position and player state) so lyrics can be fetched and kept in sync.

## Requirements

### Requirement: Detect current track
The system SHALL identify the track currently loaded in the Spotify desktop app by its Spotify track ID, title, artist, album and duration.

#### Scenario: Track is playing
- **WHEN** Spotify is running and playing a track
- **THEN** the system reports that track's ID, title, artist, album and duration in seconds

#### Scenario: Track changes
- **WHEN** Spotify moves to a different track
- **THEN** the system reports the new track within 1 second

### Requirement: Report player state
The system SHALL report one of these player states: playing, paused, stopped or not running.

#### Scenario: Spotify not running
- **WHEN** the Spotify app is not running
- **THEN** the system reports "not running" and does not launch Spotify

#### Scenario: Playback paused
- **WHEN** the user pauses Spotify
- **THEN** the system reports "paused" within 1 second

### Requirement: Smooth playback position
The system SHALL report the playback position in seconds with at least 0.1-second resolution, advancing it continuously between samples from Spotify while playing.

#### Scenario: Position between samples
- **WHEN** Spotify is playing and 0.3 seconds have passed since the last sample
- **THEN** the reported position is the last sampled position plus about 0.3 seconds

#### Scenario: User seeks
- **WHEN** the user seeks to a new position in Spotify
- **THEN** the reported position matches the new position within 1 second

### Requirement: Automation permission handling
The system SHALL ask macOS for permission to control Spotify only when it first needs it, and SHALL keep working without crashing if the user denies it.

#### Scenario: Permission denied
- **WHEN** the user has denied Automation permission for Spotify
- **THEN** the system reports "not running", and the menu-bar menu shows a note that permission is needed
