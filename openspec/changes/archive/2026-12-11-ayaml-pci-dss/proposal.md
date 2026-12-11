# Proposal

## Why

A release can name a PCI DSS service in another configuration. Finding its package manifest currently requires looking up the config, service ID and repository path by hand.

## What Changes

- Follow local and external PCI DSS service IDs.
- Open external service configurations and package manifests.

## Capabilities

### New Capabilities

- `matchers/ayaml-pci-dss-navigation` covers PCI DSS service and package navigation.

### Modified Capabilities

## Impact

Adds bundled YAML navigation, headless navigation coverage, and entries in the README and Vim help. Uses the existing YAML Tree-sitter parser and matcher API.
