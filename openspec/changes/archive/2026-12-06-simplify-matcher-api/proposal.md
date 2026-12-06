# Proposal

## Why

Matcher authors repeat grammar checks and cursor coordinates. Make also needs to recover its host node when a shell grammar covers the cursor inside a recipe.

## What Changes

- **BREAKING** Require `ctx:parse_treesitter({ lang = ... })` immediately. Accept one grammar name or a list and return the innermost matching grammar at the cursor.
- Let unexpected syntax lookup errors reach the caller. Missing parsers still yield a silent decline. Remove redundant protected calls in bundled matchers.
- Expose the invoking buffer name as `ctx.filename` and use it in all four bundled matchers.
- Share cursor-range parsing and named-node lookup with the ya.make matcher, including when basename activation supplies its grammar.
- Expose `ctx:capture(pattern)` for the common case of selecting a capture on the invoking line.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matcher-activation` owns the matcher context, cursor syntax lookup and capture helpers.

## Impact

Migrate bundled Tree-sitter matchers, third-party examples, LuaCATS annotations and headless tests. Publish the migration in the README and Vim help.
