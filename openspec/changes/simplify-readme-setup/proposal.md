# Proposal

## Why

Readers looking for a copyable lazy.nvim configuration have to piece together the plugin spec and parser prerequisites from separate paragraphs.

## What Changes

- Split README setup into lazy.nvim and manual installation paths, with the shared Neovim 0.11+ requirement stated once.
- Put the parser provider in the lazy.nvim spec’s `dependencies` field and express parser installation in its configuration. Keep the first-keypress trigger and default setup.
- Give manual users the setup call and a compact list of parser prerequisites. Move the counted fallback explanation out of setup.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

The change affects the README installation examples. Parser selection depends on the matchers the reader uses.
