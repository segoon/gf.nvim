# Design

## Context

The dispatcher currently treats any truthy result as handled. Built-in providers perform their own opens. The schema adapter returns a zero-based byte column and distinguishes an unresolved pointer from an unrecognized reference.

## Goals / Non-Goals

Centralize navigation and reusable string operations. A filetype author chooses quoting, comment handling, variable sources and resolution. Neither helper reads editor state or expands environment variables implicitly.

## Decisions

- Snapshot the invoking line and cursor once per dispatch. Convert byte columns at Neovim API boundaries. A file result can omit coordinates, supply line alone (first column), or supply line and col together. Reject col alone, mixed destinations, unexpected fields and old boolean/nil returns with a diagnostic naming the matcher.
- Reuse the existing literal-file opening behavior, including loaded buffers and missing-file handling. Use vim.ui.open for URLs and surface launch failures. Tests substitute an opener to avoid launching desktop applications.
- A recognized reference can fail during resolution before it yields a destination. Preserve terminal matcher errors through the existing exception path. An unresolved JSON Pointer must identify the pointer, stop dispatch and leave the origin untouched. This requires no extra result variant.
- capture_at scans non-overlapping Lua-pattern matches and returns their single string capture when the cursor is in the full match (including delimiters). expand uses a replacement callback so percent signs in replacement values are literal. A nil lookup declines the entire expansion. Replacement values are not scanned recursively.

### Cursor syntax

`ctx:parse_treesitter() -> { node = TSNode, text = string, lang = string } | nil`

Use the invoking buffer and captured byte position. Select the smallest named node covering that byte in the innermost applicable language tree. Return the native node, its exact source text and its grammar name. Matchers can use native node traversal to interpret the result.

Defer all gf-initiated Tree-sitter loading, parser lookup and parsing until the method is called. Cache the hit or miss on the dispatch context, shared by matchers for that keypress. A new dispatch can retry after edits or parser installation. An unavailable parser or missing node returns a single nil silently.

## Example

Register myplugin.x_variables for filetype X with a description, using the existing register_matcher API. Its module can return this function:

```lua
local matcher = require("gf.matcher")

return function(ctx)
  local token = matcher.capture_at(ctx.line_content, ctx.col, '"([^"]+)"')
  if not token then return {} end

  local dirs = vim.b[ctx.bufnr].x_dirs or {}
  local path = matcher.expand(token, "%${([%w_]+)}", function(name)
    return dirs[name]
  end)
  if not path then return {} end
  return { path = path }
end
```

With SRC, GEN and ARCH supplied by the buffer, selecting the second path in
`include "${SRC}/one.h" "${GEN}/${ARCH}/two.h"` expands GEN and ARCH.

## Risks / Trade-offs

- Existing custom callbacks need migration. Document effective replacements for false/nil and for callbacks that open files directly.
- A general capture helper cannot interpret every filetype. Structural providers can continue to use an AST; simple matchers can share expansion alone.
