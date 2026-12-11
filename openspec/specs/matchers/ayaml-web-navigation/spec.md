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

For any single-line YAML string value matching a complete YAV secret ID (`sec-` followed by a canonical 26-character lowercase ULID), `gx` SHALL open the decoded value as one path segment below `https://yav.yandex-team.ru/secret/`. This applies throughout the document independently of service or repository context.

#### Scenario: Mapping value or sequence item

- **WHEN** the cursor selects `sec-01cm72hgfzjncwh93xyjx51m2v` as a plain, single-quoted or double-quoted value of `ci.secret`, another mapping value, or a sequence item
- **THEN** the browser opens `https://yav.yandex-team.ru/secret/sec-01cm72hgfzjncwh93xyjx51m2v`.

### Requirement: Recognition boundaries

The web matcher SHALL decline silently when the filename differs from `a.yaml`, the selected token is unsupported, or context required for its destination is unavailable.

#### Scenario: Lookalikes

- **WHEN** the cursor selects a nested lookalike CI key, a secret-shaped mapping key, a comment, a multiline scalar, or a value containing an embedded secret prefix
- **THEN** ordinary dispatch continues.

#### Scenario: Missing context

- **WHEN** an action is selected without a known repository root or a bare role is selected without a root service
- **THEN** ordinary dispatch continues.
