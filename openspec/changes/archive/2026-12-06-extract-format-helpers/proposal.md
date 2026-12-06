# Proposal

## Why

Six bundled matchers use the same JSON and YAML document operations. Their current location under matcher support obscures that shared responsibility, and the schema tree adapter combines JSON Pointer traversal with schema-specific reference handling.

## What Changes

- Move shared document operations to `gf.formats.json_yaml` and delegate YAML scalar decoding to `gf.formats.yaml.scalar`.
- Extract `gf.formats.json_pointer` and move schema reference and anchor handling to `gf.formats.json_schema` submodules.
- Keep the discoverable matcher named `jsonschema_ref` and migrate all internal imports directly.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. Existing navigation and discovery requirements cover the refactor.

## Impact

Compose, GitHub workflow, GitLab CI, OpenAPI link, Taskfile and schema reference code consume the relocated helpers. External code that imports the old private paths directly must update its imports. User configuration and parser dependencies stay compatible.
