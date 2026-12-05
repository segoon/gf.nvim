# Tasks

## 1. Move declaration discovery

- [x] 1.1 Change the discovery glob and move all five bundled declarations to lua/gf/matchers/. Update discovery and lazy.nvim fixtures, and remove the obsolete top-level gf target from format and lint commands.
- [x] 1.2 Verify the old path alone yields no registration and the new path discovers dotted names before setup. Check that removing and restoring the plugin runtime root removes and restores all five bundled names with implementation modules still deferred.
- [x] 1.3 Update README and indexed Neovim help with the declaration path, implementation path and migration example. Exercise the documented extension through lazy.nvim.

## 2. Isolate bundled provider code

- [x] 2.1 Move all five bundled implementation modules into per-matcher directories under lua/gf/matchers/. Update declaration module paths, direct imports, deferred-loading assertions, and health examples. Verify discovery evaluates only declarations and the first gf loads the intended implementation.
- [x] 2.2 Move the CMake/Make tokenizer and schema/TypeScript scripts under the matcher tree. Update script lookup and exercise all bundled navigation tests from a working directory outside the plugin.
- [x] 2.3 Extract the ya.make filename shortcut into declaration metadata. Test an untyped ya.make buffer, restricted setup scope, explicit replacements, root removal and unrelated providers registered for yamake. Document the declaration field in README and indexed help.
- [x] 2.4 Inspect lua/gf.lua and lua/gf/*.lua for remaining provider-specific branches, grammar and hardcoded adapter paths. Update the contributor architecture notes with the bundled module layout.

## 3. Verify integration

- [x] 3.1 Run format, lint, the full headless suite, help tag checks and strict OpenSpec validation.
