# gf.nvim

## Project goals

Extend Normal-mode `gf` so users can follow project-specific file references under the cursor.

## Quick Reference

**Language:** Lua. Neovim plugin. Minimum Neovim: 0.11.

**Conventions**
- stylua
- luacheck
- luacats annotations (**MANDATORY**)
- make test + make format + make lint

## Architecture

- Keep dispatch in `lua/gf.lua`. Filetype-specific matchers recognize references, resolve them in the current buffer's context, and return destinations for the dispatcher to open. Register providers by name and filetype. Reconcile buffer-local gf mappings after configuration changes. If all decline, run native `gf` with the original count.
- Support lazy.nvim for both ordinary setup and deferred loading. With key-triggered loading, the first `gf` must load the plugin and follow the reference in one keypress. Exercise handled and counted fallback cases with tests/lazy.lua. See the [README](README.md) for the documented setup.
- Keep filetype-specific code under `lua/gf/matchers/`. Place Arcadia-only declarations in `lua/gf/matchers/arcadia/`. Discovery reads declarations directly in either directory. Define the bundled callback directly in its declaration. Keep matcher-specific adapters in a matching subdirectory. Put document-format helpers under `lua/gf/formats/`, including shared JSON and YAML operations in `json_yaml.lua` and YAML scalar decoding in `yaml/scalar.lua`. Use cursor syntax on demand when it helps recognize references. Keep `lua/gf/*.lua` generic.
- Bundled providers handle ya.make directory variables, CMake directory variables, local OpenAPI/JSON Schema references, and Makefile-relative CURDIR paths. The CMake and Make matchers require their respective Tree-sitter grammars. See `:help gf.nvim` for context and runtime requirements.
- Decline silently when a matcher lacks the context its reference needs. For example, `${BINDIR}/generated.h` needs the module's build output directory. Once a path is fully resolved, a missing file is a handled error: report `E447` with the resolved path and keep the cursor in place. See the [headless navigation checks](tests/ya_make_spec.lua).

## Core documentation

- @README.md - the main user documentation
- doc/ - the vim help file

## Development

- TDD
- DRY, KISS, SOLID
- When fixing a bug, search for similar bugs in the nearby code
- When found a bug, elaborate whether it is possible to redesign the system to make such bugs impossible
- max `*.lua` file size = 600 lines

## User interaction

User experience is the priority.
Handle anything related to user interaction very carefully.
Examples:
- error messages (`vim.notify`, `:checkhealth`)
- documentation
- `setup()` and its validation
- user commands

### Running specs

Run from the repository root with Neovim 0.11 or newer. The suite uses local
plenary.nvim and lazy.nvim checkouts. It looks in the Neovim data directory
under `lazy/plenary.nvim` and `lazy/lazy.nvim`. Set `PLENARY_NVIM_PATH` or
`LAZY_NVIM_PATH` to use another checkout. Install the cmake, make,
json and yaml Tree-sitter parsers on the headless Neovim runtime path. The
syntax tests also use Lua, Markdown and Markdown's Lua injection query.
Install the optional yamake parser to run parser-dependent ya.make cases.
Install the bash parser to exercise injected Make recipes. The CMake fixture
builds a small executable using `cc` on POSIX or `gcc` on Windows.

CI provisions missing grammars from `scripts/ci-parsers.tsv` with
`nvim -u NONE -i NONE -l scripts/ci-parsers.lua`. To run the same suite
without Make, use
`nvim --headless --noplugin -i NONE -u tests/minimal_init.lua -c "luafile tests/run.lua"`.

Run one spec by passing its path to Plenary:

```sh
nvim --headless --noplugin -i NONE -u tests/minimal_init.lua -c "lua require('plenary.busted').run('tests/registry_spec.lua')"
```
Run the full suite with `make test`. Use `make test NVIM=/path/to/nvim` to select the executable for all workers and lazy.nvim fixtures.
