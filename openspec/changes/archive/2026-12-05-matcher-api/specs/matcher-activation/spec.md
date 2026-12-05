## MODIFIED Requirements

### Requirement: Dispatch deterministically

Dispatch SHALL try explicit names, explicitly selected filetypes, the eligible automatic filetype, then applicable wildcard providers. Each name runs at most once. Providers receive bufnr, winid, count, line, col and line_content for the invoking cursor. Line and byte column are one-based integers. An empty table declines. A path or URL destination ends dispatch. When all decline, native gf receives the original count.

#### Scenario: Lazy first keypress

- **WHEN** the user types 2gf as the first lazy.nvim loading trigger and all matchers decline
- **THEN** the same invocation runs native 2gf without requiring a second keypress.

#### Scenario: Read a multibyte line

- **WHEN** a provider runs with the cursor following multibyte characters
- **THEN** line_content contains the full source line without its newline and col identifies the cursor byte in Lua string coordinates.

## ADDED Requirements

### Requirement: Open matcher destinations

The dispatcher SHALL accept {path = path} with optional destination coordinates, {url = url}, or {}. It SHALL open a file by its literal path, apply supplied one-based line and byte column, and pass URLs to Neovim's URL opener. A missing resolved file SHALL report E447 and preserve the original buffer and cursor. Invalid results SHALL identify the offending matcher.

#### Scenario: Positioned destination

- **WHEN** a matcher returns a path, line and col identifying a value in the current or another document
- **THEN** gf opens that file and lands at the supplied position.

#### Scenario: URL result

- **WHEN** a matcher returns a URL containing a query and fragment
- **THEN** gf passes the complete URL to the opener once and ends dispatch.

### Requirement: Offer optional text helpers

The gf.matcher module SHALL offer capture_at(line_content, col, pattern) to select a string capture from the cursor-selected match and expand(text, pattern, lookup) to substitute captured names in one pass. Each helper SHALL be independently usable. Matchers choose their grammar and lookup source and may parse inputs directly.

#### Scenario: Two quoted references

- **WHEN** the caller supplies a quoted-token pattern and the cursor is inside the second of two matches
- **THEN** capture_at returns the second capture. A cursor between matches yields nil.

#### Scenario: Multiple variables

- **WHEN** a captured path contains two placeholders recognized by the supplied pattern
- **THEN** expand uses the callback for each name and returns the fully substituted string. An unknown name or zero matches yields nil.

### Requirement: Inspect cursor syntax on demand

The context SHALL expose ctx:parse_treesitter(). Its first call per dispatch SHALL return a table with the smallest named native node covering the invoking cursor byte, its exact source text and its grammar name in fields node, text and lang, or nil when a parser or node is unavailable. The adapter SHALL do no Tree-sitter work before that call and SHALL reuse its result for subsequent calls within that dispatch.

#### Scenario: Cursor inside an injected language

- **WHEN** a matcher requests syntax at a cursor byte covered by an injected language tree
- **THEN** the node and grammar come from the innermost applicable tree and text contains the source bytes covered by the node.

#### Scenario: No parser available

- **WHEN** two matchers in one dispatch request syntax for a buffer with no available parser
- **THEN** both receive nil silently after a single lookup, and a later dispatch can retry.

#### Scenario: Text-only matcher

- **WHEN** setup, registry inspection, health reporting and a text-only dispatch run without calling the method
- **THEN** gf.nvim performs no Tree-sitter module loading, parser lookup or parsing for those operations.
