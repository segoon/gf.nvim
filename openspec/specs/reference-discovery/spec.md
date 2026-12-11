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

Setup SHALL accept decorations only under `style`, with shared defaults in `all` and overrides in `file`, `tag` and `link`. Span highlight, suffix text and suffix highlight SHALL inherit independently. Each explicit native highlight definition SHALL replace the inherited definition in full. Decorations SHALL be opt-in. Invalid setup SHALL preserve the previous active configuration and decorations.

#### Scenario: Two candidates on a line

- **WHEN** a file and tag share a line with shared suffixes enabled, and the tag overrides its span highlight
- **THEN** each uses its effective highlight and its own inline suffix after its exact span, without a gutter sign.

#### Scenario: Disabled decorations

- **WHEN** setup omits style or disables every effective decoration
- **THEN** previous plugin marks clear, opening and scrolling perform no background discovery, and typed navigation still works.

#### Scenario: Native highlight attributes

- **WHEN** style.all.highlight specifies a dotted underline and special color
- **THEN** each span uses that native definition and suffixes appear only if enabled.

#### Scenario: Suffixes alone

- **WHEN** only style.link.virtual_text is true
- **THEN** links receive the default link suffix and all spans retain their normal highlighting.

#### Scenario: Reconfigure the style

- **WHEN** a link overrides a shared dotted underline with a highlight definition linking to Underlined
- **THEN** visible links use the linked group and other kinds retain the shared underline.

#### Scenario: Invalid configuration

- **WHEN** setup receives an unknown key, invalid native highlight or multiline suffix
- **THEN** it reports the invalid option and preserves the previous visible hints.

#### Scenario: Built-in symbols

- **WHEN** style.all.virtual_text is true
- **THEN** file, tag and link suffixes are respectively `" 🗎"`, `" ⌖"` and `" ↗"`, each beginning with one space.

#### Scenario: Override suffix text independently

- **WHEN** all.virtual_text sets a suffix highlight and file.virtual_text sets only text
- **THEN** files display the supplied text verbatim using the shared suffix highlight, and other kinds display their built-in symbols with that highlight.

#### Scenario: Disable individual effects

- **WHEN** shared spans and suffixes are enabled, file.highlight is false, tag.virtual_text is false, and link.virtual_text.highlight is false
- **THEN** files show only their suffix, tags show only their span highlight, and links keep both hints with no custom suffix highlight.
