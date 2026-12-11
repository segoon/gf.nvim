## MODIFIED Requirements

### Requirement: Configure visual hints

Setup SHALL accept independent top-level options for exact-span `highlight` using `vim.api.keyset.highlight` and inline `virtual_text` using per-kind UTF-8 suffixes. Both SHALL be opt-in. The plugin SHALL remove gutter sign rendering and reject the retired `references` and `sign` options. Invalid setup SHALL preserve the previous active configuration and its decorations.

#### Scenario: Native highlight attributes

- **WHEN** setup specifies `highlight = { underdotted = true, sp = "#7aa2f7" }`
- **THEN** each reference span uses that highlight definition, with no suffix unless configured.

#### Scenario: Two candidates on a line

- **WHEN** a file and a tag share a line and both highlight and per-kind suffixes are configured
- **THEN** both spans use the chosen style, each suffix follows its own span, and the plugin adds no gutter sign.

#### Scenario: Suffixes alone

- **WHEN** only `virtual_text = { link = "↗" }` is supplied
- **THEN** link candidates get an inline suffix and no span gets a plugin highlight.

#### Scenario: Reconfigure the style

- **WHEN** setup changes an explicit dotted underline to `{ link = "Underlined" }`
- **THEN** visible reference spans use the linked group according to Neovim highlight semantics.

#### Scenario: Invalid configuration

- **WHEN** the user supplies a retired option, an invalid highlight field, or an invalid suffix
- **THEN** setup reports the configuration error and previously configured hints remain effective.

#### Scenario: Disabled decorations

- **WHEN** both options are omitted
- **THEN** previous plugin marks are cleared, opening and scrolling perform no background discovery, and typed navigation still works.
