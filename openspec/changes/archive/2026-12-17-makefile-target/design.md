# Design

## Context

The makefile matcher discovers CURDIR paths and resolves them against the buffer name. The dispatcher selects the first covering kind, handles counted fallback and records successful tag jumps.

## Goals / Non-Goals

Keep Make syntax local to the matcher and share the existing discovery and navigation contracts. Exclude Make evaluation, include traversal, escaped names and persistent indexes.

## Decisions

- Use `gf.candidates.nodes` over the requested range for direct word children of rule prerequisites. The make grammar uses the same node for normal and order-only lists. Syntax distinguishes these from recipes and assignments where line searches could misidentify names.
- Share a literal-word check across source and destination. Reject partial compound words, expansions, escapes, patterns and globs. Keep CURDIR spans exclusively file-kind to avoid competing candidates.
- On tag resolution, read the selected span and traverse rule targets in live tree order. Compare entire words literally, including punctuation. A first match gives predictable behavior for repeated rules without choosing a recipe or evaluating conditions. A prerequisite in `.PHONY: test` can reference `test` but cannot define it.
- Return the current filename and one-based line and byte column, or an empty result on decline. Direct cursor movement would bypass existing history handling.

## Risks / Trade-offs

- File-only prerequisites may display tag hints → document that discovery identifies candidates and lookup happens on activation.
- Linear search on each jump → stop at the first match and avoid stale cached positions after edits.
- Grammar changes may split complex names → test whole-token boundaries and decline uncertain syntax.

## Migration Plan

Ship with the existing matcher. No configuration migration is needed. Reverting the matcher addition restores previous behavior.
