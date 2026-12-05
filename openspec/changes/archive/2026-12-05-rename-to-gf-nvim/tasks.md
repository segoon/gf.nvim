# Tasks

## 1. Rename runtime and public references

- [x] 1.1 Rename the Lua entry point, module tree, internal names, buffer variables and diagnostics. Update runtime tests and verify registration, explicit and automatic activation, buffer context and deferred provider loading through require("gf").
- [x] 1.2 Rename the manual, help tags and health references. Update README, contributor instructions, fixtures and the test environment variable. Verify :help gf.nvim, native :help gf, :checkhealth gf and both lazy.nvim first-keypress cases.
- [x] 1.3 Update current specs and active change references, including desc if still pending. Search current runtime, tests, documentation and planning files for stale identifiers and paths, allowing historical rename explanations.

## 2. Rename the GitHub repository

- [x] 2.1 Verify the source repository ID, rename permission and destination availability. Rename the existing repository to segoon/gf.nvim and confirm the same repository ID at the new name.
- [x] 2.2 Update origin's fetch and push URLs to git@github.com:segoon/gf.nvim.git and verify remote HEAD is readable at that address.

## 3. Verify integration

- [x] 3.1 Run make format, make lint, make test and strict OpenSpec validation for affected specs and active changes. Verify documented installation and help references agree with the canonical repository and plugin names.
