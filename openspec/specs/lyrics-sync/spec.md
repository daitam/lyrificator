# lyrics-sync Specification

## Purpose

Turns LRC-formatted synced lyrics into timed lines and picks the previous, current and next lines for any playback position.

## Requirements

### Requirement: LRC parsing
The system SHALL parse LRC text into timed lines sorted by time, accepting `[mm:ss]`, `[mm:ss.xx]` and `[mm:ss.xxx]` timestamps, including several timestamps on one line.

#### Scenario: Multiple timestamps
- **WHEN** a line reads `[00:10.00][00:50.00]Chorus`
- **THEN** two timed lines with the text "Chorus" are produced, at 10.0 seconds and 50.0 seconds

#### Scenario: Metadata and malformed lines
- **WHEN** the text contains tags such as `[ar:Artist]` or lines without a valid timestamp
- **THEN** those lines are ignored

### Requirement: Current line selection
The system SHALL choose as current the last line whose timestamp is at or before (playback position + user offset).

#### Scenario: Between two lines
- **WHEN** lines start at 10.0 seconds and 15.0 seconds and the effective position is 12.0 seconds
- **THEN** the line at 10.0 seconds is current

#### Scenario: Before first line
- **WHEN** the effective position is before the first line's timestamp
- **THEN** there is no current or previous line, and the first lyric line is shown as the next line

#### Scenario: Positive offset
- **WHEN** the user offset is +0.5 seconds, the position is 9.6 seconds and a line starts at 10.0 seconds
- **THEN** that line is current

### Requirement: Three-line window
The system SHALL provide the previous, current and next line texts, leaving a line empty when it doesn't exist, as at the start or end of the song.

#### Scenario: Last line
- **WHEN** the current line is the final lyric line
- **THEN** the next line is empty

### Requirement: Empty line placeholder
The system SHALL show lyric lines with empty text (instrumental breaks) as "♪".

#### Scenario: Instrumental gap
- **WHEN** the current timed line has empty text
- **THEN** the current line text is "♪"
