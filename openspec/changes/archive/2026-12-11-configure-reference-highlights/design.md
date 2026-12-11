# Design

## Context

The renderer already applies GfReference to exact spans and GfReferenceHint to inline suffixes. Setup currently defines the span group with a fixed underline and default=true, and maintains separate per-line sign state.

## Goals / Non-Goals

Expose native Neovim styling through setup and allow suffix-only rendering. Discovery ranges, cache invalidation and key dispatch retain their existing contracts.

## Decisions

- Annotate the optional setup field as `vim.api.keyset.highlight`. Pass the provided table to `nvim_set_hl(0, "GfReference", style)`. Preserve Neovim semantics for fields such as `link` and `default`. Forcing default=true would prevent a later explicit setup call from changing the style.
- Use omission to disable highlighting. An explicitly empty highlight table has Neovim's empty-definition semantics. A boolean is outside the highlight type. Move the existing virtual_text kind map to setup, preserving its single-line validation and false/off behavior.
- Validate setup keys, suffixes and other setup options before publishing style or decoration changes. Delegate native style validation to Neovim and surface its error against the highlight option. Stage the definition before changing live state if a later setup step can fail.
- Retain the GfReferenceHint group for suffixes. Delete sign validation, per-line sign bookkeeping and sign extmarks. On reconfiguration clear old extmarks and redraw active modes using the existing viewport lifecycle.

## Risks / Trade-offs

- Terminal support for underline variants varies. Test group attributes and extmark bounds through Neovim APIs.
- The previous capability is still pending sync. Its discovery and navigation work can be reviewed independently. Apply its spec delta before archiving this change.

## Migration Plan

Replace `references = true` with `highlight = { underline = true }`. Move `references.virtual_text` to `virtual_text` and remove sign settings. Document independent and combined examples in the README and Vim help.
