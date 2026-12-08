# Proposal

## Why

After following a CI task into its registry entry, users have to locate the source tree manually. The entry already names that location in its top-level `sources` field.

## What Changes

- Follow literal source paths in YAML entries under the checkout's `ci/registry/projects/`, with or without a leading slash.
- Open a directory directly through Neovim's ordinary directory editing behavior.

## Capabilities

### New Capabilities

- `matchers/registry-sources-navigation` covers source lookup from Arcadia CI project registry entries.

### Modified Capabilities

- `matcher-activation` gains directory support for plain path destinations.

## Impact

The change touches a bundled YAML matcher, shared Arcadia path resolution, destination dispatch, navigation tests and user documentation. It uses the existing YAML parser.
