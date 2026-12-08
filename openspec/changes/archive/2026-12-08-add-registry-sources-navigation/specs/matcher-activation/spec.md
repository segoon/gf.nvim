## ADDED Requirements

### Requirement: Plain directory destinations

When a matcher returns a plain path to an existing directory, the dispatcher SHALL open its literal path with Neovim's ordinary edit behavior so the configured directory handler can take over.

#### Scenario: Directory with spaces

- **WHEN** a matcher returns only a path to an existing directory named `source tree`
- **THEN** Neovim receives that directory as one edit target and gf treats the navigation as handled.
