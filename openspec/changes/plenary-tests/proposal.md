# Proposal

## Why

The Makefile launches 11 Lua scripts in 14 headless sessions. Several scripts exercise many independent behaviors in sequence, so a failed assertion stops later checks and identifies the failure primarily by line number.

## What Changes

- Run named Plenary specs through the existing `make test` entry point.
- Port the current checks, including real buffer navigation, native counted fallback, and four fresh-start lazy.nvim scenarios.
- Document contributor setup and how to run an individual spec.

## Capabilities

This is a test tooling change. Existing plugin requirements provide the behavioral baseline.

### New Capabilities

### Modified Capabilities

## Impact

The migration affects tests, the Makefile, and contributor instructions. Plenary becomes a development dependency. Users can continue loading gf.nvim with its existing runtime dependencies.
