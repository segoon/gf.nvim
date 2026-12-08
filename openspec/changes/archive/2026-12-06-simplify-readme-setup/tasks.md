# Tasks

## 1. README setup

- [x] 1.1 State the Neovim 0.11+ minimum once and give lazy.nvim users a single copyable spec under its own heading. Include `"segoon/gf.nvim"`, `keys = { "gf" }`, `opts = {}` and a `dependencies` entry for the parser provider. Verify the provider configuration against its documented API for a Neovim 0.11-compatible version and check first-keypress handling against tests/lazy.lua.
- [x] 1.2 Add a manual setup subsection with `require("gf").setup()` and concise parser guidance. Check that readers can identify the make, cmake, yaml and optional yamake grammars and both source and destination grammars for JSON/YAML references. Verify that any parser named in the lazy.nvim installation list is available from the declared provider.
- [x] 1.3 Move the counted native fallback detail outside Setup. Review the rendered section for two distinct installation paths and ensure the lazy.nvim example needs no paragraph explaining its fields.
