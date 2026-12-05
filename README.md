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
