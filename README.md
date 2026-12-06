[![Lint](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml)
[![Tests](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml)

# Extend neovim's `gf`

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
  opts = {
    -- missing_parsers = 'ignore',       -- Fall back silently (default).
    -- missing_parsers = 'hint',         -- Show a hint once per missing grammar per session.
    -- missing_parsers = 'lazy_install', -- Install the needed grammar, then continue the same gf.
    -- missing_parsers = 'install',      -- Install all managed grammars during setup (first gf here).
  },
}
```

Automatic installation covers `cmake`, `json`, `make`, and `yaml`. It waits for
`:TSInstallSync` from a configured nvim-treesitter `master` installation.
An installation failure produces a warning and leaves normal fallback available.
Already installed grammars work independently of the installer.

### Manual setup

1. Install `segoon/gf.nvim` on your runtime path.
2. Add `require("gf").setup()` to your `init.lua`.
3. Install the Tree-sitter grammars for the files you navigate. For example,
   run `:TSInstallSync cmake make json yaml` for CMake, Makefiles, JSON, and YAML.
   Schema references need grammars for both the source and destination formats.
   Install the optional `yamake` grammar separately for ya.make navigation.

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
