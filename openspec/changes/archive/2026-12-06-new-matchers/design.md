# Design

## Context

The bundled jsonschema_ref provider already reads a cursor scalar, resolves local URIs and returns a deferred locator. Its destination parser currently rejects plain-name fragments. Its tree helper recognizes $ref without requiring a document version header. tests/bundled.lua already exercises nested $id, escaped pointers and cross-buffer navigation.

## Goals / Non-Goals

Resolve literal references from the source buffer and explicitly named local files. Dynamic expressions, CI execution, remote registries, Compose merge evaluation, GitLab include expansion, Taskfile aliases and wildcard calls, OpenAPI multi-document operation indexes, and JSON Schema dynamic anchors are outside this change.

## Decisions

- Keep format recognition in bundled declarations under lua/gf/matchers/. Restrict GitHub by workflow directory and GitLab by basename. Identify Compose using standard compose or docker-compose YAML filenames and a services map. Identify Taskfiles by their conventional filenames or a version and tasks mapping for custom filenames. Identify OpenAPI links by root version and structural ancestry. Filename alone cannot distinguish a reference from ordinary example data.
- Reuse syntax operations for decoded scalars, mapping pairs and array entries under matcher support where multiple providers need them. Preserve key and value positions for precise landing. A serialized Lua table loses cursor ranges. Document-wide string searches also lose scope.
- Use the existing path and locate results. Read live destination buffers, including unsaved edits. Missing resolved files use core E447. With a known complete scope, report a missing or ambiguous symbol at the source. When the scope may be incomplete, syntax is unavailable, or syntax belongs to a different format, decline and preserve counted native fallback.
- Resolve GitHub local workflow paths from the ancestor containing .github/workflows. For Compose accept the standard base filename as the standalone base and decline relative cross-file resolution from isolated override files. For Taskfile includes track visited file and remaining task name to terminate cycles, and decline unbounded cyclic namespace resolution. For GitLab use the tag node to distinguish !reference from ordinary YAML sequences.
- Add OpenAPI links as a separate provider so jsonschema_ref keeps its existing field recognition. Within the pointer provider distinguish empty fragments, JSON Pointers and schema static anchors. Walk only schema-bearing positions in the addressed resource for anchors, excluding annotation data and child resources with independent IDs. Use local retrieval and existing resource-base rules. Exercise AsyncAPI Reference Objects through the existing resolver first. [OpenAPI Link Object](https://spec.openapis.org/oas/v3.1.1.html#link-object) · [Schema resources and anchors](https://json-schema.org/understanding-json-schema/structuring) · [AsyncAPI 3 specification](https://www.asyncapi.com/docs/reference/specification/v3.0.0)

## Risks / Trade-offs

- Common YAML names such as jobs and services can collide across formats. Cover false positives with fixtures containing identical text in unrelated positions.
- Split configurations can hide declarations. Restrict results to demonstrable local scope and exercise isolated override and include cases.
- YAML block and flow nodes differ. Test both representations through Normal-mode gf, including quoted names and unsaved buffers.
