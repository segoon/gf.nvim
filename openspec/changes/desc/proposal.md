# Proposal

## Why

Users and plugin authors need to discover what each registered matcher follows and which matchers apply to a particular buffer.

## What Changes

- **BREAKING** Require a nonblank `desc` string for each call to `register_matcher()`, including replacement registrations. Describe all five bundled matchers.
- Expose `gf.matchers(opts?)` as a snapshot keyed by matcher name. Optional `filetypes` and `buffer` filters support discovery by declaration and inspection of active registrations.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matcher-activation` gains registration descriptions and a public registry query.

## Impact

Update the Lua API, bundled declarations, LuaCATS types, headless tests, README and Neovim help. Custom providers must supply a description when upgrading.
