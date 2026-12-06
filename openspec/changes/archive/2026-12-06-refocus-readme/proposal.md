# Proposal

## Why

Build files and workflow definitions refer to files and named targets through variables and local conventions. Readers currently encounter extension publishing and migration instructions before seeing how gf.nvim saves them a manual search.

## What Changes

- Open with that everyday problem and a concrete reference-to-destination example.
- Follow installation and first use with a complete built-in matcher index. Generate one row per top-level bundled declaration in `lua/gf/matchers/`, sorted by matcher name, showing its name, filetypes and description.
- Provide separate Make targets to update the index and check its freshness. Limit replacement to the content between `<!-- BEGIN BUILT-IN MATCHERS -->` and `<!-- END BUILT-IN MATCHERS -->`, preserving the markers and surrounding README text.
- Reserve a clearly labeled final subsection for developing custom matchers, with a pointer to Vim help.
- Cut health-report details, upgrade history, and implementation notes from the README. Preserve still-useful reference material in Vim help where needed.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

The change covers README.md, the index generator, Make targets and, where needed to preserve guidance, doc/gf.nvim.txt.
