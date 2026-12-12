# Spec Delta

## MODIFIED Requirements

### Requirement: Legibility
Overlay text SHALL be white with a dark shadow so it stays readable on both light and dark backgrounds. The current (emphasized) line SHALL also have a 1pt black outline around every glyph, so it stays readable over pure white windows. The dimmed previous and next lines SHALL have no outline.

#### Scenario: Light background
- **WHEN** the overlay is over a white window
- **THEN** the current line's glyphs have a visible 1pt black outline, and the current line is readable

#### Scenario: Dark background
- **WHEN** the overlay is over a black window
- **THEN** the text is readable, and the outline doesn't make the letters look bloated

#### Scenario: Emphasized current line
- **WHEN** the current line is shown larger than the other lines
- **THEN** its outline is still about 1pt thick on screen

#### Scenario: Dimmed lines
- **WHEN** the previous and next lines are shown dimmed
- **THEN** they have no black outline, only the soft shadow

#### Scenario: Line changes role
- **WHEN** a line scrolls into or out of the current position
- **THEN** its outline fades in or out together with the scroll animation

### Requirement: Line transitions
When the current line advances by exactly one line, the overlay SHALL scroll its lines upward in one smooth animation of no more than 0.4 seconds. Any other change of the current line SHALL instead use a crossfade of no more than 0.3 seconds.

#### Scenario: Line advances
- **WHEN** the current line changes from line N to line N+1
- **THEN** the lines slide up together: the old previous line leaves at the top, line N+1 moves into the middle and grows into emphasis, line N shrinks and dims into the previous position, and line N+2 enters from the bottom, all within 0.4 seconds

#### Scenario: First line appears
- **WHEN** playback reaches the first lyric line (which was shown as the next line)
- **THEN** it scrolls up into the current position, the same way as any single-line advance

#### Scenario: Seek or multi-line jump
- **WHEN** the current line changes by more than one line or moves backwards, for example after a seek
- **THEN** the lines crossfade to the new set within 0.3 seconds, with no scrolling

#### Scenario: New track
- **WHEN** the lyrics for a new track are first shown
- **THEN** they appear with a crossfade, with no scrolling
