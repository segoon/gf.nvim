# Proposal

## Why

GitHub runs lint and three Neovim test jobs on pull requests, but contributors can currently merge a failing change or push it directly to master.

## What Changes

- Require a pull request for updates to `master`, including updates by repository administrators.
- Require the existing GitHub Actions checks `lint`, `Neovim v0.11.5`, `Neovim stable`, and `Neovim nightly` for merges.

## Capabilities

### New Capabilities

- `pull-request-merging` defines how changes qualify for merge into master.

### Modified Capabilities

## Impact

Enforcement belongs in the GitHub settings for segoon/gf.nvim. Contributors who currently push directly to master will need to push a topic branch and open a PR.
