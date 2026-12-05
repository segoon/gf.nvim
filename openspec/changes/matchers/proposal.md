# Proposal

## Why

Four agreed navigation cases still fall through to native gf. A build variable or import alias can refer to a different file in each checkout, and a schema reference can identify a precise location inside a document.

## What Changes

- Bundle lazy providers for CMake directory variables, local OpenAPI and JSON Schema references, GNU Make CURDIR and TypeScript path aliases.
- Use the existing registry, buffer context, explicit activation and counted fallback. Each provider claims only references it understands.
- Document the supported syntax, context and dependencies. Include headless fixtures for successful jumps, missing context and missing targets.

## Capabilities

### New Capabilities

- `cmake-navigation` resolves directory-qualified paths in CMake list files.
- `schema-reference-navigation` follows local JSON Pointer references in JSON and YAML.
- `makefile-navigation` resolves paths relative to Make's invocation directory.
- `typescript-navigation` resolves import aliases in the importing file's project.

### Modified Capabilities

## Impact

Extends the bundled registry and health inventory. Implementation touches provider modules, tests, README, Neovim help and the roadmap status in AGENTS.md.
