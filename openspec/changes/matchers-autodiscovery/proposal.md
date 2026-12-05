# Proposal

## Why

Today a bundled matcher needs an entry in both the provider table and the order list in lua/gf.lua. Users and extension authors should be able to publish the same small declaration in their own runtime directories and have existing buffers pick it up automatically.

## What Changes

- Discover gf/matchers/*.lua declarations across Neovim's visible runtime paths. Use the filename stem as the matcher name and defer loading its implementation module until dispatch.
- Move the five bundled registrations to this convention. Keep their public names and the existing explicit registration API.
- Refresh the registry and reconcile buffer mappings automatically when runtime paths are added, removed or reordered.

## Capabilities

### Modified Capabilities

- `matcher-activation` gains runtime-path discovery, deterministic declaration precedence and automatic refresh.

## Impact

Affects the registry, activation, health and query consumers, lazy.nvim integration tests, README and indexed help. An extension can ship a declaration and its own Lua module without a setup callback.
