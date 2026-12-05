# Tasks

## 1. Select the reference

- [x] 1.1 Add an opt-in ya.make callback and cursor-span selection. Check two quoted references, cursor positions across a compound reference, and identical text outside a ya.make buffer in headless Neovim.

## 2. Resolve directory variables

- [x] 2.1 Verify a reliable checkout marker in representative worktrees and implement buffer-relative discovery with configurable context. Exercise two worktrees in one session with a fixed working directory.
- [x] 2.2 Implement substitution for all five variables and verify the equivalent source and build spellings from the spec. Check source navigation with an unknown build root and fallthrough from a shared include with an unknown module.

## 3. Integrate navigation

- [x] 3.1 Open the resolved file or report E447. Check that a missing target leaves the buffer and cursor in place even with a same-named file elsewhere on the search path.
- [x] 3.2 Exercise the public callback and mapped gf in headless Neovim. Verify matcher ordering, opt-in activation, and native counted fallback.
- [x] 3.3 Document setup and context configuration in README.md and exercise the documented setup against a sample module.
