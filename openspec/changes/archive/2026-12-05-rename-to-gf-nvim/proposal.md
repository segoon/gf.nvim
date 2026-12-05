# Proposal

## Why

Use gf.nvim as the project name wherever users install, configure or inspect the plugin.

## What Changes

- **BREAKING** Rename the Lua namespace to `gf` and the buffer configuration to `vim.b.gf`. Remove the old entry points without compatibility aliases.
- Rename the health check to `:checkhealth gf` and the help entry to `:help gf.nvim`. Reserve the bare gf help tag for Neovim.
- Rename the existing GitHub repository to `segoon/gf.nvim` and update the checkout's origin and installation examples.

## Capabilities

### New Capabilities

- `plugin-identity` defines the installation, configuration and discovery names of the plugin.

### Modified Capabilities

## Impact

Rename runtime files, plugin-owned identifiers, diagnostics, documentation, tests, and current OpenSpec references, including the pending desc proposal. The existing matcher names, gf mapping and navigation behavior carry over.
