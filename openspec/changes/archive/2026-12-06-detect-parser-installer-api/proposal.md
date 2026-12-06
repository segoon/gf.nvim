# Proposal

## Why

Automatic installation currently depends on :TSInstallSync. Users with the Lua installer cannot provision a missing grammar on their first gf.

## What Changes

- Select the available installer by capability in install and lazy_install modes and verify the resulting grammar before continuing.

## Capabilities

### New Capabilities

### Modified Capabilities

- `parser-provisioning` covers automatic installer selection and failures.

## Impact

Parser policy, lazy-loading fixtures, README and Vim help.
