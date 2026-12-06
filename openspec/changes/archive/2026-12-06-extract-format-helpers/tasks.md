# Tasks

## 1. Shared document helpers

- [x] 1.1 Move shared operations to gf.formats.json_yaml and migrate all imports. Run the existing JSON/YAML provider specs and confirm a source search finds no imports of gf.matchers.support.tree.
- [x] 1.2 Extract YAML-specific decoding into gf.formats.yaml.scalar with LuaCATS annotations. Exercise quoted escapes, flow folding and block indentation through the common scalar entry point, adding regression coverage for any uncovered branch affected by the move.
- [x] 1.3 Update the module layout guidance in AGENTS.md to identify the format helpers and verify the paths against the implementation.

## 2. Schema references

- [x] 2.1 Extract gf.formats.json_pointer and verify empty pointers, escaped tokens, array indices and unresolved-pointer diagnostics against JSON and YAML fixtures.
- [x] 2.2 Move schema reference and anchor logic into gf.formats.json_schema.reference and gf.formats.json_schema.anchor. Preserve pre-dispatch URI validation and deferred lookup. Run the bundled, anchor and AsyncAPI specs, including nested resource and missing-target cases.
- [x] 2.3 Remove the old schema helper files and verify discovery and explicit activation still expose jsonschema_ref. Check for stale private imports in source and tests.

## 3. Integration

- [x] 3.1 Run make format, make lint and make test, including the lazy-loading fixtures, and verify all checks pass.
