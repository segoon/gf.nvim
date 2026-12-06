# Design

## Context

The dispatch context caches one unfiltered syntax result. Make duplicates parser access for shell injections, while CMake and schema-reference callbacks check the returned grammar themselves.

## Goals / Non-Goals

Centralize cursor-range and grammar selection in the context. Providers continue to own decisions about which constructs, paths and references they handle.

## Decisions

- Capture the name when constructing each dispatch context. Use the exact nonempty value returned by `nvim_buf_get_name`, or nil for an unnamed buffer. Basename activation runs during reconciliation, so its earlier lookup cannot supply a fresh dispatch snapshot. Matchers consult the field only when resolution requires a filename. In ya.make, guard filename-derived root and module defaults separately so explicit buffer configuration still works.
- Factor the cursor byte range, range parsing and named-node selection into private Tree-sitter code shared by the context and ya.make. Accept the root parser chosen by the caller and reuse parsed state for repeated context queries. ya.make explicitly acquires the yamake root even with an empty filetype. Its argument query and ancestor checks stay in the provider.
- Validate the selector before parser acquisition. Use Neovim 0.11's nonthrowing parser lookup (`{ error = false }`) in the context, ya.make matcher and schema destination lookup. Preserve their existing buffer and root-language arguments, including the explicit yamake parser for basename activation. Handle a missing parser locally and let errors from parsing, node selection and text extraction propagate.
- Call `vim.uri_to_fname` directly after the schema matcher's existing file URI validation guarantees a scheme. Keep protected calls at boundaries that can throw on expected failures, including extension loading, JSON decoding and process startup.
- Parse the cursor byte range lazily once per dispatch. Record covering language trees from innermost to outermost and select the first accepted grammar. Filtering a single innermost hit would lose Make recipe context. Query the selected tree for a named node with injections ignored so node, text and grammar agree.
- Cache hits and misses per selected tree within the dispatch. This lets a single-name request and an equivalent list reuse a hit and keeps one matcher's miss from hiding another matcher's grammar.
- Delegate capture to the existing helper with the context's saved line and one-based byte column. This preserves its Lua pattern and cursor-boundary behavior.

## Risks / Trade-offs

- A node query can descend back into an injection → exercise host-only and mixed selectors at the same recipe byte.
- Existing custom callbacks can fail on first use after upgrading → document the required argument with a before-and-after example.

## Migration Plan

Ship context changes, bundled caller migrations, tests and user documentation together. Replace zero-argument calls with an explicit grammar selector and remove redundant grammar checks. Callers that branch on the selected grammar can continue reading `hit.lang`. A rollback must restore the context and its callers together.
