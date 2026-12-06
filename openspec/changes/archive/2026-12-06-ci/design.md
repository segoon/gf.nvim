# Design

## Context

The Makefile runs StyLua in check mode, Luacheck and a Neovim-based README index check under make lint. Plenary runs the headless suite and launches worker processes. The lazy.nvim fixtures also start fresh editor processes.

## Goals / Non-Goals

Provide a separate result for lint and for each editor version. Branch protection and releases are outside this change.

## Decisions

- Use separate Ubuntu workflows named Lint and Tests in lint.yml and tests.yml. Both run on pull requests and pushes to master with read-only contents access and check out the revision under test.
- Place the two native GitHub Actions badges directly below the README title. Use segoon/gf.nvim workflow badge URLs scoped to master pushes and link each to its corresponding workflow run list. The Tests badge summarizes all three matrix entries.
- Install stable Neovim, StyLua and Luacheck once for the lint job. Run make lint so CI uses the same formatting and index freshness rules as local development.
- Use three independently reported test matrix entries. Resolve 0.11 to a released 0.11 patch, stable to the current stable release and dev to Neovim nightly. Put the selected binary first on PATH for the entire job and print its version. Disable matrix fail-fast and propagate failures from every lane.
- Supply Plenary and lazy.nvim checkouts through PLENARY_NVIM_PATH and LAZY_NVIM_PATH. Install parsers in a runtime directory inherited by child processes. Use the editor's bundled parsers and injection queries where available. Provision missing grammars from compatible, pinned revisions. Cases requiring the optional yamake parser run when it is available and report as pending otherwise.
- Before make test, use the selected editor to load cmake, make, json, yaml, lua, markdown and bash and resolve the Markdown injection query. A missing bash parser can otherwise let the conditional Make recipe check pass without exercising the injection.

## Risks / Trade-offs

Nightly can fail after an upstream change. Independent matrix results show whether the supported releases are affected. Parser ABI compatibility can differ across versions, so check parser loading in each lane.

## Migration Plan

Introduce the workflows and badges through a pull request. Confirm lint and all three version results on its first hosted run. Revert the workflows, badges and CI setup together if needed.
