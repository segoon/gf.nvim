# Proposal

## Why

Following a parent from aisuite.yaml opens a registry preset, where the next gf currently loses AI Suite semantics. Skills and rules can carry the same references in Markdown frontmatter.

## What Changes

- Follow existing AI Suite fields in Arcadia registry preset YAML and in the effective ya.preset mapping of skill and rule sources.
- Include native hook build directories and Skillstore links in discovery and navigation.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matchers/arcadia-config-navigation` gains two source contexts for AI Suite references.

## Impact

The aisuite matcher, headless navigation checks, README matcher table and Vim help need updates.
