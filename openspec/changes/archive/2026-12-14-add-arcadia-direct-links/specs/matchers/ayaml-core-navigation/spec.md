## MODIFIED Requirements

### Requirement: Registry tasks and versions

In a literal CI job, gf SHALL resolve task IDs beneath `ci/registry` in the Arcadia source root and `<C-]>` SHALL resolve explicit versions to keys in the corresponding registry entry. Both lookups SHALL append .yaml only when absent. In exact-name a.yaml, gf SHALL also follow literal named task scalars outside jobs, except direct ci.includes aliases.

#### Scenario: Tasklet registry entry

- **WHEN** a flow job, diff-action job or template job selects `task: common/arcadia/ya_package`
- **THEN** gf opens `ci/registry/common/arcadia/ya_package.yaml`.

#### Scenario: Declared version

- **WHEN** the cursor selects `version: testing` and the job's registry file declares `versions.testing`
- **THEN** `<C-]>` lands on that key. A runtime-only label declines silently.

#### Scenario: Explicit suffix outside a job
- **WHEN** a.yaml contains a nested task field with value common/build.yaml
- **THEN** gf opens ci/registry/common/build.yaml under the checkout root.

### Requirement: Recognition and fallback

The matcher SHALL use explicit CI structures in YAML buffers named `a.yaml` or `*.a.yaml`, prefer loaded target buffers, and decline unresolved context or symbols silently. A fully resolved missing file SHALL report E447 with its path and preserve the cursor.

#### Scenario: Lookalike values

- **WHEN** the cursor selects built-in `dummy`, an expression, an unknown alias, or `task` under arbitrary job input in a `*.a.yaml` template
- **THEN** the matcher declines and preserves normal dispatch and counted fallback.

#### Scenario: Missing registry entry

- **WHEN** a literal job task resolves to an absent registry file
- **THEN** gf reports E447 for that file without moving.

