## MODIFIED Requirements

### Requirement: Reconcile mappings

Setup SHALL allow automatic activation for all filetypes by default or restrict it to the supplied filetypes. After each configuration change, buffer load or filetype change, affected loaded buffers SHALL reflect current eligibility. Ownership SHALL be reconciled independently for gf, <C-]> and gx. Automatic activation SHALL preserve existing local mappings. Explicit activation MAY displace them and SHALL restore them when explicit precedence ends if gf still owns the mapping.

#### Scenario: Local override

- **WHEN** a user replaces gf's buffer-local mapping and unrelated configuration is reconciled
- **THEN** the user's replacement remains installed.

#### Scenario: End of eligibility

- **WHEN** the last eligible provider disappears in a buffer where gf owns gf
- **THEN** gf releases its local mapping and the previous applicable mapping becomes available.

### Requirement: Dispatch deterministically

Dispatch SHALL try each provider once in order of explicit name, selected filetype, automatic filetype and wildcard. The first covering candidate selects the kind. Its key tries candidates of that kind in order. A destination or handled error ends dispatch. When the key is inapplicable or every resolver declines, dispatch SHALL delegate once to the previous applicable mapping or native behavior with the original count.

#### Scenario: Resolver context and decline

- **WHEN** a resolver receives the invoking bufnr, winid, count, one-based line and byte col, and line_content
- **THEN** returning an empty table declines and a path or URL destination ends dispatch.

#### Scenario: Lazy first keypress

- **WHEN** the user types 2gf as the first lazy.nvim loading trigger and all matchers decline
- **THEN** the same invocation runs native 2gf without requiring a second keypress.

#### Scenario: Read a multibyte line

- **WHEN** a provider runs with the cursor following multibyte characters
- **THEN** line_content contains the full source line without its newline and col identifies the cursor byte in Lua string coordinates.

#### Scenario: Key-triggered load for each kind

- **WHEN** a configured lazy.nvim trigger is the first press of gf, <C-]> or gx on its associated reference
- **THEN** that invocation loads the plugin and follows the reference, including with decorations disabled.

#### Scenario: Tag history

- **WHEN** a provider-owned tag jump succeeds and the user presses <C-t>
- **THEN** the invoking window returns to the original buffer and cursor position. A decline, failed jump or no movement adds no tag-stack entry.
