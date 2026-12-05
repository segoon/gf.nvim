# Design

## Context

The dispatcher stores stable provider names and filetype lists and loads a module only when gf reaches it. Health snapshots use that same registry. Existing headless tests cover activation, mapping ownership, legacy callbacks and lazy.nvim replay.

## Goals / Non-Goals

Implement all four providers as local navigation. Limit expression handling to the documented syntax. Executing build scripts, fetching remote references and resolving arbitrary unconfigured language symbols are outside this change.

## Decisions

- Register module-name providers cmake (cmake), schema_ref (json and yaml), makefile (make) and typescript (typescript and typescriptreact). Keep recognition inside each provider so explicit activation works for custom filetypes. A non-reference under the cursor returns false. Use exact path opens with filename-safe APIs and report resolved missing files before changing the current window.
- For CMake and Make, extract the full reference span, including quoted paths with spaces, and select by cursor byte position. For ordinary CMake list context derive CURRENT_LIST_DIR from the containing list file. For dynamic call contexts require a known effective directory. Accept buffer-local directory overrides in vim.b.neogf for list, source, binary and Make invocation directories. Use CURRENT_SOURCE_DIR and CURRENT_BINARY_DIR only when their respective contexts are available.
- For schema references use a position-aware JSON/YAML syntax tree for both extraction and target location. Use buffer text for already loaded documents so unsaved edits participate. Identify references structurally, walk the applicable schema resource bases, percent-decode the fragment, then decode pointer tokens (~1 before ~0). Match actual keys and zero-based sequence indices. Locate the node before switching windows. A document-only reference opens the document. Report parser prerequisites in help and test both formats with actual parsers.
- For TypeScript, prefer a small on-demand adapter to the project's TypeScript compiler API. Select the config governing the import (allow a per-buffer config path for ambiguous workspaces), parse extended config with the compiler, match paths aliases, and use compiler resolution from the importing filename. Pass paths as arguments or structured data; avoid shell interpolation. Include the project-specific TypeScript package and Node in test fixtures/prerequisites. Their absence affects only this provider and counts as missing context.
- Maintain one ordered provider registry, expose new entries through existing health reporting, and keep project-sensitive resolution local to each invocation or keyed by project. The accepted sources of context and any optional dependencies belong in help alongside examples.

## Risks / Trade-offs

- YAML source positions and nested schema resource IDs can give plausible but incorrect jumps. Test escaped keys, sequences, mixed document formats, resource-local fragments and unchanged origin on failure.
- Neovim's default working directory is often valid for the wrong project. Use conflicting fixtures in separate directories for each resolver.
- Adding registry entries changes health inventory fixtures. Verify the inventory without loading any of the four providers, and exercise an actual first gf via lazy.nvim.
