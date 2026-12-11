# Proposal

## Why

Project-specific references are hard to spot, and the same file can contain both paths and named declarations. Users should be able to see which text is actionable and follow it with the key appropriate to its meaning.

## What Changes

- **BREAKING** Bundled named declarations move from Normal-mode `gf` to `<C-]>`, with tag-stack return via `<C-t>`. Files use `gf` and provider-owned external links use `gx`.
- Give bundled providers a range-based discovery callback and a separate on-demand resolver. Use discovery for both keypresses and decoration.
- Offer opt-in underlines, inline UTF-8 suffixes and gutter signs. Discover visible ranges on demand, with no idle crawl.
- Support first-press lazy loading for each key and ordinary fallback for unhandled references.

## Capabilities

### New Capabilities

- `reference-discovery` defines typed candidates, exact source spans and viewport decorations.

### Modified Capabilities

- `matcher-activation` covers dispatch, mapping ownership and fallback for three keys.
- `matchers/ayaml-core-navigation` assigns tag navigation to named declarations and preserves file navigation for paths.
- `matchers/ayaml-pci-dss-navigation` assigns tag navigation to named declarations and preserves file navigation for paths.
- `matchers/ayaml-review-groups-navigation` assigns tag navigation to named declarations and preserves file navigation for paths.
- `matchers/compose-navigation` assigns tag navigation to named declarations and preserves file navigation for paths.
- `matchers/github-workflow-navigation` assigns tag navigation to named declarations and preserves file navigation for paths.
- `matchers/gitlab-ci-navigation` assigns tag navigation to named declarations and preserves file navigation for paths.
- `matchers/openapi-link-navigation` assigns tag navigation to named declarations and preserves file navigation for paths.
- `matchers/taskfile-navigation` assigns tag navigation to named declarations and preserves file navigation for paths.

## Impact

Changes affect bundled declarations, dispatch, syntax helpers, navigation history, headless and lazy.nvim fixtures, README and Vim help. The minimum runtime remains Neovim 0.11. External matcher migration and general-purpose URL or symbol detection are outside scope.
