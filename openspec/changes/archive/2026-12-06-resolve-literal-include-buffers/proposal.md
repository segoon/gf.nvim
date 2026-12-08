# Proposal

## Why

A qualified Taskfile call can parse the wrong open buffer because bufnr() treats its string argument as a pattern.

## What Changes

- Resolve explicit include filenames literally at every namespace hop and honor loaded unsaved content.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matchers/taskfile-navigation` gains literal include-buffer identity.

## Impact

Taskfile namespace traversal, shared navigation lookup and headless tests.
