# Proposal

## Why

The Neovim 0.11.5 CI job failed with E303 when the discovery spec edited an unnamed buffer. The same edit fails locally with an unusable swap directory and succeeds with swap disabled. [CI job](https://github.com/segoon/gf.nvim/actions/runs/47652243073/job/146090710921)

## What Changes

- Disable swap files in the minimal init shared by the Plenary harness and its workers. This lets temporary test buffers work independently of the runner's swap directory.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

The implementation is confined to the headless test configuration in `tests/minimal_init.lua`.
