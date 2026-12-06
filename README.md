# gf.nvim

[![Lint](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml)
[![Tests](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml)

The plugin extends neovim's `gf` (go to file) with custom matchers.
E.g. it follows JSON pointer references (`$ref: "../file.yaml#components/schemas/Type"`)
in OpenAPI files or job references (`needs: [lint]`) in GitHub Actions workflows.
You are free to define your custom matchers and register it for a filetype or
even specific buffer.

## Setup

Use Neovim 0.11+ and install the Tree-sitter parsers for the files you navigate:
`yaml` for workflows, `make` for Makefiles, `cmake` for CMake, and `yamake` for
ya.make. For schema references, install the parser for both the source and the
destination format (`json` or `yaml`).

With lazy.nvim, this spec loads the plugin and follows the reference on the
first keypress:

```lua
{ "segoon/gf.nvim", keys = { "gf" }, opts = {} }
```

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
