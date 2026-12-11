# Design

## Context

The decoration renderer receives each reference's kind and byte range. Today it selects one span group for all kinds and looks up suffix strings by kind. Setup also validates options before refreshing visible decorations.

## Goals / Non-Goals

Resolve the effective style once per setup. Keep provider recognition and navigation outside the styling API.

## Decisions

Use the existing public kind names. Accept a native highlight table or false for each highlight field. A virtual_text table enables a suffix, as does true. False disables it. Resolve omitted fields from the shared style, then use the kind's symbol when an enabled suffix lacks text. Treat a custom string literally, including spacing. Empty text yields no suffix mark. Use separate highlight definitions for spans and suffixes so either can link to a colorscheme group. Merging individual native attributes could accidentally combine a group link with explicit attributes.

~~~lua
require("gf").setup({
  style = {
    all = {
      highlight = { underdotted = true },
      virtual_text = { highlight = { link = "Comment" } },
    },
    file = { virtual_text = { text = " 🗎" } },
    tag = { highlight = false },
    link = { highlight = { link = "Underlined" } },
  },
})
~~~

Validate every branch before publishing any visible group or replacing active options. Validate native definitions in a private highlight namespace. On success, render from the resolved per-kind settings, clear stale marks, and reuse the existing viewport refresh. Resolving inheritance inside the renderer would repeat setup work for every reference.

## Risks / Trade-offs

- Font coverage varies. Users can replace each built-in suffix with a single-line string.
- Partial setup could restyle visible marks before a later kind fails validation. Exercise that failure with active marks across multiple kinds.
