# Proposal

## Why

A Tasklets account path in a.yaml identifies the account whose quota a job consumes. Users currently have to find that account manually to inspect its limits.

## What Changes

- Open the selected Tasklets account in Arcanum with `gx` on a literal absolute `tasklet.account_name` value at any depth, including shared runtime definitions.
- Preserve ordinary dispatch for unrelated fields and unsupported names.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matchers/ayaml-web-navigation` gains direct navigation to Tasklets accounts by name.

## Impact

The change affects the Arcadia ayaml_web matcher, its headless tests, README and Vim help. It requires no new settings, CLI tools or API access.
