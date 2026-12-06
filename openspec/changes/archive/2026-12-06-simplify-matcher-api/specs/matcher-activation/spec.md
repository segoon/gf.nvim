# Matcher context

## MODIFIED Requirements

### Requirement: Inspect cursor syntax on demand

The context SHALL expose `ctx:parse_treesitter({ lang = ... })`. It SHALL select the innermost covering tree whose grammar matches the supplied name or any name in the list. A hit SHALL contain the smallest named node covering the invoking cursor byte in that tree, its exact source text and grammar name in fields `node`, `text` and `lang`. With no matching tree or node the method SHALL silently return nil.

#### Scenario: Cursor inside an injected language

- **WHEN** a shell grammar is injected into a Make recipe at the cursor
- **THEN** requesting `"make"` returns the Make node, and requesting both grammars in either order returns the shell node.

#### Scenario: Required language selector

- **WHEN** a caller omits options or supplies a lang value other than a nonblank grammar name or a nonempty dense list of such names
- **THEN** the call raises an argument error identifying lang.

#### Scenario: No parser available

- **WHEN** two matchers in one dispatch request syntax for a buffer with no available parser
- **THEN** both receive nil silently after a single lookup, and a later dispatch can retry.

#### Scenario: Unexpected syntax lookup failure

- **WHEN** a parser is available and node selection raises an error
- **THEN** the caller receives the error.

#### Scenario: Different selectors in a dispatch

- **WHEN** a matcher requests an absent grammar and then a present grammar in the same dispatch
- **THEN** the second request returns its hit, repeated equivalent requests reuse their result, and the cursor range is parsed only once.

#### Scenario: Text-only matcher

- **WHEN** setup, registry inspection, health reporting and a text-only dispatch run without requesting syntax
- **THEN** gf.nvim performs no Tree-sitter module loading, parser lookup or parsing for those operations.

## ADDED Requirements

### Requirement: Expose the invoking buffer name

Each dispatch SHALL expose the invoking buffer's name at dispatch start as `ctx.filename`, with nil for an unnamed buffer.

#### Scenario: Buffer renamed between dispatches

- **WHEN** a named buffer is renamed after the first callback of a dispatch begins
- **THEN** all callbacks in that dispatch see the original name and a subsequent dispatch sees the new name.

#### Scenario: Unnamed buffer

- **WHEN** a matcher runs in an unnamed buffer
- **THEN** its context has a nil filename.

### Requirement: Capture from the invoking line

The context SHALL expose `ctx:capture(pattern)` with the same result as `gf.matcher.capture_at(ctx.line_content, ctx.col, pattern)`.

#### Scenario: Select a repeated token by byte position

- **WHEN** the invoking line contains two quoted paths and a matcher uses a pattern capturing the path between quotes
- **THEN** a cursor within the second quoted match selects its capture, and a cursor between the matches yields nil.
