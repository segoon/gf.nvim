# Design

## Context

OpenSpec identifies each capability by its directory relative to `openspec/specs/`. Moving a directory therefore changes the ID used for lookup and for targeting future deltas.

## Goals / Non-Goals

Preserve each specification byte for byte. The migration concerns the live catalog and its current references. Archived changes retain their historical paths.

## Decisions

Use `matchers/<existing-directory>/spec.md` for capabilities describing navigation by an individual bundled matcher. Retaining leaf names makes each move traceable. Shortening the names would introduce a second naming change. Keep `matcher-activation`, `health-reporting`, and `plugin-identity` at the root because each applies across matchers.

## Risks / Trade-offs

A stale delta targeting a flat ID could recreate a duplicate capability on archive. Check active changes for affected delta paths before moving the specs. External links to flat paths will need the new prefix.

## Migration Plan

Move the nine directories and update live links in one change. Verify the catalog using the CLI and compare file contents with the pre-move versions. Reverting the moves and link updates together restores the old IDs.
