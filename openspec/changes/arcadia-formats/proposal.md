# Proposal

## Why

Arcadia configurations encode paths as mapping keys, URI-like values and registry names. Native gf cannot derive their destinations from the text alone, while several a.yaml references already have specialized matchers.

## What Changes

- Follow verified source files, directories and web destinations at the documented positions in the eleven selected formats. The design records a disposition for each format, including identifiers with no established destination.
- Follow AI Suite parent presets, rules, skills and native hook build targets.
- Extend ya.make navigation to ordinary path arguments in selected macros. Preserve existing variable expansion, counted fallback, reference discovery and lazy loading.
- Recognize configuration roles narrowly enough that unrelated configuration files retain their current behavior.

## Capabilities

### New Capabilities

- `matchers/arcadia-config-navigation` covers navigation from Arcadia configuration fields to checkout, build and web destinations.

### Modified Capabilities

- `matchers/ya-make-navigation` gains literal macro argument navigation.

## Impact

Affects bundled matcher declarations and adapters, file recognition, candidate discovery, headless navigation fixtures, README and Vim help. The existing matcher result API can represent every proposed destination.
