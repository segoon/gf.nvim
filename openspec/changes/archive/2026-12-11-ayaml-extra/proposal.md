# Proposal

## Why

CI configuration already contains the information needed to open the corresponding Arcanum, ABC and YAV pages. Following these references from the editor saves a switch to the web source viewer.

## What Changes

- Follow the root CI key and individual action keys with `gx`.
- Open the ABC team role selected within a reviewer group.
- Open YAV from a single-line secret identifier anywhere in an `a.yaml` value.

## Capabilities

### New Capabilities

- `matchers/ayaml-web-navigation` covers browser destinations derived from an Arcadia configuration.

### Modified Capabilities

## Impact

Adds a bundled YAML link matcher, navigation tests and user documentation. Uses the existing browser dispatch and YAML parser.
