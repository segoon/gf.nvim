# ayaml-pci-dss-navigation Specification

## Purpose

A release can name a PCI DSS service in another configuration. Finding its package manifest currently requires looking up the config, service ID and repository path by hand.

## Requirements

### Requirement: Release service references

In an `a.yaml` release, `<C-]>` SHALL follow literal PCI DSS service IDs in shorthand scalar/list and extended `services` forms to `ci.pci-dss.services.<id>`. A service entry's `config` SHALL open the referenced Arcadia-rooted file and scope that entry's scalar or list `ids` to it.

#### Scenario: Local service

- **WHEN** a release selects `api` in `pci-dss: [api]`
- **THEN** `<C-]>` lands on the local service key `api`.

#### Scenario: External service shadows local ID

- **WHEN** an entry contains `config: team/a.yaml` and `ids: [api]` and both configurations declare `api`
- **THEN** gf on `config` opens `team/a.yaml` and `<C-]>` on `api` lands on its declaration there, using loaded buffer contents.

### Requirement: Package manifests and fallback

The matcher SHALL open literal scalar or list `packages` entries beneath a PCI DSS service relative to the Arcadia source root. Unknown IDs, missing root context for a file jump, expressions and unrelated fields SHALL decline silently.

#### Scenario: Nested configuration

- **WHEN** `team/a.yaml` declares `packages: [dist/api.json]`
- **THEN** gf opens `<source-root>/dist/api.json`.

#### Scenario: Missing resolved file

- **WHEN** the resolved external config or manifest is absent
- **THEN** gf reports E447 with the resolved path and preserves the invoking position.

#### Scenario: Permission service

- **WHEN** a permissions entry specifies `service: api`
- **THEN** the PCI DSS matcher declines.
