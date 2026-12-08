# registry-sources-navigation Specification

## Purpose

Follow a project registry entry to its source tree while browsing Arcadia CI configuration.

## Requirements

### Requirement: Follow registry sources

In a YAML config beneath the Arcadia source root's `ci/registry/projects/`, gf SHALL resolve the literal top-level `sources` scalar from that root, accepting an optional leading slash. A directory target SHALL open directly.

#### Scenario: Either path spelling

- **WHEN** the cursor selects `/tools/build` or `tools/build` as the top-level sources value and the checkout contains that directory
- **THEN** gf opens the checkout's `tools/build` directory, including when it contains a `ya.make` file.

#### Scenario: Missing target

- **WHEN** the selected source resolves to an absent path
- **THEN** gf reports E447 with the resolved path and preserves the buffer and cursor.

#### Scenario: Unrecognized context

- **WHEN** the cursor selects the key, a nested sources field, a sequence item, an expression, or a value outside the registry projects subtree, or the Arcadia root cannot be established
- **THEN** the matcher declines silently and normal dispatch continues with the original count.
