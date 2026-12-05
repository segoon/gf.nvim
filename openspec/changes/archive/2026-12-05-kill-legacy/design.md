# Design

## Context

The schema matcher is the sole caller of the Node.js helper in gf.navigation. Its JavaScript adapter handles both source recognition and destination positioning. The dispatcher already understands an empty result, positioned paths and missing files.

## Goals / Non-Goals

Keep document interpretation inside the schema provider and give the dispatcher a generic callback for deferred positioning. Parser installation remains a user choice.

## Decisions

- Name the declaration `lua/gf/matchers/jsonschema_ref.lua` and place its helpers under `lua/gf/matchers/jsonschema_ref/`. Discovery derives the sole public name from the declaration filename.
- Use the existing cursor syntax context on demand. Walk its ancestors to establish the value belongs to a string-valued $ref and collect enclosing $id values from outermost to innermost. Retain the resource node associated with each base so fragment-only references can start at the correct subschema.
- Keep format-specific traversal under the schema matcher. Read mapping keys, sequence elements and decoded scalar values from JSON and YAML nodes. A plain decoded Lua table loses the source ranges needed for exact jumps. Return the target value's Tree-sitter start row and byte column converted to the dispatcher's one-based coordinates.
- Resolve local URI references before interpreting pointer tokens. Percent-decode the fragment, split it at slashes, then decode ~1 and ~0. Preserve the adapter's local-file restrictions and array index rules.
- The matcher returns { path = path, locate = callback }. Validate the outer result before loading the target. A callback combined with line, col, or both is invalid. Identify the matcher and conflicting fields.
- Core reuses a loaded destination buffer or loads it once without switching the source window. A missing file reports E447 before the callback runs. The callback receives the destination buffer number and captures the pointer and applicable resource root. It can reuse the source tree for same-document targets.
- A callback result of { line = line, col = col } supplies one-based coordinates for the jump. An unavailable parser yields {} and dispatch continues at the source. An unresolved pointer yields { error = message } and core reports it at the source and ends dispatch.

## Risks / Trade-offs

- YAML quoting, escapes and block/flow collection wrappers can change the meaning of raw node text. Exercise decoded keys and values in each form against the existing navigation fixtures.
- A parser can return a tree containing syntax errors. Decline malformed documents before treating a failed lookup as a missing pointer.
- Multibyte text can expose column conversion mistakes. Assert the exact destination byte after a multibyte character.

## Migration

Replace `schema_ref` with `jsonschema_ref` in explicit selectors and registry lookups.

Users who want schema navigation can install the grammars for the formats they use. Document mixed-format references and silent fallback alongside the matcher example.
