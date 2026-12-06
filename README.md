# gf.nvim

Follow project-specific references with Normal-mode `gf` on Neovim 0.11+.
If all eligible matchers decline, Neovim runs native `gf` with the original count.

## Setup

With lazy.nvim, load and follow the reference on the first keypress:

```lua
{ "segoon/gf.nvim", keys = { "gf" }, opts = {} }
```

For direct setup, call `require("gf").setup()`. The bundled `ya_make` matcher
activates in files named `ya.make` and buffers with filetype `yamake`.
Try `gf` anywhere on `${ARCADIA_ROOT}/${MODDIR}/config.yaml`. The plugin finds
the checkout from the buffer's nearest ancestor containing `.arcadia.root`.
Supply extra context per buffer, e.g. `vim.b.gf = { build_root = "/tmp/build" }`.

## Publish a matcher

Place a declaration under any visible runtime root. This matcher follows one
absolute path per line:

```lua
-- lua/gf/matchers/company.paths.lua
return {
  desc = "Follow company build paths",
  filetypes = { "companybuild" },
  match = function(ctx) return { path = ctx.line_content } end,
}
```

The filename supplies the matcher name, including any dots. Extensions may
also set `match = "company.paths"` and return a callback from
`lua/company/paths.lua`. Dispatch loads that module when it reaches the matcher.

To migrate an extension, move gf/matchers/company.paths.lua to
lua/gf/matchers/company.paths.lua. Its match module can stay in place.

A declaration can also select its matcher by exact filename. For example,
the bundled ya.make declaration sets basenames = { ["ya.make"] = "yamake" }.
This activates that matcher when the session enables the buffer filetype,
the declared alias, or all filetypes. Other yamake matchers still use their
own activation rules.

Adding, removing or reordering runtime roots updates the registry and
reconciles open buffers automatically. Roots are searched in runtime order,
then filenames alphabetically. The first valid declaration wins; an explicit
`register_matcher()` takes precedence. Invalid declarations report the file
and cause. See `:help gf.nvim-discovery` for refresh timing.

## Register and activate matchers

```lua
local gf = require("gf")
gf.register_matcher({
  name = "company.paths",
  desc = "Follow company build paths",
  filetypes = { "companybuild" },
  match = "company.paths", -- Lua module returning function(ctx)
})
-- A scratch buffer can use the same matcher without changing its filetype.
gf.enable_matcher({ name = "company.paths", buffer = 0 })
-- Or select all matchers for a filetype, including later registrations.
gf.enable_matcher({ filetype = "yamake", buffer = 0 })
gf.disable_matcher({ filetype = "yamake", buffer = 0 })
```

A callback receives the cursor context and returns a destination table. See
`:help gf.nvim-matcher-api` for the callback contract.
Registration works before or after setup. To restrict automatic activation,
pass `filetypes = { "yamake", "companybuild" }` to setup. Explicit selections
apply only to the selected buffer. See `:help gf.nvim-matchers` for precedence
and mapping ownership.

## Migrating an existing setup

Move each callback from an old `setup({ matchers = ... })` list into a named
`register_matcher()` declaration with a description and applicable filetypes.
Use `setup({ filetypes = {} })` to enable matchers only by explicit selection.
For ya.make directory overrides, set `vim.b.gf` in the relevant buffer.

## Inspect configuration

Run `:checkhealth gf` to see registered providers, the session filetype scope,
and loaded buffers with active matchers. A typical report looks like this:

```text
Registered matchers:
  • ya_make  filetype: yamake  Lua callback

Filetypes:
  • *

Buffers:
  • 7: yamake
```

A row such as `9: companybuild, name=company.paths` includes a matcher explicitly
enabled by name. Inspecting the report leaves deferred modules unloaded.

## Bundled navigation

After `setup()`, the following matchers activate by filetype. Build directory
settings are absolute paths and apply to the current buffer.

| Filetype | Reference under the cursor | Resolution |
|---|---|---|
| `cmake` | `${CMAKE_CURRENT_LIST_DIR}/helper file` inside quotes | Open the file beside the current CMake file. This file-relative rule applies to all eight directory variables listed below. |
| `cmake` | `${CMAKE_ROOT}/Modules/FindZLIB.cmake` | Open the module under the resource directory of the `cmake` executable on PATH. |
| `make` | `$(CURDIR)/mk/rules.mk` | Open the file relative to the containing Makefile or .mk file. |
| `json`, `yaml` | `"$ref": "./models.yaml#/items/0"` | Open the first item. Local references support nested schema `$id`, percent escapes and JSON Pointer escapes. |
| `yaml` | GitHub Actions `needs: [lint, build]` or a job-level local `uses` | Jump to a job key or open a reusable workflow from the repository root. |
| `yaml` | Docker Compose `depends_on` and `extends` | Jump to a service in this file or an explicitly named base-relative file. |
| `yaml` | Taskfile `deps`, `task: docs:build`, and literal includes | Open the local task or follow the declared namespace to its task file. |
| `yaml` | GitLab CI `extends` or `!reference [.base, variables, MODE]` | Jump to the job or selected key in this document. |
| `json`, `yaml` | OpenAPI 3.x Link Object `operationId` | Find its unique operation declaration under `paths`. |
| `json`, `yaml` | JSON Schema `$ref: 'models.json#pet'` | Select the subschema declaring the static anchor in the addressed resource. |
| `json`, `yaml` | AsyncAPI 2.x and 3.x local `$ref` | Open the referenced document or JSON Pointer target. |

CMake navigation requires the `cmake` Tree-sitter parser. For CMake paths, `gf` uses the current file’s parent for `CMAKE_CURRENT_LIST_DIR`,
`CMAKE_CURRENT_FUNCTION_LIST_DIR`, `CMAKE_CURRENT_SOURCE_DIR`, `CMAKE_CURRENT_BINARY_DIR`,
`CMAKE_SOURCE_DIR`, `CMAKE_BINARY_DIR`, `PROJECT_SOURCE_DIR`, and `PROJECT_BINARY_DIR`.
This navigation heuristic also applies inside functions and macros and in out-of-tree builds.
Remove the obsolete `cmake_list_dir`, `cmake_source_dir`, and `cmake_binary_dir` buffer settings.
Selecting a `CMAKE_ROOT` reference triggers an on-demand lookup. Successful lookups are
cached per executable path. If the lookup is unavailable, the matcher declines silently.

With the `make` Tree-sitter parser installed, Make navigation recognizes
`$(CURDIR)/…` in includes, prerequisites, assignment values and recipe commands.
Remove the obsolete `make_curdir` setting. Both build matchers silently decline
when their parser is unavailable.

Install the optional JSON and YAML Tree-sitter parsers for the formats you
navigate. A JSON reference into YAML needs both. If a parser is missing,
the matcher silently declines. For explicit selection, rename `schema_ref`
to `jsonschema_ref`.

For TypeScript import aliases, use LSP go-to-definition or register a custom matcher.
The full headless suite uses the cmake, make, JSON and YAML grammars and lazy.nvim.

## Inspect registered matchers

Every registration and replacement requires a nonblank `desc` string. Add it to existing custom registrations when upgrading.

`gf.matchers()` returns a snapshot keyed by name. Each entry contains
`desc`, normalized `filetypes`, and the original `match` callback or module name.
Querying preserves lazy loading. To inspect an explicitly activated matcher:

```lua
local gf = require("gf")
gf.enable_matcher({ name = "jsonschema_ref", buffer = 0 })
local entry = gf.matchers({ buffer = 0, filetypes = { "yaml" } }).jsonschema_ref
print(entry.desc)
```

A filetype list matches any listed type and includes wildcard providers. A
buffer filter selects active providers. Together the filters select their
intersection. See `:help gf.nvim-registry`.

## Write a matcher

A callback receives `bufnr`, `winid`, `count`, one-based `line` and byte
`col`, and `line_content` without its newline. Return `{}` to decline,
`{ path = path }` to open a file, or `{ url = url }` to use Neovim's URL
opener. File results can specify a line and optional byte column, also
one-based. To migrate a callback, replace boolean or nil returns with
these tables and let the dispatcher perform the jump.

The context also includes `ctx.filename`, the buffer name at dispatch start, or
`nil` for an unnamed buffer. Use `ctx.filename and vim.fs.dirname(ctx.filename)`
when resolving a path beside the source file.

For deferred positioning, return `{ path = path, locate = callback }`.
Core loads or reuses the destination buffer and calls `callback(bufnr)` while
the source window is still active. Return `{ line = line, col = col }` with
one-based coordinates, `{}` to decline, or `{ error = message }` to report
a handled error. A missing file reports E447 before the callback runs.
Combining `locate` with either top-level coordinate is invalid.

For filetype X, register the following module as the matcher. With
`vim.b.x_dirs = { GEN = "/build", ARCH = "debug" }`, placing the cursor
in the second path of `include "${SRC}/one.h" "${GEN}/${ARCH}/two.h"`
opens `/build/debug/two.h`.

```lua
local matcher = require("gf.matcher")

return function(ctx)
  local token = ctx:capture('"([^"]+)"')
  if not token then return {} end

  local dirs = vim.b[ctx.bufnr].x_dirs or {}
  local path = matcher.expand(token, "%${([%w_]+)}", function(name)
    return dirs[name]
  end)
  if not path then return {} end
  return { path = path }
end
```

A syntax-aware callback can open a URL inside a Lua string:

```lua
local hit = ctx:parse_treesitter({ lang = "lua" })
if hit and hit.node:type() == "string_content"
    and hit.text:match("^https?://") then
  return { url = hit.text }
end
return {}
```

To migrate a zero-argument call, pass the grammar your matcher handles.
For several grammars, use `ctx:parse_treesitter({ lang = { "json", "yaml" } })`.
The innermost matching grammar wins regardless of list order. A host grammar
can match inside an injection. The method returns nil for a missing parser,
grammar or node. Omitting `lang` raises an argument error. Results are shared
within a dispatch, and text-only matchers incur no parser lookup.
