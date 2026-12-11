# Tasks

## 1. Setup and rendering

- [x] 1.1 Replace references with top-level highlight and virtual_text in setup and LuaCATS. Extend decoration tests to cover native style tables, suffix validation, rejected legacy keys and failed reconfiguration preserving prior state.
- [x] 1.2 Apply the supplied style to exact-span extmarks, keep inline suffixes independent and remove sign state. Verify dotted and linked groups via nvim_get_hl and inspect extmarks for highlight-only, suffix-only, combined and disabled setup.
- [x] 1.3 Update README and Vim help with the migration and a dotted underline example. Update lazy-loading and discovery fixtures to exercise the documented setup through filetype loading and immediate typed navigation.

## 2. Verification

- [x] 2.1 Run make format, make lint and make test, including the minimum Neovim 0.11 runtime. Verify setup with both options omitted performs no background discovery.
