# Tasks

## 1. Directory destinations

- [x] 1.1 Add a failing dispatcher test for a plain directory path containing spaces, then extend the readability check and verify a directory handler receives the exact path.
- [x] 1.2 Document plain directory destinations in the matcher result contract in Vim help. Run the existing dispatcher tests for file, missing-path and located destinations.

## 2. Registry source navigation

- [x] 2.1 Add headless gf fixtures for both slash spellings, quoted paths, root override and marker lookup. Verify a directory containing ya.make opens directly and a missing target reports E447 without moving.
- [x] 2.2 Cover nested values, keys, sequence items, expressions, parent traversal, a sibling directory with a similar name and missing root context. Verify the matcher declines and counted fallback remains available.
- [x] 2.3 Implement the annotated registry_sources declaration using YAML selection and shared Arcadia resolution. Run the registry fixtures through ordinary gf dispatch.
- [x] 2.4 Add the matcher to the README and Vim help with a registry entry example. Verify the documented example matches a tested path spelling.

## 3. Integration

- [x] 3.1 Run make format, make lint and make test and verify the full suite passes.
