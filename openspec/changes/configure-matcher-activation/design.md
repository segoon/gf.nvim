# Design

## Context

The dispatcher currently stores a single list and installs global gf. The existing ya.make factory combines filetype eligibility with expansion. Keep that factory's existing guard for legacy callers and expose its resolution logic to the new activation path.

## Goals / Non-Goals

Separate configuration from enforcement. Keep extension registration independent of setup order. This change covers configuration and existing ya.make behavior. Additional bundled filetypes belong to the matcher roadmap.

## Decisions

Public Lua examples:

```lua
local neogf = require("neogf")
neogf.setup({ filetypes = { "*" } })
neogf.register_matcher({
  name = "company.paths",
  filetypes = { "companybuild" },
  match = "company.paths", -- exports function(ctx)
})
neogf.enable_matcher({ name = "company.paths", buffer = 0 })
neogf.enable_matcher({ filetype = "yamake", buffer = 0 })
neogf.disable_matcher({ filetype = "yamake", buffer = 0 })
```

- Store registrations by stable name with registration order. Store selectors per buffer in activation order. Filetype selectors remain live even when empty. Named selections enable only that provider. Filetype selections include wildcard providers last. Within a filetype, preserve registration order.
- Validate a proposed configuration before publishing it. Reconcile all loaded buffers for registry or setup changes and only the affected buffer for local changes. Keep registrations pending until setup. Hook buffer loads, filetype changes and wipes once. Repeating reconciliation must leave mapping identity and order stable.
- Keep a snapshot of a displaced buffer-local mapping including callback and options. Check ownership before restoration or removal. Release an explicit override when its last explicit activation ends, even if an automatic provider still qualifies. Avoid reclaiming a user's later remap on routine reconciliation.
- Automatically register ya_make for yamake and preserve basename-based recognition for ordinary ya.make files. Explicit selection authorizes reference recognition in additional buffers. Context is still required for expansion.
- Preserve the existing setup path when opts.matchers is supplied. In the new path install only eligible buffer-local mappings. Keep direct gf() usable and use native counted fallback. Document lazy.nvim key-triggered configuration with deferred provider resolution.

## Risks / Trade-offs

- A lazy.nvim trigger can consume the first key or replay it into another mapping. Exercise real first-keypress loading for both matched jumps and native fallback.
- Replacing an existing mapping can lose its callback or flags. Exercise restoration and user remapping with two buffers, including global inheritance.
