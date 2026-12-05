## ADDED Requirements

### Requirement: Discover matcher declarations

The registry SHALL discover gf/matchers/*.lua in visible runtime directories, including all five bundled declarations. A file's stem supplies its name, preserving embedded dots. It SHALL return a table with nonblank desc, optional filetypes with existing registration semantics, and a match module name. Discovery, queries and health inspection SHALL preserve deferred module loading.

#### Scenario: Inspect before setup

- **WHEN** a visible root contains gf/matchers/company.paths.lua returning a declaration for companybuild
- **THEN** gf.matchers() and :checkhealth gf expose company.paths before setup, with its implementation module still unloaded.

#### Scenario: Broken extension

- **WHEN** a declaration fails to load or contains an invalid field
- **THEN** discovery identifies its file and cause, names the field for validation errors, and makes other valid declarations available.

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
