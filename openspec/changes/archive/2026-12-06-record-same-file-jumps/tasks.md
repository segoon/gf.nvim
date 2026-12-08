# Tasks

## 1. Same-file jump history

- [x] 1.1 Add headless tests invoking mapped gf for direct coordinates and a locator. Verify Ctrl-O restores the original byte column and inspect the jumplist for no-op and missing-target cases.
- [x] 1.2 Update lua/gf/navigation.lua to record one native jump at the point a resolved same-file position will move the cursor. Keep fallback and cross-file edit handling on their existing paths.
- [x] 1.3 Run make format, make lint and make test.
