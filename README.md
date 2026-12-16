[![Lint](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/lint.yml)
[![Tests](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml/badge.svg?branch=master&event=push)](https://github.com/segoon/gf.nvim/actions/workflows/tests.yml)

# Project reference navigation for Neovim

Use project-specific matchers to follow files with `gf`, named declarations with `<C-]>`, and links with `gx`.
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
  keys = { "gf", "<C-]>", "gx" },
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

Use `gf` on files and schema pointers, `<C-]>` on named declarations, and `gx` on provider-owned links. Return from a tag jump with `<C-t>`. Unhandled keys fall through to their ordinary behavior.

In a Makefile, press `<C-]>` on `test` in `check: build test` to jump to the first exact target definition in the current buffer, including unsaved edits. Press `<C-t>` to return. Tag hints can appear on prerequisites without a local definition. Use `gf` to open files.

In `ya.make`, use `gx` on an individual login in `OWNER(bob)` or `SUBSCRIBER(bob)` to open the Staff profile.

In `a.yaml`, use `gx` on the root `ci` key, an action key or a release key to open the service page, launches or release timeline. Set `vim.b.gf.tenant` for a non-default CI repository. A nested `service` opens ABC. On a review-group role, `gx` opens its ABC team section. A bare `duty` uses the root service, and `devtools:reviewer` opens DevTools review participants.

In `a.yaml`, press `gx` on an absolute `tasklet.account_name` value such as `/root/generic/monium_agent` to open the Tasklets account in Arcanum. This also works in shared runtime definitions.

Numeric `sandbox.container_resource` and `porto_layers` IDs open Sandbox. A single-line YAV secret such as `sec-01cm72hgfzjncwh93xyjx51m2v#password` opens its YAV page at the selected field. Use `gf` on a literal task value such as `common/build.yaml` to open its registry file. Direct `ci.includes` values open included files.

In `ci/registry/**/*.yaml`, use `gf` on `sources`, or `gx` on `maintainers: demo` and `sandbox-task: {name: BUILD}` to open ABC and Sandbox.

Reference hints are off by default. Enable inline symbols for files (🗎), tags (⌖)
and links (↗) with one setting.

```lua
require("gf").setup({ style = { all = { virtual_text = true } } })
```

Each kind inherits its span highlight, suffix text and suffix highlight from all.
A highlight table replaces the whole inherited definition. For example, tags
can show only a suffix while links use the Underlined highlight group.

```lua
require("gf").setup({
  style = {
    all = {
      highlight = { underdotted = true },
      virtual_text = { highlight = { link = "Comment" } },
    },
    file = { virtual_text = { text = " 🗎" } },
    tag = { highlight = false },
    link = { highlight = { link = "Underlined" } },
  },
})
```

Set virtual_text to false to hide a suffix. Custom text is single-line and
includes any desired spacing. Set virtual_text.highlight to false for an
unstyled suffix.

Hints cover visible text plus a small margin. For hints immediately on opening a buffer, use ordinary setup or a lazy.nvim filetype trigger such as `ft = { "yaml", "json" }`.

<!-- BEGIN BUILT-IN MATCHERS -->

| Matcher | Filetypes | Description |
| --- | --- | --- |
| `aisuite` | yaml, markdown, mdc | Follow AI Suite presets, rules, skills and native hooks |
| `ayaml_graph` | yaml | Follow Arcadia CI flow, job and release stage declarations |
| `ayaml_pci_dss` | yaml | Follow Arcadia PCI DSS services, configurations and package manifests |
| `ayaml_registry` | yaml | Follow Arcadia CI tasks to registry files and declared versions |
| `ayaml_review_groups` | yaml | Follow Arcanum reviewers to local group declarations |
| `ayaml_template` | yaml | Follow Arcadia CI includes and extends fragments |
| `ayaml_web` | yaml | Open Arcanum, ABC and YAV pages from a.yaml |
| `cmake` | cmake | Follow CMake directory variables |
| `codegen_module` | yaml | Follow code-generation plugins, build includes and child modules |
| `compose` | yaml | Follow Compose service dependencies and inheritance |
| `csi` | yaml | Open Clownductor projects, databases, aliases and duty services |
| `github_workflow` | yaml | Follow GitHub job dependencies, reusable workflows and local actions |
| `gitlab_ci` | yaml | Follow GitLab CI job inheritance and tagged references |
| `idp` | yaml | Follow IDP property schemas and typed project directory defaults |
| `jsonschema_ref` | json, yaml | Follow local JSON and YAML schema references |
| `makefile` | make | Follow local Make targets and CURDIR paths |
| `openapi_link` | json, yaml | Follow OpenAPI links to local operation IDs |
| `project_templates` | yaml | Follow project template generator and updater directories |
| `recipe_config` | yaml | Follow Compose test recipe source and build inputs |
| `registry_sources` | yaml | Follow Arcadia CI registry sources, maintainers and Sandbox tasks |
| `taskfile` | yaml | Follow Taskfile tasks and local includes |
| `tasklet` | yaml | Follow Tasklet schema paths and service, documentation and support links |
| `ya_make` | yamake | Follow ya.make macro paths and directory variables |

<!-- END BUILT-IN MATCHERS -->

<!-- no extra description for any matchers -->

## Developing a matcher

To follow a reference specific to your project, see `:help gf.nvim-discovery`
for a working matcher declaration and `:help gf.nvim-matcher-api` for the
callback inputs and supported destinations. Both are in the [plugin help](doc/gf.nvim.txt).
