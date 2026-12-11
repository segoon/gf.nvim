## MODIFIED Requirements

### Requirement: Release service references

In an `a.yaml` release, `<C-]>` SHALL follow literal PCI DSS service IDs in shorthand scalar/list and extended `services` forms to `ci.pci-dss.services.<id>`. A service entry's `config` SHALL open the referenced Arcadia-rooted file and scope that entry's scalar or list `ids` to it.

#### Scenario: Local service

- **WHEN** a release selects `api` in `pci-dss: [api]`
- **THEN** `<C-]>` lands on the local service key `api`.

#### Scenario: External service shadows local ID

- **WHEN** an entry contains `config: team/a.yaml` and `ids: [api]` and both configurations declare `api`
- **THEN** gf on `config` opens `team/a.yaml` and `<C-]>` on `api` lands on its declaration there, using loaded buffer contents.
