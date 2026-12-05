# Design

## Context

The dispatcher calls ordered, zero-argument Lua callbacks. A truthy result ends dispatch. A declined match preserves the count for the native fallback.

## Goals / Non-Goals

Keep expansion local to the ya.make matcher. A general build-language evaluator and a shared matcher framework are outside this change.

## Decisions

- Scan path spans on the cursor line using byte offsets, retaining compound variables and quoted boundaries. Native filename extraction can split the variable syntax before expansion.
- Resolve context per buffer and per invocation. Start source-root discovery at the buffer path using a verified checkout marker. Allow buffer-aware configuration to supply checkout, build, or including-module context when needed. A process-wide root can select the wrong worktree.
- In a module's own ya.make, its parent directory supplies CURDIR directly. Compute MODDIR relative to the source root and preserve its relative semantics during substitution. Expand the full expression before choosing a destination. A relative result needs a known base from its use.
- Open the exact resolved file using a filename-safe editor operation. Surface E447 on a missing target and terminate dispatch before another matcher or native search can redirect the jump.

## Risks / Trade-offs

- Shared includes can have several owning modules. Decline module-dependent expressions when the owner is unknown.
- Build outputs may live outside the checkout. Obtain their root from buffer-specific context and resolve source-only references independently.
