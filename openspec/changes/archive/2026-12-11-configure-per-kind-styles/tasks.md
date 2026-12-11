# Tasks

## 1. Configure and render styles

- [x] 1.1 Extend the headless decoration specs first. Check exact suffix bytes, extmark ranges and highlight definitions for shared defaults, overrides and disabled effects on mixed-kind lines.
- [x] 1.2 Update setup validation and LuaCATS declarations for the style schema. Test unsupported options and invalid nested fields with existing marks, including a failure in the last kind after earlier valid styles.
- [x] 1.3 Resolve styles at setup and select groups and suffixes by reference kind when rendering. Verify reconfiguration refreshes visible marks and disabling all hints stops background discovery.
- [x] 1.4 Update the README and Vim help with the shared shorthand and a per-kind example. Exercise both examples in headless Neovim.

## 2. Integration checks

- [x] 2.1 Run make format, make lint and make test. Verify the full suite passes, including navigation and lazy loading.
