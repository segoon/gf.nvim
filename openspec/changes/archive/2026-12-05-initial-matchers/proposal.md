# Proposal

## Why

A developer pressing `gf` on a variable-qualified path in a ya.make file expects the file belonging to that module and checkout. Identical references can name different files in two open worktrees.

## What Changes

- Provide an opt-in ya.make matcher for the five documented directory variables and compound references.
- Use the cursor to select the reference, decline when context is insufficient, and report native-style E447 when a resolved file is missing.

## Capabilities

### New Capabilities

- `ya-make-navigation` covers navigation from ya.make directory-variable references.

### Modified Capabilities

## Impact

Users enable the matcher through the existing ordered callbacks in setup. Implementation includes a Lua matcher, a configuration example, and headless navigation checks.

## Agreed matcher roadmap

All five matchers are opt-in. Across the roadmap, insufficient context means no match and dispatch continues. A fully resolved missing file produces E447 and leaves the cursor in place.

| Order | Matcher | Agreed scope |
|---|---|---|
| 1 | ya.make | Expand the five directory variables, including compound references, in the owning checkout and module. This change plans its implementation. |
| 2 | CMake | Follow directory-valued `${CMAKE_CURRENT_*}` references, starting with `${CMAKE_CURRENT_LIST_DIR}/helpers.cmake`. Resolve each supported variable using its own directory semantics. |
| 3 | OpenAPI / JSON Schema | Follow local `$ref` values with JSON Pointers within and across YAML and JSON files, including pointer escaping and JSON Schema's active base URI. |
| 4 | Makefile | Resolve `$(CURDIR)/some/path` from Make's invocation directory, including references in included makefiles. |
| 5 | TypeScript | Follow aliases such as `@app/lib/x` through the importing file's active TypeScript configuration and module resolution. |
