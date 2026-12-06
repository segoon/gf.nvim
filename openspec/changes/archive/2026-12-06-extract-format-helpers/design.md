# Design

## Context

Matcher discovery reads top-level declarations under lua/gf/matchers/. The dispatcher accepts a physical path and a locator that runs against the loaded destination buffer before the source window moves.

## Goals / Non-Goals

Give format operations explicit internal names while preserving matcher selection, loading, diagnostics and source positions. Public extension APIs and additional URI schemes are outside this change.

## Decisions

- Keep the shared JSON/YAML node model in gf.formats.json_yaml. Mapping lookup, cursor selection and positions serve callers across both grammars. Isolate folding, quoting, escaping and block indentation in gf.formats.yaml.scalar behind the common scalar entry point.
- Use gf.formats.json_pointer.position(root, pointer, buf) for the empty pointer and slash-prefixed pointers. Its input is already URI-decoded. Apply JSON Pointer token unescaping during traversal and preserve zero-based array lookup.
- Let gf.formats.json_schema.reference read $ref and enclosing $id values, resolve local URIs and classify fragments. Delegate plain-name lookup to gf.formats.json_schema.anchor, which owns schema keywords and resource boundaries.
- Keep URI processing local to reference. A generic URI callback would mix pre-dispatch validation with deferred destination lookup. Reject unsupported URIs and fragment forms before returning a path. Use the existing locator for valid fragments, including errors for unresolved targets.
- Keep the declaration and callback in lua/gf/matchers/jsonschema_ref.lua. Carry the physical buffer and selected resource root separately when a nested $id gives an embedded schema its own logical URI.

## Risks / Trade-offs

- YAML scalar or position drift → exercise quoted, folded and block values through existing navigation fixtures.
- Double decoding → check percent decoding at the URI boundary and tilde escapes at the pointer boundary.
- A logical resource URI could be mistaken for a physical file → verify fragment-only references inside nested resources and cross-file relative references separately.

## Migration Plan

Move each helper with its consumers. Remove obsolete private paths without forwarding modules. The change can be reverted as a unit.
