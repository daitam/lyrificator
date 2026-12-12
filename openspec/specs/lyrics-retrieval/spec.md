# lyrics-retrieval Specification

## Purpose

Gets time-synced lyrics for the current track from the public LRCLIB service, falling back gracefully when none are found or the service is unavailable.

## Requirements

### Requirement: Exact lyrics lookup
The system SHALL request lyrics from LRCLIB's exact-match endpoint using the track title, artist, album and duration, sending no other user data.

#### Scenario: Exact match with synced lyrics
- **WHEN** LRCLIB returns a record with synced lyrics for the track
- **THEN** the system uses those synced lyrics

### Requirement: Search fallback
When the exact lookup finds no synced lyrics, the system SHALL search LRCLIB by title and artist and SHALL pick a result with synced lyrics whose duration is within 3 seconds of the track's.

#### Scenario: Exact lookup misses
- **WHEN** the exact lookup returns not found and a search result with synced lyrics has a duration within 3 seconds
- **THEN** the system uses that search result's synced lyrics

#### Scenario: Search results do not match duration
- **WHEN** no search result with synced lyrics is within 3 seconds of the track's duration
- **THEN** the system treats the track as having no synced lyrics

### Requirement: Unsynced and instrumental outcomes
The system SHALL tell apart these outcomes: synced lyrics available, only plain (unsynced) lyrics available, instrumental, and not found.

#### Scenario: Instrumental track
- **WHEN** LRCLIB marks the track as instrumental
- **THEN** the system reports the "instrumental" outcome

#### Scenario: Only plain lyrics
- **WHEN** the only lyrics found have no timestamps
- **THEN** the system reports the "plain lyrics only" outcome

### Requirement: Per-track caching
The system SHALL cache each track's lookup result, including "not found", for the rest of the app session, and SHALL NOT ask LRCLIB again for a cached track.

#### Scenario: Replaying a track
- **WHEN** a track whose lyrics were already looked up plays again in the same session
- **THEN** no network request is made

### Requirement: Network failure tolerance
The system SHALL give up on a request after 10 seconds, SHALL NOT cache network failures, and SHALL try again the next time the track starts.

#### Scenario: Service unreachable
- **WHEN** the request to LRCLIB fails or times out
- **THEN** the system reports "not found" for now and does not cache the failure

### Requirement: Stale result discard
The system SHALL ignore a lyrics result that arrives after the current track has changed.

#### Scenario: Quick skip
- **WHEN** the user skips to track B before track A's lyrics arrive
- **THEN** track A's lyrics are never shown while track B plays
