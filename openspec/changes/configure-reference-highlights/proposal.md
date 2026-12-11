# Proposal

## Why

Reference spans currently have a boolean underline switch. Users should be able to pick the same dotted, dashed, colored or linked styles they already use for other Neovim highlight groups.

## What Changes

- **BREAKING** Replace the `references` setup option with independent top-level `highlight` and `virtual_text` options.
- Accept a `vim.api.keyset.highlight` table for the exact reference span. A plain underline is available through `highlight = { underline = true }`.
- Keep per-kind inline UTF-8 suffixes and remove gutter signs. Both remaining decoration modes are opt-in.

## Capabilities

### New Capabilities

### Modified Capabilities

- `reference-discovery` changes the public configuration for visual hints. Its baseline is the completed, unarchived `discover-typed-references` change. Sync that capability before syncing this delta.

## Impact

Update setup validation and LuaCATS annotations, decoration rendering, help, README and the headless decoration and lazy-loading fixtures.
