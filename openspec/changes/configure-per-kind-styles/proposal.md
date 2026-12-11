# Proposal

## Why

A single span highlight makes paths, tags and links look alike. Users need recognizable inline symbols and control over how each reference kind appears.

## What Changes

- **BREAKING** Make `setup().style` the sole configuration for reference decorations.
- Provide shared defaults under `all` and independent overrides under `file`, `tag` and `link` for span highlights, suffix text and suffix highlights.
- Offer opt-in, per-kind Unicode hints with one setting.

## Capabilities

### New Capabilities

### Modified Capabilities

- `reference-discovery` changes the configuration and rendering of visual hints.

## Impact

Affects setup validation, decoration rendering, LuaCATS types, headless decoration tests, README examples and Vim help.
