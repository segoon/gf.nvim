# neogf.nvim

Call `require("neogf").setup()` to wrap Normal-mode `gf`. With no matchers configured, it runs Neovim's built-in `gf`, including any count.

## Setup with lazy.nvim

Add this entry to your plugin list. lazy.nvim calls `setup()` automatically when you provide `opts`.

```lua
{ "segoon/neogf.nvim", opts = {} },
```

## Custom matchers

Pass an ordered list of callbacks to try custom navigation first. A matcher can inspect the current buffer and cursor. Return `true` after handling the jump, or `false` or `nil` to try the next matcher.

```lua
require("neogf").setup({
  matchers = {
    function()
      -- Add a check and jump here.
      return false
    end,
  },
})
```
