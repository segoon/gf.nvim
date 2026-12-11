# Proposal

## Why

Arcadia CI job identifiers and template fragments require CI-specific lookup rules. Opening their declarations from the cursor saves a registry search or a manual walk through the flow graph.

## What Changes

- Open registry task descriptions and declared task versions.
- Open CI include files and jump to local or imported template fragments.
- Follow flow, dependency, diff-action and unambiguous stage references.

## Capabilities

### New Capabilities

- `matchers/ayaml-core-navigation` covers CI task, template and flow navigation.

### Modified Capabilities

## Impact

Adds bundled YAML navigation, headless navigation coverage, and entries in the README and Vim help. Uses the existing YAML Tree-sitter parser and matcher API.
