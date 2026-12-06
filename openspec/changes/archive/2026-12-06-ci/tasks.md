# Tasks

## 1. Workflow and lint

- [x] 1.1 Add the Lint and Tests Ubuntu GitHub Actions workflows for pull requests and pushes to master with read-only contents access. Validate their event filters and job definitions with actionlint.
- [x] 1.2 Provision stable Neovim, StyLua and Luacheck for a single lint job. Run make lint on a clean checkout and confirm a stale matcher index causes failure.

## 2. Compatibility tests

- [x] 2.1 Configure individually named 0.11, stable and nightly matrix entries with fail-fast disabled. Verify each prints the intended Neovim version and exposes the same executable to child processes.
- [x] 2.2 Provision Plenary, lazy.nvim, required grammars and the Markdown injection query. Verify the dependency preflight succeeds on a clean runner in each lane and fails if a required grammar cannot load.
- [x] 2.3 Run make test in every lane. Confirm the full suite including lazy-loading and injected syntax checks passes, and that a failing test in any lane yields a failed workflow while sibling lanes finish.

## 3. README badges

- [x] 3.1 Add linked Lint and Tests badges below the README title. Verify the badge URLs use the corresponding workflow filenames and master push filters, and each link opens the matching workflow in segoon/gf.nvim.
