# Proposal

## Why

Named registration and buffer-local activation cover the supported configuration model. The ordered callback list required a separate dispatcher, global mapping and ya.make factory.

## What Changes

- **BREAKING** Remove the setup matchers option, including the empty callback list.
- Remove the legacy global mapping, health mode and gf.matchers.ya_make factory.
- Keep named matcher registration, buffer-local activation, registry inspection and counted native gf fallback.

## Capabilities

### Modified Capabilities

- `matcher-activation` retires the legacy setup requirement.

## Impact

Custom callbacks migrate to register_matcher() with a name, description and match function. For explicit-only activation use setup({ filetypes = {} }). Supply ya.make directory context through vim.b.gf.
