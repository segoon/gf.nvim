## Purpose

Let extensions declare which filetypes they understand and let users select how gf behaves in each buffer.

## ADDED Requirements

### Requirement: Register named providers

Registration SHALL accept a stable name, optional filetypes, and a callback or module name exporting a callback. Omitted filetypes mean wildcard, including empty buffer filetypes. An empty list means explicit activation only. Registration SHALL work before and after setup, survive repeated setup, and replace the same name in place.

#### Scenario: Deferred provider

- **WHEN** a module-name provider is registered and its buffer becomes eligible
- **THEN** its module remains unloaded until dispatch reaches that provider.

### Requirement: Activate selectors per buffer

Enable and disable SHALL accept a buffer and exactly one selector, name or filetype. Zero denotes the current buffer at call time. Explicit selections bypass automatic scope, are additive and idempotent, survive filetype changes, and expire on wipe. Disabling releases only that selection.

#### Scenario: Late extension

- **WHEN** a scratch buffer selects a filetype before a matching provider registers
- **THEN** registration makes that provider available there immediately and preserves the buffer's actual filetype.

### Requirement: Reconcile mappings

Setup SHALL allow automatic activation for all filetypes by default or restrict it to the supplied filetypes. After each configuration change, buffer load or filetype change, affected loaded buffers SHALL reflect current eligibility. Automatic activation SHALL preserve existing local mappings. Explicit activation MAY displace them and SHALL restore them when explicit precedence ends if neogf still owns the mapping.

#### Scenario: Local override

- **WHEN** a user replaces neogf's buffer-local mapping and unrelated configuration is reconciled
- **THEN** the user's replacement remains installed.

#### Scenario: End of eligibility

- **WHEN** the last eligible provider disappears in a buffer where neogf owns gf
- **THEN** neogf releases its local mapping and the previous applicable mapping becomes available.

### Requirement: Dispatch deterministically

Dispatch SHALL try explicit names, explicitly selected filetypes, the eligible automatic filetype, then applicable wildcard providers. Each name runs at most once. Providers receive bufnr, winid, and count. A handled result ends dispatch. When all decline, native gf receives the original count.

#### Scenario: Lazy first keypress

- **WHEN** the user types 2gf as the first lazy.nvim loading trigger and all matchers decline
- **THEN** the same invocation runs native 2gf without requiring a second keypress.

### Requirement: Preserve legacy setup

An explicit opts.matchers list SHALL retain ordered zero-argument dispatch, existing factory support and native counted fallback, including when empty.

#### Scenario: Explicit empty list

- **WHEN** setup receives an empty matchers list in a ya.make buffer
- **THEN** gf uses native fallback even though a bundled provider exists.

### Requirement: Reject invalid configuration atomically

Malformed declarations, invalid buffers, ambiguous selectors and unknown explicit names SHALL produce actionable diagnostics identifying the operation and invalid input, and preserve the prior working configuration and mappings.

#### Scenario: Conflicting selectors

- **WHEN** enable_matcher receives both name and filetype
- **THEN** the diagnostic explains how to pass one selector per call and neither selection is applied.
