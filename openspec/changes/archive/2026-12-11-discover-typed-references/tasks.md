# Tasks

## 1. Discovery and dispatch

- [x] 1.1 Specify discovery in matcher API tests and Vim help. Add LuaCATS range, reference and callback types, and verify exact UTF-8 byte bounds, multiline intersection and explicit non-current buffers.
- [x] 1.2 Implement typed dispatch and per-key mapping ownership. Exercise each kind with a controlled provider, overlap, decline, handled errors, counts, previous mappings, user overrides and release on reconfiguration.
- [x] 1.3 Record successful tag jumps in the invoking window. Verify same-file and cross-file return with <C-t>, repeated jumps, and intact history after decline, error or no movement.

## 2. Bundled matcher migration

- [x] 2.1 Adapt shared JSON/YAML traversal and existing schema and build-file matchers to discover spans before resolution. Verify existing file navigation, injected syntax, parser policies, local $ref fragments and absence of target lookup or CMake invocation during discovery.
- [x] 2.2 Convert the a.yaml and registry source matchers using the design inventory. Update their specs, help examples and headless tests for named tags, file paths, sibling fields, duplicates and untouched target buffers during discovery.
- [x] 2.3 Convert Taskfile, Compose, OpenAPI, GitLab and GitHub workflow matchers. Update per-format examples and exercise each inventory entry through its key, including loaded targets, missing files and qualified task names.

## 3. Viewports and presentation

- [x] 3.1 Implement opt-in setup and validation with README and help examples. Verify default-off, enabled underline, combined styles, disabling and atomic rejection of invalid options.
- [x] 3.2 Implement revision-aware viewport discovery and lifecycle cleanup. Use instrumented discovery calls to verify margins, empty-range reuse, two splits, distant jumps, edits, configuration changes and no idle expansion.
- [x] 3.3 Render and refresh extmarks. Inspect exact highlights, per-kind UTF-8 inline suffixes, one gutter sign per marked line and cleanup after disable. Verify a keypress before scheduled redraw resolves current text.

## 4. Loading and integration

- [x] 4.1 Document filetype loading and all three lazy keys. Extend tests/lazy.lua and its harness to exercise each first press, counted gf fallback and initial hints with filetype loading.
- [x] 4.2 Run make format, make lint and make test. Check the Neovim 0.11 path and exercise a large buffer with distant viewports to verify work stays bounded by requested coverage.
