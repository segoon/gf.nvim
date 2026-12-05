## REMOVED Requirements

### Requirement: Preserve legacy setup

**Reason**: The supported dispatcher uses registered providers and buffer-local mappings. Passing a matchers field to setup() now raises an unknown-option error, including when its value is an empty list.

**Migration**: Register each callback with gf.register_matcher(). Use gf.setup({ filetypes = {} }) for explicit-only activation and gf.enable_matcher() to select providers per buffer. Replace calls to the gf.matchers.ya_make factory with the bundled ya_make registration and supply directory overrides in vim.b.gf.
