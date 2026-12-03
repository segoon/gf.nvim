# neogf.nvim

Wraps Normal-mode `gf` with optional custom matchers. If no matcher handles the jump, Neovim runs its built-in `gf` with the original count.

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
