# Proposal

## Why

CMake and GNU Make share a single-line scanner despite having different argument and comment syntax. Cursor syntax lets each matcher identify the reference in its own language. Using the containing Makefile as the base also makes included files navigable without invocation metadata.

## What Changes

- **BREAKING** Require the relevant Tree-sitter grammar for a build matcher to handle a reference. Missing syntax silently declines and preserves counted native fallback.
- Recognize CMake references within the selected argument. Preserve the eight file-relative directory variables and the lazy, cached CMAKE_ROOT lookup.
- **BREAKING** Resolve $(CURDIR)/ paths beside the named Makefile or .mk file in includes, prerequisites, assignment values and recipe commands. Remove the make_curdir override.
- Remove build_reference.lua after migrating its two callers.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cmake-navigation` requires CMake syntax before resolution or resource lookup.
- `makefile-navigation` selects literal references in four contexts and uses the containing file’s directory.
- `plugin-identity` updates the buffer-configuration scenario that currently promises the obsolete Make override.

## Impact

Affects the two bundled declarations, shared helper, headless and lazy-loading fixtures, README and indexed help. Parser installation remains optional for plugin setup.
