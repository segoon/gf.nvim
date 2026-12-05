# neogf.nvim

Follow project-specific references with Normal-mode `gf` on Neovim 0.11+.
If all eligible matchers decline, Neovim runs native `gf` with the original count.

## Setup

With lazy.nvim, load and follow the reference on the first keypress:

```lua
{ "segoon/neogf.nvim", keys = { "gf" }, opts = {} }
```

For direct setup, call `require("neogf").setup()`. The bundled `ya_make` matcher
activates in files named `ya.make` and buffers with filetype `yamake`.
Try `gf` anywhere on `${ARCADIA_ROOT}/${MODDIR}/config.yaml`. The plugin finds
the checkout from the buffer's nearest ancestor containing `.arcadia.root`.
Supply extra context per buffer, e.g. `vim.b.neogf = { build_root = "/tmp/build" }`.

## Register and activate matchers

```lua
local neogf = require("neogf")
neogf.register_matcher({
  name = "company.paths",
  filetypes = { "companybuild" },
  match = "company.paths", -- Lua module returning function(ctx)
})
-- A scratch buffer can use the same matcher without changing its filetype.
neogf.enable_matcher({ name = "company.paths", buffer = 0 })
-- Or select all matchers for a filetype, including later registrations.
neogf.enable_matcher({ filetype = "yamake", buffer = 0 })
neogf.disable_matcher({ filetype = "yamake", buffer = 0 })
```

A callback receives `bufnr`, `winid`, and `count`. Return true when handled.
Registration works before or after setup. To restrict automatic activation,
pass `filetypes = { "yamake", "companybuild" }` to setup. Explicit selections
apply only to the selected buffer. See `:help neogf-matchers` for precedence
and mapping ownership.

## Migrating an existing setup

An explicit `opts.matchers` list keeps the original global mapping, callback
order and zero-argument contract. Use `setup({ matchers = {} })` for the
previous empty default. To adopt automatic activation, omit `matchers` and
register custom providers by name. See `:help neogf-ya-make` for context fields.

## Inspect configuration

Run `:checkhealth neogf` to see registered providers, the session filetype scope,
and loaded buffers with active matchers. A typical report looks like this:

```text
Registered matchers:
  • ya_make  filetype: yamake  module: neogf.ya_make (deferred)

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
| `cmake` | `${CMAKE_CURRENT_SOURCE_DIR}/input`, `${CMAKE_CURRENT_BINARY_DIR}/generated.h` | Set `vim.b.neogf = { cmake_source_dir = "/src/app", cmake_binary_dir = "/build/app" }`. |
| `make` | `$(CURDIR)/mk/rules.mk` | For `make -C /src/app`, set `vim.b.neogf = { make_curdir = "/src/app" }` in the makefile or include buffer. |
| `json`, `yaml` | `"$ref": "./models.yaml#/items/0"` | Open the first item. Local references support nested schema `$id`, percent escapes and JSON Pointer escapes. Requires Node.js and the `yaml` v2 package visible to the plugin's Node process (for example via `NODE_PATH`). |
| `typescript`, `typescriptreact` | `import X from "@app/x"` | Requires Node.js and the importing project's `typescript` package. The nearest ancestor `tsconfig.json` supplies `compilerOptions.paths`, including inherited mappings. Set `vim.b.neogf = { typescript_config = "tsconfig.app.json" }` to select another config relative to the importing file. |

For the headless tests, install Node.js, yaml v2, TypeScript and lazy.nvim.
If TypeScript is installed outside Node's package search path, set
`NEOGF_TEST_TYPESCRIPT` to its package directory before running `make test`.
