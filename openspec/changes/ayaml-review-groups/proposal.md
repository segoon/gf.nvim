# Proposal

## Why

An Arcanum review rule names its reviewer groups separately from their declarations. A direct jump makes it easier to inspect who can approve a change.

## What Changes

- Follow reviewer names in single-reviewer and multiple-reviewer rules to explicit local group declarations.

## Capabilities

### New Capabilities

- `matchers/ayaml-review-groups-navigation` covers Arcanum review group navigation.

### Modified Capabilities

## Impact

Adds bundled YAML navigation, headless navigation coverage, and entries in the README and Vim help. Uses the existing YAML Tree-sitter parser and matcher API.
