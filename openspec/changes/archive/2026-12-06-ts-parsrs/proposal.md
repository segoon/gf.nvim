# Proposal

## Why

A missing grammar can make a supported reference fall through to native gf. Users need control over whether navigation stays quiet, explains the missing grammar, or installs it automatically.

## What Changes

- Add a missing_parsers setup option accepting ignore (default), hint, lazy_install and install.
- Wait for requested installation to finish so the original navigation can continue.

## Capabilities

### New Capabilities

- `parser-provisioning` governs missing grammar detection, hints and synchronous provisioning.

### Modified Capabilities

## Impact

Affects setup validation, parser acquisition in bundled matchers, lazy-loading fixtures, README and Vim help. Installation modes require an installer.
