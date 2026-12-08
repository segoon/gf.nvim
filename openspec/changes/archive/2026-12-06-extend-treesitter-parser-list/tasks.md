# Tasks

## 1. Extend the documented parser list

- [x] 1.1 Resolve the current README example in a headless lazy.nvim session alongside a second Tree-sitter dependency that supplies `ensure_installed = { "lua" }` and `highlight = { enable = true }`. Confirm that the resolved options omit at least one requested parser.
- [x] 1.2 Add `opts_extend = { "ensure_installed" }` beside `opts` on the README’s Tree-sitter dependency. Repeat the check with the specs declared in both orders. Verify that the resolved options include lua, cmake, json, make and yaml and retain the highlight setting. Resolve the example alone and verify it still requests the original four parsers.
- [x] 1.3 Format the four parser names on separate lines. Check every Lua table in the README’s lazy.nvim example, including nested tables, for one entry per line whenever it has two or more entries.
