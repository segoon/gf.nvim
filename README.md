# gf.nvim

[![Lint](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml)
[![Tests](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml)

Build files and workflows often refer to a target by name or through a variable.
gf.nvim saves you the search. In a GitHub Actions workflow, place the cursor on
`lint` in `needs: [lint, build]` and press `gf` to jump to the `lint` job.

## Setup

Requires Neovim 0.11+.

With lazy.nvim, this spec loads the plugin and follows the reference on the
first keypress:

```lua
{ "segoon/gf.nvim", keys = { "gf" }, opts = {} }
```

Set `opts.missing_parsers` to choose what happens when a Tree-sitter grammar is missing.

| Value | Behavior |
| --- | --- |
| `"ignore"` (default) | Silently use the existing fallback. |
| `"hint"` | Show an installation hint once per missing grammar per session, then use fallback. |
| `"lazy_install"` | Install the grammar when navigation needs it and continue the same keypress. |
| `"install"` | Install missing managed grammars during setup, which the example above triggers on the first `gf`. |

Automatic installation covers `cmake`, `json`, `make`, and `yaml`. It waits for
`:TSInstallSync` from a configured nvim-treesitter `master` installation.
An installation failure produces a warning and leaves normal fallback available.
Already installed grammars work independently of the installer. Install the optional
`yamake` grammar separately for ya.make navigation.

With another installation method, call `require("gf").setup()`. When no matcher
handles the reference, Neovim runs its built-in `gf` with the original count,
so `2gf` still selects the second match in your search path.

## Built-in matchers

<!-- BEGIN BUILT-IN MATCHERS -->

| Matcher | Filetypes | Description |
| --- | --- | --- |
| `cmake` | cmake | Follow CMake directory variables |
| `compose` | yaml | Follow Compose service dependencies and inheritance |
| `github_workflow` | yaml | Follow GitHub workflow dependencies and reusable workflows |
| `gitlab_ci` | yaml | Follow GitLab CI job inheritance and tagged references |
| `jsonschema_ref` | json, yaml | Follow local JSON and YAML schema references |
| `makefile` | make | Follow CURDIR paths beside the containing Makefile |
| `openapi_link` | json, yaml | Follow OpenAPI links to local operation IDs |
| `taskfile` | yaml | Follow Taskfile tasks and local includes |
| `ya_make` | yamake | Follow ya.make directory variables |

<!-- END BUILT-IN MATCHERS -->

## Developing a matcher

To follow a reference specific to your project, see `:help gf.nvim-discovery`
for a working matcher declaration and `:help gf.nvim-matcher-api` for the
callback inputs and supported destinations. Both are in the [plugin help](doc/gf.nvim.txt).
