## MODIFIED Requirements

### Requirement: Discover matcher declarations

The registry SHALL discover lua/gf/matchers/*.lua in visible runtime directories, as the sole source of bundled registrations for cmake, makefile, schema_ref, typescript and ya_make. A file's stem supplies its name, preserving embedded dots. It SHALL return a table with nonblank desc, optional filetypes with existing registration semantics, and a match module name. Discovery, queries and health inspection SHALL preserve deferred module loading.

#### Scenario: Inspect before setup

- **WHEN** a visible root contains lua/gf/matchers/company.paths.lua returning a declaration for companybuild
- **THEN** gf.matchers() and :checkhealth gf expose company.paths before setup, with its implementation module still unloaded.

#### Scenario: Broken extension

- **WHEN** a declaration fails to load or contains an invalid field
- **THEN** discovery identifies its file and cause, names the field for validation errors, and makes other valid declarations available.

#### Scenario: Remove and restore the bundled runtime root

- **WHEN** the registry has discovered the five bundled matchers and their only runtime root is removed, with no explicit overrides
- **THEN** all five names disappear from gf.matchers(), and restoring the root discovers them again with their implementation modules still deferred.

#### Scenario: Extension awaiting migration

- **WHEN** an extension provides its declaration only at the old top-level gf/matchers/company.paths.lua path
- **THEN** discovery skips it. Moving it to lua/gf/matchers/company.paths.lua makes it discoverable on the next scan.


## ADDED Requirements

### Requirement: Activate a discovered matcher by declared basename

A declaration MAY associate an exact basename with one of its declared filetypes. For an eligible buffer the registry SHALL activate that provider and use the declared filetype for the activation label. The bundled ya_make declaration SHALL own the ya.make basename rule.

#### Scenario: Filename without a detected filetype

- **WHEN** a buffer named ya.make has no filetype, yamake is allowed by setup, and the bundled declaration is visible
- **THEN** ya_make participates once and the buffer retains its original filetype.

#### Scenario: Provider replacement

- **WHEN** the winning ya_make declaration or explicit replacement has no basename alias
- **THEN** naming a buffer ya.make alone does not activate that provider.
