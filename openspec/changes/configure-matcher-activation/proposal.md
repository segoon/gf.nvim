# Proposal

## Why

Users configure editors by filetype and buffer. Today every user assembles a callback list and setup installs a global mapping, even in buffers where none of those callbacks applies.

## What Changes

- Register named providers and automatically activate applicable providers with a buffer-local Normal-mode gf mapping.
- Let users enable and disable live selectors by matcher name or declared filetype in individual buffers.
- **BREAKING** Empty setup automatically includes bundled providers. An explicit legacy matchers list retains its ordered behavior, including native fallback for an empty list.
- Reconcile configuration changes immediately, preserve user mappings, and validate configuration with actionable errors.

## Capabilities

### New Capabilities

- `matcher-activation` covers setup, registration, buffer selection, dispatch and mapping ownership.

### Modified Capabilities

- `ya-make-navigation` covers automatic registration and explicit activation in additional buffers.

## Impact

Public Lua API, mapping lifecycle, bundled provider, lazy.nvim setup examples, headless tests, README, Neovim help and architecture guidance.
