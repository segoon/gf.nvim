## MODIFIED Requirements

### Requirement: YAV secret link

For any single-line YAML string value matching `sec-` followed by at least 26 ASCII word characters and an optional `#fragment`, `gx` SHALL open the secret ID as one path segment and preserve an optional percent-encoded fragment in the URL below `https://yav.yandex-team.ru/secret/`. This applies throughout the document independently of service or repository context.

#### Scenario: Mapping value or sequence item

- **WHEN** the cursor selects `sec-01cm72hgfzjncwh93xyjx51m2v` as a plain, single-quoted or double-quoted value of `ci.secret`, another mapping value, or a sequence item
- **THEN** the browser opens `https://yav.yandex-team.ru/secret/sec-01cm72hgfzjncwh93xyjx51m2v`.


#### Scenario: Secret field
- **WHEN** a single-line secret ID is followed by `#password` inside the same scalar
- **THEN** gx opens the secret page with fragment `password`.

## ADDED Requirements

### Requirement: Nested service links
A literal service value in a.yaml SHALL open its ABC service page, except for direct ci.includes aliases.

#### Scenario: Service permission
- **WHEN** gx selects the service value under a CI permission
- **THEN** it opens that service's ABC page independently of the root service.

### Requirement: CI release and tenant links
A direct ci.releases key SHALL open the root service's CI release timeline with dir and id. Service, action and release CI URLs SHALL include the encoded tenant query parameter when buffer-local gf.tenant names a non-default repository. An absent tenant or arcadia SHALL omit it.

#### Scenario: Release in another tenant
- **WHEN** gx selects release ship in tools/a.yaml for service demo and tenant mobile
- **THEN** it opens /services/demo/ci/releases/timeline with dir=tools, id=ship and tenant=mobile.

### Requirement: Sandbox resource links
Decimal IDs under sandbox.container_resource or in porto_layers SHALL open the Sandbox /resource/{id} page, preserving decimal digits from string or integer scalar text.

#### Scenario: Quoted layer
- **WHEN** gx selects the quoted ID "123" in a porto_layers list
- **THEN** it opens https://sandbox.yandex-team.ru/resource/123.
