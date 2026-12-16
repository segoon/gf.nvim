# Proposal

## Why

In `check: build test`, finding the rule for `test` currently requires searching past other uses of the same name. The existing tag navigation can take users directly to that rule and back.

## What Changes

- Follow literal Make prerequisites with `<C-]>` and return with `<C-t>`.
- Search the current named buffer including unsaved edits. Leave file navigation on `gf` unchanged.
- Expose prerequisite names to optional tag hints.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `matchers/makefile-navigation` gains local prerequisite-to-target jumps.

## Impact

Extend the bundled makefile matcher, its headless tests, README and Vim help. Reuse the existing make parser, mappings and tag stack without new settings or dependencies.
