# Proposal

## Why

Users need a compact inventory of registered matchers, the session's configured filetypes and the matcher groups active in each loaded buffer.

## What Changes

- Add native `:checkhealth neogf` with three lists: Registered matchers, Filetypes, and Buffers.
- Show a wildcard scope as a single literal `*`. Identify explicit matcher selections with `name=`.
- Read existing configuration without loading providers or invoking callbacks.

## Capabilities

### New Capabilities

- `health-reporting` exposes the plugin's current configuration through Neovim health reports.

### Modified Capabilities

## Impact

Add a health module and internal read access to dispatcher state. Document the command in Neovim help and the README. Exercise it through the real headless Neovim command.
