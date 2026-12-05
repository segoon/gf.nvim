# Tasks

## 1. CMake directory references

- [x] 1.1 Register and implement the annotated cmake provider. Test list-file, explicit source and out-of-tree binary roots, quoted paths, multiple spans, unknown variables, unavailable context and E447 on a resolved missing file through public gf.
- [x] 1.2 Add README and indexed help examples showing automatic activation and buffer-local CMake context; verify the examples against the fixtures.

## 2. OpenAPI and JSON Schema references

- [x] 2.1 Register schema_ref and implement structural reference detection and local resource resolution. Test same-file, cross-file JSON/YAML, nested $id, unrelated fields and remote references.
- [x] 2.2 Resolve pointer tokens to exact source positions. Test escaped and percent-encoded keys, zero-based indices, empty pointers, missing files and missing nodes, including unchanged cursor on failure.
- [x] 2.3 Document accepted formats, parser setup and local reference examples in README and help. Run the headless fixtures with both parsers available.

## 3. Make invocation paths

- [x] 3.1 Register and implement makefile navigation. Test an included .mk file with a decoy target beside it, distinct invocation contexts in two buffers, missing context fallthrough and E447 on a known missing target.
- [x] 3.2 Document the invocation directory setting and the -C example in README and help, and exercise the documented setup.

## 4. TypeScript aliases

- [x] 4.1 Register the typescript provider, extract import specifiers and integrate the project-specific compiler resolver. Test two workspaces, inherited tsconfig, ordered substitutions, extension resolution and TSX.
- [x] 4.2 Cover absent compiler/configuration, unmatched aliases and missing targets. Document runtime prerequisites, config selection and an alias example in README and help.

## 5. Verify the bundled registry

- [x] 5.1 Check the real health report and lazy.nvim first-keypress dispatch, explicit buffer activation and counted native fallback. Confirm all four modules stay deferred until reached and legacy matcher order still works.
- [x] 5.2 Update the shipped matcher inventory in AGENTS.md. Verify help tags and run make test, make format, make lint and strict OpenSpec validation.
