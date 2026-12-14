# registry-sources-navigation Specification

## Purpose

Follow a project registry entry to its source tree while browsing Arcadia CI configuration.

## Requirements

### Requirement: Follow registry sources

In any .yaml file beneath the Arcadia source root's ci/registry/, gf SHALL resolve a named literal sources scalar at any depth from that root, accepting an optional leading slash. A directory target SHALL open directly. Existing top-level project sources navigation SHALL continue for supported YAML filenames.

#### Scenario: Either path spelling

- **WHEN** the cursor selects `/tools/build` or `tools/build` as the top-level sources value and the checkout contains that directory
- **THEN** gf opens the checkout's `tools/build` directory, including when it contains a `ya.make` file.

#### Scenario: Missing target

- **WHEN** the selected source resolves to an absent path
- **THEN** gf reports E447 with the resolved path and preserves the buffer and cursor.


#### Scenario: Unrecognized context
- **WHEN** a user selects a sequence item, expression, escaping path, or sources value outside the registry
- **THEN** the matcher declines silently.

### Requirement: Registry web links
Within ci/registry/**/*.yaml including direct children, gx SHALL open a literal named maintainers scalar at its ABC service page and a sandbox-task.name scalar at the Sandbox /tasks page with the task type as an encoded type query parameter.

#### Scenario: Task type and maintainer in one entry
- **WHEN** a registry entry declares sandbox-task.name BUILD and maintainers demo
- **THEN** selecting BUILD opens https://sandbox.yandex-team.ru/tasks?type=BUILD and selecting demo opens https://abc.yandex-team.ru/services/demo.
