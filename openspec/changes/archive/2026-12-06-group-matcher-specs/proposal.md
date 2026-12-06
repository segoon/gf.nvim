# Proposal

## Why

Nine bundled matchers have navigation specs alongside three plugin-wide specs. Grouping the navigation specs gives contributors one directory to browse when adding or comparing matchers.

## What Changes

- Move the nine navigation capability directories under `openspec/specs/matchers/`, preserving their directory names and complete spec text.
- Keep shared capabilities at the spec root and update repository links to the moved files.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. This change only relocates existing specifications.

## Impact

OpenSpec capability IDs for the moved directories gain a `matchers/` prefix. Contributors will use the full nested IDs in CLI lookups and future change deltas. The navigation-spec link in `DISCUSSED_FORMATS.md` needs the same prefix.
