# Tasks

## 1. Describe registrations

- [x] 1.1 Test required descriptions on creation and replacement, including atomic rejection of missing, blank and non-string values. Update existing registration fixtures to exercise their original validation cases.
- [x] 1.2 Update registration validation and LuaCATS types, store desc, and describe ya_make, cmake, schema_ref, makefile and typescript.

- [x] 1.3 Document the required field and migration in README and help. Exercise the updated registration example.

## 2. Query the registry

- [x] 2.1 Test the full name-keyed snapshot before setup, callback identity, deferred modules, explicit-only registrations, replacement visibility and isolation of returned records and filetype lists.
- [x] 2.2 Cover filetype unions, wildcard declarations, empty filters, current and specific buffers, explicit activations, filter intersections, legacy dispatch and invalid arguments.
- [x] 2.3 Implement and annotate matchers(opts?) using the existing registry and reconciled buffer state.

- [x] 2.4 Document the return shape and filters in README and indexed help. Exercise the combined-filter example against an explicitly activated buffer.

## 3. Integration checks
- [x] 3.1 Run make format, make lint, make test, verify help tags and validate the change with strict OpenSpec checks.
