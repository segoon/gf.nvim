# neogf.nvim

Extend Normal-mode `gf` so users can follow project-specific file references under the cursor.

## Architecture

- Keep dispatch in `lua/neogf.lua`. Filetype-specific matchers recognize references, resolve them in the current buffer's context, and perform the jump. Register providers by name and filetype. Reconcile buffer-local gf mappings after configuration changes. Preserve explicit legacy callback lists and their order. If all decline, run native `gf` with the original count.
- Support lazy.nvim for both ordinary setup and deferred loading. With key-triggered loading, the first `gf` must load the plugin and follow the reference in one keypress. Exercise handled and counted fallback cases with tests/lazy.lua. See the [README](README.md) for the documented setup.
- The shipped matcher supports five directory variables in `ya.make`. Initial coverage also calls for CMake, OpenAPI/JSON Schema, Makefile, and TypeScript matchers. Those four are planned.
- Decline silently when a matcher lacks the context its reference needs. For example, `${BINDIR}/generated.h` needs the module's build output directory. Once a path is fully resolved, a missing file is a handled error: report `E447` with the resolved path and keep the cursor in place. See the [headless navigation checks](tests/ya_make.lua).

## Custom matchers

Add callbacks to `opts.matchers`. A callback can check the current filetype or read a buffer-local setting before attempting a jump. For example, this adapter enables a project's own matcher for its custom filetype or for individual buffers whose owner sets `vim.b.project_paths = true`:

```lua
local function scoped_matcher(project_matcher)
  return function()
    if vim.bo.filetype == "projectconfig" or vim.b.project_paths == true then
      return project_matcher()
    end
    return false
  end
end
```

Register `scoped_matcher(project_matcher)` at the desired position in the matcher list.

## Repository conventions

- Use ASCII diagrams in interactive chat.
- Write Arcanum issues, comments, and replies in Russian.
- Write PR titles and descriptions in English.
- Never run `ya make --no-locked`.
- Update the Neovim help page (`doc/neogf.txt`) after every change.
