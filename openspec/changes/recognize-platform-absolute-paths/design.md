## Context

Compose needs a base directory for a relative extends.file. Taskfile resolves each relative include against its declaring file. Both currently reject drive prefixes during scheme filtering.

## Goals / Non-Goals

Support local filesystem references on the host platform. URI references and JSON Pointer syntax stay within their respective formats.

## Decisions

Use vim.fn.isabsolutepath() for host classification, following the CMake matcher precedent. Distinguish drive-absolute syntax from remote URI schemes before the scheme rejection. Preserve format-specific exclusions for interpolation, network forms and directory includes. Apply the distinction only in these filesystem fields.

## Risks / Trade-offs

A POSIX test can miss a Windows drive-handling regression. Run a native Windows fixture using its actual temporary drive and retain POSIX and relative-path cases.
