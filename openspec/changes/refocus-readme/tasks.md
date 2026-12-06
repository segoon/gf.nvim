# Tasks

## 1. Introduce everyday navigation

- [x] 1.1 Write an opening that explains the manual lookup a user can avoid. Verify the first paragraph identifies a reference, its destination and the keypress.
- [x] 1.2 Present the Neovim minimum, lazy.nvim and direct setup, and native counted fallback. Check the snippets against the existing setup and lazy-loading documentation.
- [x] 1.3 Add a Built-in matchers section after setup with a single ordered pair of standalone HTML comments, `<!-- BEGIN BUILT-IN MATCHERS -->` and `<!-- END BUILT-IN MATCHERS -->`. Keep the introduction, first-jump example and relevant parser guidance outside the generated block. Check parser guidance against Vim help.
- [x] 1.4 Add `make readme-index` to replace the block contents with a table generated from this repository's top-level bundled declarations. Include name, filetypes and description, sorted by matcher name. Verify that adding or removing a declaration changes the corresponding row, surrounding bytes are preserved, and a second run produces no diff.
- [x] 1.5 Add a read-only `make check-readme-index` target and invoke it from `make lint`. Verify it passes on fresh output and fails on stale output without modifying the README. Check that both targets reject missing, duplicated or reversed markers before writing.

## 2. Separate extension development and trim reference material

- [x] 2.1 Place matcher development in a dedicated final subsection with a brief description and a working link to the authoring reference. Verify a reader can complete setup and try a jump before encountering extension APIs.
- [x] 2.2 Remove health-report details, migration history and implementation notes from the README. Compare removed guidance with Vim help and preserve still-applicable details there when needed. Check all documentation links and help tags.
