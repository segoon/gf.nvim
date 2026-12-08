# Proposal

## Why

Compose and Taskfile reject Windows drive-qualified local paths as URI schemes.

## What Changes

- Recognize host-absolute local paths in Compose extends.file and Taskfile includes while retaining the base rules for relative paths.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matchers/compose-navigation` covers absolute inheritance files.
- `matchers/taskfile-navigation` covers absolute includes.

## Impact

Two matchers, their headless fixtures and platform verification.
