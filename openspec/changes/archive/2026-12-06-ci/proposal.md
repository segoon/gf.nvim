# Proposal

## Why

Contributors currently run the checks locally. A passing run on one editor version can miss a regression on the supported 0.11 series or a compatibility issue in an upcoming Neovim release.

## What Changes

- Run GitHub Actions on pull requests and pushes to master.
- Run lint once and report the full headless test suite separately for Neovim 0.11, latest stable and dev (nightly).
- Provision test dependencies on clean Linux runners so the suite exercises parser-dependent and lazy-loading behavior.

- Display linked Lint and Tests status badges below the README title so readers can see the master branch results.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

The workflow and any CI dependency setup belong to repository tooling. Contributors continue to use the Makefile as the entry point for checks.
