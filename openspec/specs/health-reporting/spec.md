# health-reporting Specification

## Purpose

Help users diagnose gf behavior by inspecting registrations, configured filetypes and active buffer selections inside Neovim.

## Requirements

### Requirement: Inspect registered matchers

The health report SHALL list registered matchers in registration order, including each name, filetype scope and provider form. For module providers it SHALL show the module name and observed load state without loading the module or invoking callbacks.

#### Scenario: Explicit-only deferred matcher

- **WHEN** a module provider registered with an empty filetype list has never run
- **THEN** the report labels it explicit-only and deferred, and the module remains unloaded.

### Requirement: List configured filetypes

The Filetypes section SHALL display the configured automatic scope, one filetype per row. An omitted or wildcard-only setup scope SHALL display a single literal `*`. The check SHALL preserve existing setup state.

#### Scenario: Default scope

- **WHEN** setup has run with filetypes omitted or set to {"*"}
- **THEN** Filetypes contains one row displaying `*`.

### Requirement: List active buffers

The Buffers section SHALL include one concise row per loaded buffer with active registered matchers. Each row SHALL show its buffer number followed by the applicable filetype groups and explicit named selections, marking the latter as `name=<matcher>`. The report SHALL preserve mappings, selections and provider load state.

#### Scenario: Two active buffers

- **WHEN** buffer 7 activates yamake and buffer 9 activates companybuild and yamake
- **THEN** their rows read `7: yamake` and `9: companybuild, yamake`.

#### Scenario: Explicit matcher

- **WHEN** a buffer activates companybuild and explicitly selects company.paths by name
- **THEN** its row includes both `companybuild` and `name=company.paths`.
