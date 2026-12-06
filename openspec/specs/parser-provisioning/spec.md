# parser-provisioning Specification

## Purpose

Control how bundled navigation responds when a required Tree-sitter grammar is unavailable.

## Requirements

### Requirement: Missing parser policy

Setup SHALL accept missing_parsers values ignore, hint, lazy_install and install. The default SHALL be ignore. Invalid values SHALL produce an actionable setup error and preserve prior configuration. An available grammar SHALL be usable without an installer.

#### Scenario: Passive modes

- **WHEN** a matcher needs an absent grammar under ignore or hint
- **THEN** existing navigation fallback continues without installing anything, and hint identifies the missing grammar and remediation once per grammar per session while ignore stays silent.

### Requirement: Wait for automatic installation

Under lazy_install the plugin SHALL synchronously provision a missing managed grammar when navigation requests it. Under install it SHALL synchronously provision all missing managed grammars during setup. The managed set SHALL comprise cmake, make, json and yaml. After success the original operation SHALL continue without a second keypress.

#### Scenario: First navigation needs two grammars

- **WHEN** the first lazy_install navigation follows a JSON reference into YAML and both grammars are missing
- **THEN** the same invocation obtains each grammar when needed and locates the target, without installing unrelated grammars.

#### Scenario: Setup on first keypress

- **WHEN** a lazy.nvim key trigger runs setup under install
- **THEN** setup waits for the missing managed grammars and dispatch handles the original keypress including its count.

#### Scenario: Installation fails

- **WHEN** an installer is unavailable, reports failure or leaves a grammar unloadable
- **THEN** the plugin identifies the grammar and cause, preserves working navigation and applies the same fallback as an unavailable grammar.
