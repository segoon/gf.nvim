## MODIFIED Requirements

### Requirement: Configure and inspect gf.nvim

The plugin SHALL export its Lua API and providers under gf, read buffer context from vim.b.gf, and expose its health report via :checkhealth gf. It SHALL provide no compatibility aliases for the old namespace.

#### Scenario: Deferred provider after setup

- **WHEN** a user configures the plugin through require("gf").setup() and runs :checkhealth gf before dispatch
- **THEN** bundled providers appear as Lua callbacks, and any registered deferred module retains its observed load state.

#### Scenario: Buffer configuration

- **WHEN** a named ya.make buffer supplies its source root through vim.b.gf.source_root and the cursor selects a supported ARCADIA_ROOT reference
- **THEN** gf resolves the path using that source root.
