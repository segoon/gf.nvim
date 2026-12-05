# Design

## Context

gf.lua currently owns separate provider and order tables. Dispatch requires a module only when it reaches the provider. Registry inspection works before setup. Activation also recognizes a file named ya.make independently of its buffer filetype.

## Goals / Non-Goals

Use one extension format for the bundled matchers, user configuration and third-party plugins. Discovery operates on runtime directories visible to Neovim. Watching edits inside an unchanged directory and reloading implementation modules are outside this change.

## Decisions

- A file such as gf/matchers/company.paths.lua returns the following declaration. Its implementation can live at lua/company/paths.lua in the same plugin.

  ```lua
  return {
    desc = "Follow company build paths",
    filetypes = { "companybuild" },
    match = "company.paths",
  }
  ```

- Enumerate candidates with nvim_get_runtime_file and evaluate declarations by their exact path. Use protected evaluation and shared field validation. Report a bad file once per discovery pass and skip it. Keep the existing callback form for explicit Lua registrations.
- Maintain discovered records separately from explicit registrations; build one ordered view for dispatch, queries and health. Explicit replacements keep the name's slot; explicit-only names retain registration order after discovered names. Use the same winner for all consumers. Guard the ya.make filename shortcut when its provider is absent.
- Start discovery on the first registry consumer, including setup and pre-setup inspection. Observe runtimepath changes independently of setup. Coalesce successive changes, refresh from the final ordered paths, publish the complete view, then reconcile loaded buffers once. Flush pending updates before queries and dispatch. Check paths at startup completion to catch changes made while option events were suppressed.
- A removed name may still have explicit buffer selections. Keep the selector dormant while the provider is absent and reactivate it if the name returns. Explicit registrations continue to supply their own records.

## Risks / Trade-offs

- Loading every implementation to read metadata would defeat lazy loading. The small declaration names a separate module; all five bundled modules keep their current names.
- Refreshing on every keypress would introduce filesystem work on the navigation path. Test that stable-path operations reuse discovery and that real lazy.nvim first-keypress replay still works.
- Two extensions can choose the same implementation module name. Normal Lua module resolution and caching apply; extension authors should use their own module namespace.
