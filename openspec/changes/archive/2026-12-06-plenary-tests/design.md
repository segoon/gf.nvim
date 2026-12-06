# Design

## Context

The current Makefile isolates scripts by process. Cases within a file can share matcher registrations, mappings, working directories and Tree-sitter stubs. The lazy.nvim fixture relies on starting before gf.nvim has loaded.

## Goals / Non-Goals

Contributors should be able to run one spec or the full suite and identify failures by behavior. Runtime Lua modules and plugin installation instructions are outside this migration.

## Decisions

- Use Plenary's Busted-style harness to discover `*_spec.lua` files. Supply a minimal init to the runner and workers that adds the project and a local Plenary checkout to the runtime path. Support `PLENARY_NVIM_PATH` with the conventional lazy.nvim data directory as a default. A missing checkout should fail early with setup guidance. This avoids downloads during test execution.
- Group related assertions in named cases. Keep dependent steps together when they describe one user interaction. Use per-case fixtures and teardown for mutable state, including restored functions after assertion failures. Keep temporary-file and editor helpers only where they simplify repeated setup.
- Retain `tests/lazy.lua` as a subprocess fixture. A discovered spec runs it once per named mode with the selected Neovim executable and checks the exit code, including captured output on failure. In-process module resets cannot recreate lazy.nvim startup reliably.
- Scope Plenary DSL globals to test files for linting. Keep real key input, filetype parsers, temporary projects, and assertions on destination, cursor, mappings and errors wherever the current tests exercise them.

## Risks / Trade-offs

- Workers may miss parsers or checkouts visible in the parent session → verify runtime paths from a clean headless invocation and preserve the existing lazy.nvim path override.
- Cases may accidentally pass through state left by earlier cases → run each migrated spec independently as well as through the full suite.
- A shell entry point may hide a worker failure → exercise a deliberate failing assertion and verify the exit status and case name.

## Migration Plan

Run the current suite as a baseline, migrate by test area, and switch the Makefile after verifying coverage. Keep the existing entry point throughout so contributors can revert the runner and suite together.
