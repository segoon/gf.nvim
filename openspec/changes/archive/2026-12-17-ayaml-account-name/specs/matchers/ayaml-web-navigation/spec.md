## ADDED Requirements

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
