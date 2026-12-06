# Tasks

## 1. Group matcher specifications

- [x] 1.1 Move the cmake, compose, github-workflow, gitlab-ci, makefile, openapi-link, schema-reference, taskfile, and ya-make navigation directories under `openspec/specs/matchers/`. Keep the full `-navigation` names and compare each spec with its pre-move contents.
- [x] 1.2 Update the schema-reference link in `DISCUSSED_FORMATS.md` and verify its target exists. Search live documentation and active change deltas for other references to the old paths and update any found.
- [x] 1.3 Run `openspec list --specs` and confirm all nine nested IDs and all three shared root IDs appear exactly once. Run `openspec validate --all --strict` to validate the migrated catalog.
