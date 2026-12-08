# Tasks

## 1. Implementation and verification

- [x] 1.1 Add mapped-gf Taskfile regressions with quoted bracketed filenames, a similarly named loaded buffer, an unsaved literal include and a missing literal target. Assert destination or diagnostic and cursor position.
- [x] 1.2 Extract exact absolute-name buffer lookup from lua/gf/navigation.lua and reuse it in namespace traversal in lua/gf/matchers/taskfile.lua. Preserve disk loading and cycle detection.
- [x] 1.3 Run Taskfile and navigation tests, make format, make lint and make test.
