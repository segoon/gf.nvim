## MODIFIED Requirements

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
