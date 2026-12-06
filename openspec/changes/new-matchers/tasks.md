# Tasks

## 1. GitHub Actions

- [x] 1.1 Add headless workflow cases to make test. Demonstrate failure first for scalar and list needs and a job-level local uses path from an unrelated working directory.
- [x] 1.2 Implement workflow path recognition and structural job lookup. Verify exact cursor positions, missing-file E447, and silent decline for step-level uses, external calls, and lookalike files. Add a passing example to the plugin help.

## 2. Docker Compose

- [x] 2.1 Write failing tests for short and long depends_on, local extends, and explicit file plus service. Include an override without base context.
- [x] 2.2 Implement the Compose matcher, sharing only syntax operations also used by existing providers. Verify the selected service key in both YAML forms and an unsaved destination. Document base-file rules and exercise the help example.

## 3. Taskfile

- [x] 3.1 Add failing cases for dependencies, calls, shorthand includes and mapping-form includes whose namespace differs from the directory name.
- [x] 3.2 Implement task and namespace lookup. Verify exact local and cross-file destinations, cyclic includes, and template fallback. Document supported include forms with a tested namespaced call.

## 4. GitLab CI

- [x] 4.1 Add failing tests for scalar and list parents and a tagged reference to a nested key, with an untagged sequence as a negative control.
- [x] 4.2 Implement same-document GitLab resolution. Verify hidden-job and nested-key landing, external include fallback, and the same-document examples in the help.

## 5. OpenAPI

- [x] 5.1 Add failing JSON and YAML link cases for inline response links and components.links. Include a duplicate ID and an example payload containing operationId.
- [x] 5.2 Implement Link Object recognition and path operation lookup. Verify the declaration position and unchanged source on ambiguity. Document the same-document scope and exercise the example.

## 6. JSON Schema

- [x] 6.1 Add failing anchor cases for same-document, nested-resource and cross-file resolution, annotation lookalikes, duplicate and missing anchors.
- [x] 6.2 Extend fragment handling for static anchors. Verify resource isolation and rerun the existing pointer, nested $id, unavailable-parser and missing-target checks. Add an anchor example to gf.nvim-schema.

## 7. AsyncAPI

- [x] 7.1 Exercise a 2.x message reference and a 3.x operation channel reference through normal gf in JSON and YAML, including cross-document, file-only, escaped-pointer, missing and remote references.
- [x] 7.2 Address any observed resolver gaps, rerun existing schema tests, and document the verified reference forms and versions in the help with a passing example.

## 8. Integration

- [x] 8.1 Run make format, make lint and make test. Verify discovery, counted native fallback, deferred first-key loading and coexistence of YAML providers. Check README matcher coverage against the seven documented formats.
