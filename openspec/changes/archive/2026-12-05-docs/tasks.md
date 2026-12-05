# Tasks

## 1. Publish the Neovim help page

- [x] 1.1 Write `doc/neogf.txt` in Vim help format. Cover setup, direct invocation, ordered opt-in callbacks, counted native fallback, and the five ya.make variables with their context and missing-file behavior. Cross-check examples with the README, Lua modules, and headless navigation checks.
- [x] 1.2 Verify discoverability in clean headless Neovim by placing a temporary copy of the help tree on the runtime path, generating its helptags, and opening `:help neogf` and each documented section tag. Confirm each lands in neogf.txt at the intended section.

## 2. Record the maintenance rule

- [x] 2.1 Add the rule to the repository conventions in root `AGENTS.md`. Verify it names `doc/neogf.txt` and requires an update after every change.
