# Proposal

## Why

Users currently have to leave Neovim help to look up how to configure a matcher or why a jump fell through to native `gf`. An indexed help page will put that reference inside the editor.

## What Changes

- Add `doc/neogf.txt` with the entry tag `*neogf*` and tagged sections for setup, matcher callbacks, and the shipped ya.make matcher.
- Add a repository convention to root `AGENTS.md`: “Update the Neovim help page (`doc/neogf.txt`) after every change.”

## Capabilities

This documentation-only change describes the existing navigation API.

## Impact

Users can open the reference with `:help neogf` once the plugin is on the runtime path and its help tags are indexed. Contributors maintain that page with each change.
