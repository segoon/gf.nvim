# Proposal

## Why

The README gives nvim-treesitter a list of four parsers. When another lazy.nvim spec also supplies a parser list, one list can replace the other and leave the user missing a parser they requested.

## What Changes

- Add `opts_extend = { "ensure_installed" }` to the README’s nvim-treesitter dependency so lazy.nvim combines parser lists across specs.
- In the lazy.nvim example, put each entry of a Lua list or dictionary on its own line whenever the table contains two or more entries.
- Verify that the copyable example works on its own and preserves a user’s additional parsers and unrelated Tree-sitter options.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

The edit is confined to the lazy.nvim setup example in README.md. lazy.nvim handles option resolution when the reader uses the example.
