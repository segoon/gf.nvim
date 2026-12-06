# Proposal

## Why

The ya.make matcher scans each line for quotes, comments and variable paths. The yamake grammar already identifies macro arguments and distinguishes them from standalone text.

## What Changes

- Select the argument under the cursor with a Tree-sitter query, including quoted paths with spaces and multiple variables.
- **Breaking:** ya.make navigation requires the optional yamake parser. Missing syntax and standalone path lines silently decline. An error elsewhere in the buffer still permits navigation from a valid argument.

## Capabilities

### New Capabilities

### Modified Capabilities

- `ya-make-navigation` uses parsed macro arguments to determine which references are eligible.

## Impact

The ya.make matcher, its fixtures and its documented runtime requirements are affected. Existing variable expansion, destination errors and dispatcher behavior carry over.
