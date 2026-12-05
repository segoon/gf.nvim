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

Place a declaration and its implementation under any visible runtime root,
such as your Neovim config directory or an extension plugin:

```text
lua/gf/matchers/company.paths.lua    declaration
lua/company/paths.lua            implementation
```

```lua
-- lua/gf/matchers/company.paths.lua
return {
  desc = "Follow company build paths",
  filetypes = { "companybuild" },
  match = "company.paths",
}
```

For a filetype whose lines each contain one absolute path, the implementation
can return `function(ctx) return { path = ctx.line_content } end`. The filename
of the declaration supplies the matcher name, including any dots. The module
loads when dispatch reaches it.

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
  • ya_make  filetype: yamake  module: gf.matchers.ya_make.init (deferred)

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
| `cmake` | `${CMAKE_CURRENT_LIST_DIR}/helper file` inside quotes | Directory of the containing list file. Set `cmake_list_dir` for a function or macro called from another list file. |
| `cmake` | `${CMAKE_CURRENT_SOURCE_DIR}/input`, `${CMAKE_CURRENT_BINARY_DIR}/generated.h` | Set `vim.b.gf = { cmake_source_dir = "/src/app", cmake_binary_dir = "/build/app" }`. |
| `make` | `$(CURDIR)/mk/rules.mk` | For `make -C /src/app`, set `vim.b.gf = { make_curdir = "/src/app" }` in the makefile or include buffer. |
| `json`, `yaml` | `"$ref": "./models.yaml#/items/0"` | Open the first item. Local references support nested schema `$id`, percent escapes and JSON Pointer escapes. Requires Node.js and the `yaml` v2 package visible to the plugin's Node process (for example via `NODE_PATH`). |
| `typescript`, `typescriptreact` | `import X from "@app/x"` | Requires Node.js and the importing project's `typescript` package. The nearest ancestor `tsconfig.json` supplies `compilerOptions.paths`, including inherited mappings. Set `vim.b.gf = { typescript_config = "tsconfig.app.json" }` to select another config relative to the importing file. |

For the headless tests, install Node.js, yaml v2, TypeScript and lazy.nvim.
If TypeScript is installed outside Node's package search path, set
`GF_TEST_TYPESCRIPT` to its package directory before running `make test`.

## Inspect registered matchers

Every registration and replacement requires a nonblank `desc` string. Add it to existing custom registrations when upgrading.

`gf.matchers()` returns a snapshot keyed by name. Each entry contains
`desc`, normalized `filetypes`, and the original `match` callback or module name.
Querying preserves lazy loading. To inspect an explicitly activated matcher:

```lua
local gf = require("gf")
gf.enable_matcher({ name = "schema_ref", buffer = 0 })
local entry = gf.matchers({ buffer = 0, filetypes = { "yaml" } }).schema_ref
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

For filetype X, register the following module as the matcher. With
`vim.b.x_dirs = { GEN = "/build", ARCH = "debug" }`, placing the cursor
in the second path of `include "${SRC}/one.h" "${GEN}/${ARCH}/two.h"`
opens `/build/debug/two.h`.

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

A syntax-aware callback can open a URL inside a Lua string:

```lua
local hit = ctx:parse_treesitter()
if hit and hit.lang == "lua" and hit.node:type() == "string_content"
    and hit.text:match("^https?://") then
  return { url = hit.text }
end
return {}
```

`parse_treesitter()` resolves the native node, its source text and grammar
on first use. Calls in one dispatch share the result, including a missing
parser or node (`nil`). Text-only matchers incur no parser lookup.
