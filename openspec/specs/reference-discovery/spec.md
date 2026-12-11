# reference-discovery Specification

## Purpose

Expose project-specific references under the cursor and in visible text through one range-based recognition contract.

## Requirements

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

Setup SHALL accept independent top-level options for exact-span `highlight` using `vim.api.keyset.highlight` and inline `virtual_text` using per-kind UTF-8 suffixes. Both SHALL be opt-in. The plugin SHALL remove gutter sign rendering and reject the retired `references` and `sign` options. Invalid setup SHALL preserve the previous active configuration and its decorations.

#### Scenario: Two candidates on a line

- **WHEN** a file and a tag share a line and both highlight and per-kind suffixes are configured
- **THEN** both spans use the chosen style, each suffix follows its own span, and the plugin adds no gutter sign.

#### Scenario: Disabled decorations

- **WHEN** both options are omitted
- **THEN** previous plugin marks are cleared, opening and scrolling perform no background discovery, and typed navigation still works.

#### Scenario: Native highlight attributes

- **WHEN** setup specifies `highlight = { underdotted = true, sp = "#7aa2f7" }`
- **THEN** each reference span uses that highlight definition, with no suffix unless configured.

#### Scenario: Suffixes alone

- **WHEN** only `virtual_text = { link = "↗" }` is supplied
- **THEN** link candidates get an inline suffix and no span gets a plugin highlight.

#### Scenario: Reconfigure the style

- **WHEN** setup changes an explicit dotted underline to `{ link = "Underlined" }`
- **THEN** visible reference spans use the linked group according to Neovim highlight semantics.

#### Scenario: Invalid configuration

- **WHEN** the user supplies a retired option, an invalid highlight field, or an invalid suffix
- **THEN** setup reports the configuration error and previously configured hints remain effective.
