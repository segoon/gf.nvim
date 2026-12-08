[![Lint](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml)
[![Tests](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml)

# Extend neovim's `gf`

The plugin extends neovim's `gf` (go to file) with custom matchers.
E.g. it follows JSON pointer references (`$ref: "../file.yaml#/components/schemas/Type"`)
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

Automatic installation covers `cmake`, `json`, `make`, and `yaml`. gf.nvim uses
the nvim-treesitter Lua installer when available and waits up to five minutes
per grammar. Otherwise it uses the legacy `:TSInstallSync` command.
After installation it checks that the grammar loads. A timeout or failure
produces a warning and leaves normal fallback available.
Already installed grammars work independently of the installer.

### Manual setup

1. Install `segoon/gf.nvim` on your runtime path.
2. Add `require("gf").setup()` to your `init.lua`.
3. Optionally install `cmake`, `make`, `json`, `yaml`, and `yamake` with your parser manager.
4. Profit!

## Built-in matchers

If no matcher handles a reference, the plugin fallbacks to native `gf`.

<!-- BEGIN BUILT-IN MATCHERS -->

| Matcher | Filetypes | Description |
| --- | --- | --- |
| `ayaml_graph` | yaml | Follow Arcadia CI flow, job and release stage declarations |
| `ayaml_pci_dss` | yaml | Follow Arcadia PCI DSS services, configurations and package manifests |
| `ayaml_registry` | yaml | Follow Arcadia CI tasks to registry files and declared versions |
| `ayaml_review_groups` | yaml | Follow Arcanum reviewers to local group declarations |
| `ayaml_template` | yaml | Follow Arcadia CI includes and extends fragments |
| `cmake` | cmake | Follow CMake directory variables |
| `compose` | yaml | Follow Compose service dependencies and inheritance |
| `github_workflow` | yaml | Follow GitHub job dependencies, reusable workflows and local actions |
| `gitlab_ci` | yaml | Follow GitLab CI job inheritance and tagged references |
| `jsonschema_ref` | json, yaml | Follow local JSON and YAML schema references |
| `makefile` | make | Follow CURDIR paths beside the containing Makefile |
| `openapi_link` | json, yaml | Follow OpenAPI links to local operation IDs |
| `taskfile` | yaml | Follow Taskfile tasks and local includes |
| `ya_make` | yamake | Follow ya.make directory variables |

<!-- END BUILT-IN MATCHERS -->

In an `a.yaml` Arcanum review rule, `gf` on `developers` in
`reviewers: {name: developers}` jumps to the matching `name` value under
`arcanum.review.groups`. The same jump works for a reviewer in a list.

In Arcadia CI, `task: common/build` opens `ci/registry/common/build.yaml`.
An `extends` fragment starts at `ci.definitions` in `a.yaml` or at the
template root in `*.a.yaml`. Flow and job references jump within their CI
scope. In a release, a PCI DSS service ID jumps to its declaration in the
local or named configuration. Its `packages` entries open manifests relative
to the Arcadia source root. See `:help gf.nvim-ayaml` for version, diff-action and stage jumps.

## Developing a matcher

To follow a reference specific to your project, see `:help gf.nvim-discovery`
for a working matcher declaration and `:help gf.nvim-matcher-api` for the
callback inputs and supported destinations. Both are in the [plugin help](doc/gf.nvim.txt).
