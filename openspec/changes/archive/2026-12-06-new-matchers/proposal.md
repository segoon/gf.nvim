# Navigate local workflow and API references

## Why

A job name, service name, or schema anchor under the cursor can identify an exact declaration without containing its filename. These seven formats supply enough context for useful local jumps through the existing matcher API.

## What Changes

- Follow GitHub workflow dependencies and same-repository reusable workflows, Compose service dependencies and explicit service inheritance, Taskfile task calls and literal includes, and GitLab job reuse within one document.
- Follow OpenAPI Link Object operation IDs and JSON Schema static anchors.
- Specify and exercise AsyncAPI local document and JSON Pointer references using the existing pointer resolver.

## Capabilities

### New Capabilities

- `github-workflow-navigation` covers workflow job and reusable workflow references.
- `compose-navigation` covers service dependencies and inheritance.
- `taskfile-navigation` covers local and included task declarations.
- `gitlab-ci-navigation` covers same-document job inheritance and tagged references.
- `openapi-link-navigation` covers links to operations by ID.

### Modified Capabilities

- `schema-reference-navigation` gains static anchor resolution and explicit AsyncAPI pointer coverage.

## Impact

Bundled matcher declarations, internal syntax helpers, headless navigation checks, and user documentation change. Providers use existing registration and deferred positioning. The runtime dependencies are the applicable JSON and YAML Tree-sitter grammars.
