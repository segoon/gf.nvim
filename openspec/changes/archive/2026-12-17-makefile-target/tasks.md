# Tasks

## 1. Make prerequisite navigation

- [x] 1.1 Add failing cases in tests/makefile_spec.lua for exact normal and order-only spans, mixed CURDIR references and unsupported syntax. Run the spec and confirm the missing tag candidates.
- [x] 1.2 Add headless key tests for unsaved multi-target rules, duplicates, case sensitivity, .PHONY, file collisions and return with <C-t>. Confirm the jump assertions fail before implementation. Cover counted fallback for missing local definitions, absent parser and unnamed buffers.
- [x] 1.3 Extend discovery in lua/gf/matchers/makefile.lua with LuaCATS-annotated literal prerequisite selection. Verify span tests pass without target lookup and existing CURDIR tests stay green.
- [x] 1.4 Resolve tag candidates against live explicit rule targets in source order. Run the Make spec and verify exact cursor positions, history, fallback and unchanged gf behavior.
- [x] 1.5 Update matcher description, README.md and doc/gf.nvim.txt. Check the documented jump and return example in Neovim and explain local scope, first-match behavior and possible hints on unresolved names.

## 2. Integration

- [x] 2.1 Run make format, make lint and make test. Verify all succeed with the make parser installed and inspect the diff for unrelated edits.
