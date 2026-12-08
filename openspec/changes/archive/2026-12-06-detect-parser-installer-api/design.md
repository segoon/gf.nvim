## Context

gf.parsers.ensure currently probes the grammar, then invokes a synchronous command. Both installer generations can export the same module name.

## Goals / Non-Goals

Preserve the existing four policies and single-keypress behavior without adding an installer setting.

## Decisions

Probe only after an eligible grammar is missing. Protected-require nvim-treesitter and check its install member is callable. Prefer install({lang}):wait(300000), otherwise probe :TSInstallSync. Protect invocation and wait, inspect the backend outcome, and recheck language.add. Preserve the operation-scoped failure guard and later retries.

## Risks / Trade-offs

A timeout may leave asynchronous work running. Report failure for the current attempt and avoid launching the legacy backend afterward. Use deterministic installer doubles to test timeout and retry behavior without network access.
