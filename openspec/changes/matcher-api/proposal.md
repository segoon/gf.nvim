# Proposal

## Why

Matcher authors currently read the cursor and line themselves and open files directly. A shared context, destination format and optional text helpers let authors focus on the syntax and variable meanings of their filetype.

## What Changes

- Supply one-based integer line and byte column and the current line text alongside buffer, window and count.
- **BREAKING** Replace boolean/nil matcher returns with a path destination, a URL destination or an empty table to decline. Support line and column on file destinations.
- Publish optional Lua-pattern helpers for selecting a capture under the cursor and expanding caller-defined variables.
- Expose optional cursor syntax via `ctx:parse_treesitter()`, returning `{ node = ..., text = ..., lang = ... }` or `nil`. Acquire the parser only on the first call in a dispatch.

## Capabilities

### Modified Capabilities

- `matcher-activation` defines matcher inputs, results, core navigation and optional authoring helpers.

## Impact

Migrate the dispatcher, all five providers, LuaCATS types, tests and custom matcher documentation. The callback contract applies equally to manual registration and the separately proposed runtime-path discovery.
