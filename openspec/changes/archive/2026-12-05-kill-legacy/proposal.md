# Proposal

## Why

Schema navigation launches Node.js to parse JSON and YAML and locate values by byte position. Neovim can supply those positions through optional Tree-sitter parsers.

## What Changes

- Allow a path result to supply a locate(bufnr) callback. Combining locate with either top-level coordinate is invalid.
- **BREAKING** Rename the bundled matcher from `schema_ref` to `jsonschema_ref`. Explicit name selections and registry lookups must use the new name. Automatic activation still covers JSON and YAML.
- Follow schema references in process using the parsers for the documents involved.
- **BREAKING** If a required parser is unavailable, the schema matcher silently declines. Dispatch continues through the remaining matchers and native counted fallback.
- Remove the Node.js adapter and the yaml npm dependency.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matcher-activation` defines deferred destination lookup and validates conflicting fields.
- `schema-reference-navigation` uses optional JSON and YAML parsers to locate local references and their targets.

## Impact

Affects the schema matcher, its adapter, the subprocess helper in generic navigation, headless tests, README and Neovim help.
