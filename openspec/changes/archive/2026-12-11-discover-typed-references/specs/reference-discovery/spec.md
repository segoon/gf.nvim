## Purpose

Expose project-specific references under the cursor and in visible text through one range-based recognition contract.

## ADDED Requirements

### Requirement: Discover exact typed source spans

Bundled providers SHALL expose discover(range) returning candidates with kind (file, tag or link) and range. Both ranges SHALL use plain tables with buf, start_row, start_col, end_row and end_col, zero-based rows and byte columns, and exclusive ends. Every supported reference intersecting the request SHALL yield its complete nonempty source span. Discovery MAY return false positives using provider-specific heuristics.

#### Scenario: Multiline intersection

- **WHEN** only the end of a supported multiline reference intersects the request
- **THEN** discovery returns its full source span in the requested buffer.

#### Scenario: Exact token

- **WHEN** a quoted reviewer name follows multibyte text
- **THEN** the tag spans the name's source bytes, excluding surrounding quotes, and the closing quote is outside its hit area.

#### Scenario: Empty schema reference

- **WHEN** a JSON or YAML schema reference has an empty quoted value
- **THEN** discovery returns no candidate, neither quote receives a decoration, and pressing gf on either quote uses ordinary fallback.

#### Scenario: Owned references

- **WHEN** an ordinary identifier happens to have a tags-file entry and no bundled provider recognizes its context
- **THEN** discovery returns no candidate for it.

### Requirement: Discover lazily

With decoration enabled the plugin SHALL discover visible ranges plus a small margin on opening, scrolling and navigation, reuse valid discoveries across windows, and refresh visible ranges after edits. Discovery MAY inspect source-document context and SHALL defer target lookup, external commands and loading destination buffers until activation. Idle time SHALL NOT expand coverage.

#### Scenario: Distant jump and second window

- **WHEN** two windows display distant ranges of one buffer and the editor becomes idle
- **THEN** discovery covers the requested ranges and margins and skips the intervening text.

#### Scenario: Edit outside a viewport

- **WHEN** an edit changes document context used by a visible candidate in another window
- **THEN** visible decorations refresh using current content and offscreen ranges may wait until revisited.

### Requirement: Configure visual hints

Decoration SHALL be opt-in with underline as the enabled default. Users SHALL be able to combine or substitute exact-span underlines, inline UTF-8 suffixes configurable per kind, and a gutter sign once per marked line.

#### Scenario: Two candidates on a line

- **WHEN** the user enables suffixes and signs for a line with a file and a tag
- **THEN** each suffix appears immediately after its own span and one sign marks the line.

#### Scenario: Disabled decorations

- **WHEN** the user leaves decorations disabled
- **THEN** opening, scrolling and idling perform no background reference discovery and typed keypresses still discover references on demand.
