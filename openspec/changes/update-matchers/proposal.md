# Proposal

## Why

Bundled matcher declarations, implementations and language-specific helpers belong together under lua/gf/matchers/. A single runtime-relative location lets bundled matchers, extensions and user configuration use the same discovery convention.

## What Changes

- **BREAKING** Move declaration discovery from `gf/matchers/*.lua` to `lua/gf/matchers/*.lua` across visible Neovim runtime roots. Extensions using the previous layout must move their declaration files.
- Move the five bundled declarations into that directory. Discovery remains their sole registration source.
- Continue deriving matcher names from filename stems and loading the declared implementation module on dispatch.

- Move bundled matcher implementations and their format-specific helpers and scripts beneath `lua/gf/matchers/`. Keep the dispatcher and `lua/gf/*.lua` generic.
- Move the `ya.make` basename activation rule into its declaration and preserve activation in buffers whose filetype is unset. Preserve bundled matcher names and lazy implementation loading.

## Capabilities

### Modified Capabilities

- `matcher-activation` specifies the new discovery path and the behavior of bundled registrations when their runtime root disappears.

## Impact

Update the discovery glob, module references, adapter script paths, bundled file layout, discovery and lazy.nvim fixtures, formatting and lint targets, README and Neovim help.
