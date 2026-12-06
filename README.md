# gf.nvim

[![Lint](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml)
[![Tests](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml)

The plugin extends neovim's `gf` (go to file) with custom matchers.
E.g. it follows JSON pointer references (`$ref: "../file.yaml#components/schemas/Type"`)
in OpenAPI files or job references (`needs: [lint]`) in GitHub Actions workflows.
You are free to define your custom matchers and register it for a filetype or
even specific buffer.

## Setup

Requires Neovim 0.11+.

### lazy.nvim

Plugin spec for Neovim 0.11:

```lua
return {
  "segoon/gf.nvim",
  keys = { "gf" },
  opts = {},
  dependencies = {
    {
      "nvim-treesitter/nvim-treesitter",
      branch = "master",
      lazy = false,
      build = ":TSUpdate",
      main = "nvim-treesitter.configs",
      opts_extend = { "ensure_installed" },
      opts = {
        ensure_installed = {
          "cmake",
          "json",
          "make",
          "yaml",
        },
      },
    },
  },
}
```

### Manual setup

Install `segoon/gf.nvim` on your runtime path and call `require("gf").setup()`.
Install Tree-sitter parsers for the files you navigate: `cmake` for CMake,
`make` for Makefiles, `yaml` for YAML, and optionally `yamake` for ya.make.
Schema references need parsers for both the source and destination formats
(`json` or `yaml`).

## Built-in matchers

If no matcher handles a reference, native `gf` keeps the count. For example,
`2gf` opens the second match in your search path.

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
