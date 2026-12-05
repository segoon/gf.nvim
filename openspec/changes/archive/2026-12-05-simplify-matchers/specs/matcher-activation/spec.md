## MODIFIED Requirements

### Requirement: Inspect registered matchers

gf.matchers() SHALL return a fresh table keyed by registered name, including explicit-only providers and all four bundled providers. Each value SHALL contain desc, normalized filetypes and the original match callback or module name. Queries SHALL preserve deferred loading. Mutating a returned table or filetype list SHALL leave subsequent queries and dispatch unaffected.

#### Scenario: Query before setup

- **WHEN** a caller queries the registry before setup
- **THEN** the result includes bundled and custom registrations with descriptions, including module names for deferred providers.

### Requirement: Discover matcher declarations

The registry SHALL scan visible lua/gf/matchers/*.lua declarations, preserving dots in filename stems as matcher names. Each declares nonblank desc, optional filetypes with registration semantics, and a callback or module name. Discovery alone SHALL register the bundled cmake, makefile, schema_ref and ya_make callbacks. Discovery and inspection SHALL neither invoke callbacks nor load deferred match modules.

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
