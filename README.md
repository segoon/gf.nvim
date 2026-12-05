# neogf.nvim

Wraps Normal-mode `gf` with optional custom matchers. If no matcher handles the jump, Neovim runs its built-in `gf` with the original count.
The mapping calls `require("neogf").gf()`. You can also call this function directly or bind it to another key.

## Setup with lazy.nvim

Add this entry to your plugin list:

```lua
{ "segoon/neogf.nvim", opts = {} },
```

## Custom matchers

To customize the same plugin entry, set `opts.matchers` to an ordered list of callbacks. Each matcher can inspect the current buffer and cursor. Return `true` after handling a jump, or `false` or `nil` to try the next matcher.

```lua
{
  "segoon/neogf.nvim",
  opts = {
    matchers = {
      function()
        -- Add a check and jump here.
        return false
      end,
    },
  },
},
```

## ya.make matcher

With Neovim 0.11 or later, enable the matcher in your setup:

```lua
require("neogf").setup({
  matchers = { require("neogf.matchers.ya_make")() },
})
```

Press `gf` anywhere on a reference such as `${ARCADIA_ROOT}/${MODDIR}/config.yaml`.
The matcher finds the nearest ancestor containing `.arcadia.root` from the buffer
path. In a module's own `ya.make`, `${CURDIR}` is the containing directory.
For shared include files, set the buffer filetype to `yamake`.

To supply extra context, pass `{ context = function(filename) ... end }` to
the matcher factory. Return a table of absolute directory paths for that buffer:

| Field | Use |
|---|---|
| `source_root` | Override checkout discovery for `${ARCADIA_ROOT}`. |
| `module_dir` | Identify the owning module, including in shared files. Its path relative to the source root gives `${MODDIR}`. |
| `build_root` | Supply `${ARCADIA_BUILD_ROOT}`. Appending the relative module path gives `${BINDIR}`. |
| `relative_base` | Supply the base for a reference beginning with the relative value `${MODDIR}`. |

Omit unknown fields. Missing context passes control to the next matcher.
A resolved missing file reports E447 and keeps the cursor in place.
