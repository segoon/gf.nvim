# plugin-identity Specification

## Purpose

Give users consistent names for installing gf.nvim, configuring it and finding its documentation in Neovim.

## Requirements

### Requirement: Install the renamed repository

The existing GitHub repository SHALL have the canonical name segoon/gf.nvim. The documented lazy.nvim specification SHALL load the plugin on the first gf keypress.

#### Scenario: Repository identity

- **WHEN** a maintainer checks the repository after the rename
- **THEN** its GitHub repository ID matches the original ID and its full name is segoon/gf.nvim.

### Requirement: Configure and inspect gf.nvim

The plugin SHALL export its Lua API and providers under gf, read buffer context from vim.b.gf, and expose its health report via :checkhealth gf. It SHALL provide no compatibility aliases for the old namespace.

#### Scenario: Deferred provider after setup

- **WHEN** a user configures the plugin through require("gf").setup() and runs :checkhealth gf before dispatch
- **THEN** bundled providers appear as Lua callbacks, and any registered deferred module retains its observed load state.

#### Scenario: Buffer configuration

- **WHEN** a named ya.make buffer supplies its source root through vim.b.gf.source_root and the cursor selects a supported ARCADIA_ROOT reference
- **THEN** gf resolves the path using that source root.

### Requirement: Discover help without shadowing the native command

The plugin SHALL publish its main help at gf.nvim and its topic tags under gf.nvim-*.

#### Scenario: Open plugin and native help

- **WHEN** a user opens :help gf.nvim and then :help gf
- **THEN** the first command opens the plugin manual and the second opens Neovim's native gf documentation.
