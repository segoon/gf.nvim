## Context

The dispatcher enumerates buffers by full name. Taskfile traverses intermediate includes using pattern-sensitive bufnr(dest).

## Goals / Non-Goals

Keep literal filename lookup consistent across final and intermediate destinations. Preserve matcher-specific cycle handling.

## Decisions

Extract the dispatcher’s exact-name comparison into a generic internal function accepting an absolute path. Use that result before checking readability or loading the target. Preserve the existing realpath cycle check as a separate traversal concern.

## Risks / Trade-offs

Escaping a buffer pattern would duplicate filename semantics. Test a disk file, an unsaved loaded buffer and a missing include with a misleadingly similar buffer.
