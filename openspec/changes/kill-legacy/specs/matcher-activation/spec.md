## MODIFIED Requirements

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

### Requirement: Filter registrations

matchers(opts) SHALL accept optional filetypes and buffer filters. A filetypes list selects declarations applicable to any requested filetype, including wildcard providers. A buffer selects the registered providers active there, with zero denoting the current buffer. Supplying both filters SHALL return their intersection.

#### Scenario: Explicit activation in a custom buffer

- **WHEN** jsonschema_ref is enabled by name in the current scratch buffer
- **THEN** the buffer query includes jsonschema_ref, and adding a yaml filter retains it while adding a scratch filter excludes it.

#### Scenario: Empty selection

- **WHEN** the requested filetypes list is empty or the supplied buffer has no active registered providers
- **THEN** the result is an empty table.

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
