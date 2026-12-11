# matcher-activation Specification

## Purpose

Let extensions declare which filetypes they understand and let users select how gf behaves in each buffer.

## Requirements

### Requirement: Register named providers

Registration SHALL accept a stable name, required nonblank string desc, optional filetypes, and a callback or module name exporting a callback. Omitted filetypes mean wildcard, including empty buffer filetypes. An empty list means explicit activation only. Registration SHALL work before and after setup, survive repeated setup, and replace the same name in place.

#### Scenario: Deferred provider

- **WHEN** a module-name provider is registered and its buffer becomes eligible
- **THEN** its module remains unloaded until dispatch reaches that provider.

#### Scenario: Invalid replacement

- **WHEN** a replacement registration omits desc or supplies a non-string or whitespace-only value
- **THEN** the error identifies register_matcher and desc, explains the required input, and preserves the existing registration and activation.

### Requirement: Activate selectors per buffer

Enable and disable SHALL accept a buffer and exactly one selector, name or filetype. Zero denotes the current buffer at call time. Explicit selections bypass automatic scope, are additive and idempotent, survive filetype changes, and expire on wipe. Disabling releases only that selection.

#### Scenario: Late extension

- **WHEN** a scratch buffer selects a filetype before a matching provider registers
- **THEN** registration makes that provider available there immediately and preserves the buffer's actual filetype.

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

#### Scenario: Lazy first keypress

- **WHEN** the user types 2gf as the first lazy.nvim loading trigger and all matchers decline
- **THEN** the same invocation runs native 2gf without requiring a second keypress.

#### Scenario: Read a multibyte line

- **WHEN** a provider runs with the cursor following multibyte characters
- **THEN** line_content contains the full source line without its newline and col identifies the cursor byte in Lua string coordinates.

#### Scenario: Resolver context and decline

- **WHEN** a resolver receives the invoking bufnr, winid, count, one-based line and byte col, and line_content
- **THEN** returning an empty table declines and a path or URL destination ends dispatch.

#### Scenario: Key-triggered load for each kind

- **WHEN** a configured lazy.nvim trigger is the first press of gf, <C-]> or gx on its associated reference
- **THEN** that invocation loads the plugin and follows the reference, including with decorations disabled.

#### Scenario: Tag history

- **WHEN** a provider-owned tag jump succeeds and the user presses <C-t>
- **THEN** the invoking window returns to the original buffer and cursor position. A decline, failed jump or no movement adds no tag-stack entry.

### Requirement: Reject invalid configuration atomically

Malformed declarations, invalid buffers, ambiguous selectors and unknown explicit names SHALL produce actionable diagnostics identifying the operation and invalid input, and preserve the prior working configuration and mappings.

#### Scenario: Conflicting selectors

- **WHEN** enable_matcher receives both name and filetype
- **THEN** the diagnostic explains how to pass one selector per call and neither selection is applied.

### Requirement: Inspect registered matchers

gf.matchers() SHALL return a fresh table keyed by registered name, including explicit-only providers and all four bundled providers. Each value SHALL contain desc, normalized filetypes and the original match callback or module name. Queries SHALL preserve deferred loading. Mutating a returned table or filetype list SHALL leave subsequent queries and dispatch unaffected.

#### Scenario: Query before setup

- **WHEN** a caller queries the registry before setup
- **THEN** the result includes bundled and custom registrations with descriptions, including module names for deferred providers.

### Requirement: Filter registrations

matchers(opts) SHALL accept optional filetypes and buffer filters. A filetypes list selects declarations applicable to any requested filetype, including wildcard providers. A buffer selects the registered providers active there, with zero denoting the current buffer. Supplying both filters SHALL return their intersection.

#### Scenario: Explicit activation in a custom buffer

- **WHEN** jsonschema_ref is enabled by name in the current scratch buffer
- **THEN** the buffer query includes jsonschema_ref, and adding a yaml filter retains it while adding a scratch filter excludes it.

#### Scenario: Empty selection

- **WHEN** the requested filetypes list is empty or the supplied buffer has no active registered providers
- **THEN** the result is an empty table.

### Requirement: Open matcher destinations

The dispatcher SHALL accept {path = path} with optional destination coordinates or a locate callback, {url = url}, or {}. It SHALL open a file by its literal path, apply supplied one-based line and byte column, and pass URLs to Neovim's URL opener. A missing resolved file SHALL report E447 and preserve the original buffer and cursor. A locate callback SHALL be mutually exclusive with either top-level coordinate. Invalid results SHALL identify the offending matcher.

#### Scenario: Positioned destination

- **WHEN** a matcher returns a path, line and col identifying a value in the current or another document
- **THEN** gf opens that file and lands at the supplied position.

#### Scenario: URL result

- **WHEN** a matcher returns a URL containing a query and fragment
- **THEN** gf passes the complete URL to the opener once and ends dispatch.

#### Scenario: Conflicting position fields

- **WHEN** a path result combines locate with line, col, or both
- **THEN** the dispatcher identifies the matcher and conflicting fields before loading the target or calling locate.

#### Scenario: Deferred position

- **WHEN** a matcher returns a path and locate(bufnr)
- **THEN** the dispatcher loads or reuses the destination buffer, including unsaved edits, and passes its number to locate while the source window stays in place. A returned { line, col } gives the one-based line and byte column for the jump. A missing file reports E447 before locate runs.

#### Scenario: Locator declines or reports an error

- **WHEN** locate returns {} or { error = message }
- **THEN** an empty result silently continues dispatch from the source position. An error reports the supplied message and ends dispatch at that position.

### Requirement: Offer optional text helpers

The gf.matcher module SHALL offer capture_at(line_content, col, pattern) to select a string capture from the cursor-selected match and expand(text, pattern, lookup) to substitute captured names in one pass. Each helper SHALL be independently usable. Matchers choose their grammar and lookup source and may parse inputs directly.

#### Scenario: Two quoted references

- **WHEN** the caller supplies a quoted-token pattern and the cursor is inside the second of two matches
- **THEN** capture_at returns the second capture. A cursor between matches yields nil.

#### Scenario: Multiple variables

- **WHEN** a captured path contains two placeholders recognized by the supplied pattern
- **THEN** expand uses the callback for each name and returns the fully substituted string. An unknown name or zero matches yields nil.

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

### Requirement: Discover matcher declarations

The registry SHALL scan visible lua/gf/matchers/*.lua declarations, preserving dots in filename stems as matcher names. Each declares nonblank desc, optional filetypes with registration semantics, and a callback or module name. Discovery alone SHALL register the bundled cmake, makefile, jsonschema_ref and ya_make callbacks. Discovery and inspection SHALL neither invoke callbacks nor load deferred match modules.

#### Scenario: Inspect before setup

- **WHEN** a visible root contains lua/gf/matchers/company.paths.lua returning a declaration for companybuild
- **THEN** gf.matchers() and :checkhealth gf expose company.paths before setup, with its implementation module still unloaded.

#### Scenario: Broken extension

- **WHEN** a declaration fails to load or contains an invalid field
- **THEN** discovery identifies its file and cause, names the field for validation errors, and makes other valid declarations available.

#### Scenario: Remove and restore the bundled runtime root

- **WHEN** the registry has discovered the four bundled matchers and their only runtime root is removed, with no explicit overrides
- **THEN** all four names disappear from gf.matchers(), and restoring the root discovers them again without invoking their callbacks.

#### Scenario: Extension awaiting migration

- **WHEN** an extension provides its declaration only at the old top-level gf/matchers/company.paths.lua path
- **THEN** discovery skips it. Moving it to lua/gf/matchers/company.paths.lua makes it discoverable on the next scan.

#### Scenario: TypeScript buffer without extensions

- **WHEN** setup discovers only bundled providers and opens a TypeScript buffer
- **THEN** the registry contains no TypeScript import matcher and installs no gf mapping for that buffer.

#### Scenario: Bundled schema matcher name

- **WHEN** only bundled declarations are present
- **THEN** registry inspection and health list the schema matcher solely as jsonschema_ref. It activates automatically for JSON and YAML. Explicit selection of schema_ref reports an unknown matcher.

### Requirement: Activate a discovered matcher by declared basename

A declaration MAY associate an exact basename with one of its declared filetypes. For an eligible buffer the registry SHALL activate that provider and use the declared filetype for the activation label. The bundled ya_make declaration SHALL own the ya.make basename rule.

#### Scenario: Filename without a detected filetype

- **WHEN** a buffer named ya.make has no filetype, yamake is allowed by setup, and the bundled declaration is visible
- **THEN** ya_make participates once and the buffer retains its original filetype.

#### Scenario: Provider replacement

- **WHEN** the winning ya_make declaration or explicit replacement has no basename alias
- **THEN** naming a buffer ya.make alone does not activate that provider.

### Requirement: Resolve discovery conflicts deterministically

Discovery SHALL consider runtime roots in Neovim order and filenames in lexical order within each root. The first valid declaration for a name wins. Explicit register_matcher() registrations SHALL take precedence over discovered names across refreshes.

#### Scenario: Override survives refresh

- **WHEN** two visible roots declare company.paths and a user registers that name explicitly before or after discovery
- **THEN** only the explicit registration participates in queries and dispatch, including after the roots are reordered.

### Requirement: Refresh automatically on runtime path changes

Adding, removing or reordering visible runtime paths SHALL automatically update the effective registry and reconcile configured loaded buffers. Ordinary dispatch and repeated inspection with unchanged paths SHALL reuse cached discovery results.

#### Scenario: Extension loads after its buffer

- **WHEN** a plugin adds its runtime directory after setup while a matching buffer is open
- **THEN** that buffer gains its eligible gf mapping and the next gf can follow the reference without user configuration or a buffer switch.

#### Scenario: Remove a winning root

- **WHEN** a runtime directory providing the winning declaration is removed
- **THEN** the next visible valid declaration takes its place, or the name disappears if no source remains, and affected buffers follow the existing mapping ownership rules.

### Requirement: Retrace a same-file jump

When a matcher moves the cursor to a different position in the current file, gf SHALL record the invoking position in the current window's jumplist.

#### Scenario: Return to the reference

- **WHEN** a positioned destination or a successful locator moves the cursor to a definition in the same file
- **THEN** pressing Ctrl-O once returns to the original line and byte column

#### Scenario: No movement

- **WHEN** the destination equals the current position or navigation ends with a missing-target error
- **THEN** the cursor and jumplist retain their prior state

### Requirement: Plain directory destinations

When a matcher returns a plain path to an existing directory, the dispatcher SHALL open its literal path with Neovim's ordinary edit behavior so the configured directory handler can take over.

#### Scenario: Directory with spaces

- **WHEN** a matcher returns only a path to an existing directory named `source tree`
- **THEN** Neovim receives that directory as one edit target and gf treats the navigation as handled.
