# Design

## Context

The dispatcher holds provider declarations in registration order, the configured filetype scope, explicit selectors and the active provider list for each buffer.

## Decisions

- Render three lists through the native health entry point in lua/neogf/health.lua. Example:

```text
neogf

Registered matchers:
  • ya_make        filetype: yamake       module: neogf.ya_make (deferred)
  • company.paths  filetype: companybuild Lua callback

Filetypes:
  • yamake
  • companybuild

Buffers:
  • 7: yamake
  • 9: companybuild, yamake
```

- Build a read-only snapshot beside the dispatcher. Inspect package.loaded for module providers. Represent unrestricted session scope as one literal star. Before setup or in legacy mode, use a short informational label for the inapplicable automatic scope.
- Enumerate loaded buffers with active registered providers in ascending buffer-number order. Derive group labels from applicable automatic and explicit selections, retaining distinct reasons even when dispatch deduplicates a provider. Preserve explicit name selections as name=<matcher>. Omit inactive buffers.
- Use concise empty states. Report generation needs no origin tracking, mapping inspection or execution of provider code.

## Risks / Trade-offs

- A provider can declare several filetypes. A row should show only the groups active in that buffer. Test a provider registered for multiple filetypes and a buffer with overlapping selections.
