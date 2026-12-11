# Design

## Context

Today lua/gf.lua builds a cursor context and asks providers for destinations. Taskfile resolution can load included buffers, and CMake resolution can run an executable. Calling those callbacks during redraw would give scrolling observable side effects.

## Goals / Non-Goals

One source span drives hit testing and rendering. Document syntax may supply evidence from outside the viewport. Destination lookup belongs to keypress handling. Scope is bundled references. Existing eligibility filters, parser policies and format-specific resolution rules continue to apply.

## Decisions

### Matcher interface

`discover(range) -> Reference[]` accepts a plain Lua table with `buf, start_row, start_col, end_row, end_col`. A Reference contains `kind` and `range`. Use Neovim's public range field layout and half-open byte coordinates on 0.11, without relying on experimental constructors. Return complete intersecting spans including tokens that start above the query. In quotes, mark the source spelling of the value. Syntax adapters work on an explicit buffer and never move the user's cursor.

`resolve(ctx, ref) -> gf.Result` uses the existing one-based cursor context and a freshly discovered zero-based reference. Convert coordinates at dispatch boundaries. Share scalar/path traversal helpers across range discovery and lookup. Avoid a separate cursor recognizer because it could accept unmarked references. Preserve existing handled navigation errors, including errors from target locators.

### Bundled classification inventory

| Matcher | File | Tag |
|---|---|---|
| ya.make, CMake, Make | Supported directory-variable paths | |
| Schema references | Local $ref including same-document fragments and anchors | |
| Registry sources | Source file or directory | |
| a.yaml registry | Task ID resolving to registry file | Declared version |
| a.yaml template | Include filename | Named extends fragment |
| a.yaml graph, review groups | | Flow, action, job, stage, reviewer group |
| a.yaml PCI DSS | Config and package manifest | Service ID |
| Compose | Explicit inheritance file | Dependency or inherited service |
| GitHub workflow | Local workflow and action metadata | Job dependency |
| GitLab CI | | Parent job and tagged configuration reference |
| OpenAPI links | | Local operationId |
| Taskfile | Include path | Local and qualified task names |

The current bundled matchers supply local destinations. Exercise the link kind and URL opener with a controlled provider fixture. Ordinary URLs and remote references already declined by a format retain ordinary gx behavior.

### Dispatch and history

Use active provider order at the cursor. First matching kind wins across keys. On the associated key, try candidates of that kind in order until handled. Preserve mapping ownership per key, count and ordinary fallback, including previous applicable user mappings and built-in runtime mappings. Avoid recursive replay through the plugin's own mapping. Save the invoking window, position and tag-stack context before following a tag. Record a successful jump with the correct return position and preserve history on decline, failure or no movement.

### Decoration lifetime

Track discovered intervals (including empty results) by buffer revision and active provider configuration. Union viewport requests across windows, including margins. After edits invalidate the buffer generation and coalesce visible refreshes. Discard outdated work before publishing marks and clean up extmarks and pending work on disable or wipeout. A distant jump requests its destination directly. Waiting only services already requested redraws.

Use a dedicated extmark namespace. Underlines cover exact spans, inline suffixes attach at exclusive ends, and one low-priority sign represents a marked line. Suggested setup surface: `references = true` enables underline, or a table with boolean `underline`, `virtual_text` mapping kinds to strings and `sign` accepting a glyph. Validate before reconciling active buffers.

## Risks / Trade-offs

- False positives can produce a hint followed by fallback. Keep context checks cheap and specific to the provider.
- Full-cache invalidation can repeat work after edits. Refresh visible ranges first and tune the margin using representative buffers.
- Key-triggered plugins cannot draw before loading. Document filetype loading for immediate hints and key-triggered loading for navigation.

## Migration Plan

Ship typed dispatch and bundled classifications together. Update per-format examples and provide all three lazy keys. Users can disable decoration independently. Reverting the release restores the former bundled key assignments.
