# Spec Delta

## MODIFIED Requirements

### Requirement: Register named providers

Registration SHALL accept a stable name, required nonblank string desc, optional filetypes, and a callback or module name exporting a callback. Omitted filetypes mean wildcard, including empty buffer filetypes. An empty list means explicit activation only. Registration SHALL work before and after setup, survive repeated setup, and replace the same name in place.

#### Scenario: Deferred provider

- **WHEN** a module-name provider is registered and its buffer becomes eligible
- **THEN** its module remains unloaded until dispatch reaches that provider.

#### Scenario: Invalid replacement

- **WHEN** a replacement registration omits desc or supplies a non-string or whitespace-only value
- **THEN** the error identifies register_matcher and desc, explains the required input, and preserves the existing registration and activation.

## ADDED Requirements

### Requirement: Inspect registered matchers

gf.matchers() SHALL return a fresh table keyed by registered name, including explicit-only providers and all five described bundled providers. Each value SHALL contain desc, normalized filetypes and the original match callback or module name. Queries SHALL preserve deferred loading. Mutating a returned table or filetype list SHALL leave subsequent queries and dispatch unaffected.

#### Scenario: Query before setup

- **WHEN** a caller queries the registry before setup
- **THEN** the result includes bundled and custom registrations with descriptions, including module names for deferred providers.

### Requirement: Filter registrations

matchers(opts) SHALL accept optional filetypes and buffer filters. A filetypes list selects declarations applicable to any requested filetype, including wildcard providers. A buffer selects the registered providers active there, with zero denoting the current buffer. Supplying both filters SHALL return their intersection.

#### Scenario: Explicit activation in a custom buffer

- **WHEN** schema_ref is enabled by name in the current scratch buffer
- **THEN** the buffer query includes schema_ref, and adding a yaml filter retains it while adding a scratch filter excludes it.

#### Scenario: Empty selection

- **WHEN** the requested filetypes list is empty or the supplied buffer has no active registered providers
- **THEN** the result is an empty table.
