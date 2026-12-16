# ayaml-web-navigation Specification

## Purpose

Let users open the web pages identified by configuration keys and values under the cursor in Arcadia a.yaml files.

## Requirements

### Requirement: CI service link

In a YAML buffer named `a.yaml`, `gx` on the root `ci` key SHALL open the Arcanum service page for the current buffer's root `service`.

#### Scenario: Edited service

- **WHEN** the root service has been edited to `demo` and the cursor selects the root `ci` key
- **THEN** the browser opens `https://a.yandex-team.ru/services/demo` even before the buffer is saved.

### Requirement: CI action link

On a direct child key of `ci.actions`, `gx` SHALL open the action launches page for the root service, repository-relative parent directory and selected action ID.

#### Scenario: Action in a subdirectory

- **WHEN** the cursor selects action key `build` in `tools/demo/a.yaml` for service `demo`
- **THEN** the browser opens `https://a.yandex-team.ru/services/demo/ci/actions/launches?dir=tools/demo&id=build`.

#### Scenario: Repository root action

- **WHEN** the same action is selected in the repository root
- **THEN** its query is `?dir=&id=build`.

### Requirement: ABC review role link

In `arcanum.review.groups[].roles`, `gx` SHALL open the selected role at `https://abc.yandex-team.ru/services/{service}/team/roles#{fragment}`. A service qualifier overrides the root service. The fragment is the role name except for `reviewer`, which uses `review_participants`.

#### Scenario: Cursor selects a qualified role in an expression

- **WHEN** the cursor is on `devtools:reviewer` in the list item `"duty, devtools:reviewer"`
- **THEN** the browser opens `https://abc.yandex-team.ru/services/devtools/team/roles#review_participants`.

#### Scenario: Cursor selects a bare role

- **WHEN** the cursor selects `duty` in that expression with root service `demo`
- **THEN** the browser opens `https://abc.yandex-team.ru/services/demo/team/roles#duty`.

### Requirement: YAV secret link

For any single-line YAML string value matching `sec-` followed by at least 26 ASCII word characters and an optional `#fragment`, `gx` SHALL open the secret ID as one path segment and preserve an optional percent-encoded fragment in the URL below `https://yav.yandex-team.ru/secret/`. This applies throughout the document independently of service or repository context.

#### Scenario: Mapping value or sequence item

- **WHEN** the cursor selects `sec-01cm72hgfzjncwh93xyjx51m2v` as a plain, single-quoted or double-quoted value of `ci.secret`, another mapping value, or a sequence item
- **THEN** the browser opens `https://yav.yandex-team.ru/secret/sec-01cm72hgfzjncwh93xyjx51m2v`.


#### Scenario: Secret field
- **WHEN** a single-line secret ID is followed by `#password` inside the same scalar
- **THEN** gx opens the secret page with fragment `password`.

### Requirement: Recognition boundaries

The web matcher SHALL decline silently when the filename differs from `a.yaml`, the selected token is unsupported, or context required for its destination is unavailable.

#### Scenario: Lookalikes

- **WHEN** the cursor selects a nested lookalike CI key, a secret-shaped mapping key, a comment, a multiline scalar, or a value containing an embedded secret prefix
- **THEN** ordinary dispatch continues.

#### Scenario: Missing context

- **WHEN** an action is selected without a known repository root or a bare role is selected without a root service
- **THEN** ordinary dispatch continues.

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

### Requirement: Tasklets account links

In a YAML buffer named `a.yaml`, `gx` on a single-line literal string value of `tasklet.account_name` at any nesting depth SHALL open the Arcanum Tasklets configuration page for an absolute account path with at least one segment below `/root/`. The URL SHALL encode the entire decoded name as one query value, including every slash, without requiring a service, repository root or account lookup.

#### Scenario: Shared runtime

- **WHEN** the cursor selects `/root/generic/monium_agent` at `shared.tasklet_runtime.tasklet.account_name`
- **THEN** the browser opens `https://a.yandex-team.ru/tasklets/configuration?resource=account&name=%2Froot%2Fgeneric%2Fmonium_agent`.

#### Scenario: Quoted inline runtime value

- **WHEN** the cursor selects `"/root/generic/demo"` at `runtime.tasklet.account_name` followed by a YAML comment
- **THEN** the browser opens `https://a.yandex-team.ru/tasklets/configuration?resource=account&name=%2Froot%2Fgeneric%2Fdemo`.

#### Scenario: Unsupported selection

- **WHEN** the cursor selects the key, a comment, a relative name, an empty `/root/` prefix, a multiline scalar, or an account path under `other.account_name`
- **THEN** account navigation declines silently and ordinary dispatch continues.
