# ayaml-core-navigation Specification

## Purpose

Arcadia CI job identifiers and template fragments require CI-specific lookup rules. Opening their declarations from the cursor saves a registry search or a manual walk through the flow graph.

## Requirements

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

### Requirement: CI includes and template fragments

The matcher SHALL open literal `ci.includes` paths from the source root and follow the selected scalar or list item in `extends`, including tagged override lists.

#### Scenario: Imported fragment

- **WHEN** `docs` names `ci/docs.a.yaml` and the selected entry is `docs#/jobs/build`
- **THEN** `<C-]>` lands on the `build` key under the template root's `jobs`.

#### Scenario: Local fragment

- **WHEN** the selected value in `a.yaml` is `#/jobs/build`
- **THEN** `<C-]>` lands on `ci.definitions.jobs.build`. In a `*.a.yaml` template the lookup starts at the document root.

### Requirement: Scoped graph references

The matcher SHALL resolve action and release flow references, hotfix and rollback flow choices, job dependencies, diff-action sources and uniquely attributable release stages to their explicit declarations.

#### Scenario: Flow choice

- **WHEN** an action or release selects a literal flow, including a hotfix or rollback choice in scalar, list or mapping form
- **THEN** `<C-]>` lands on the matching key in `ci.flows`.

#### Scenario: Repeated job name

- **WHEN** two flows define `build` and the cursor selects `build` in scalar or sequence `needs`
- **THEN** `<C-]>` lands on the job in the enclosing flow.

#### Scenario: Diff source

- **WHEN** a diff action names a source `action-id` and `job-id`
- **THEN** `<C-]>` on the action lands in `ci.actions` and `<C-]>` on the job lands in the flow named by that action.

#### Scenario: Release stage

- **WHEN** a job names a stage declared by a release using its flow
- **THEN** `<C-]>` lands on the matching stage ID when exactly one declaration qualifies and declines silently when multiple declarations qualify.

### Requirement: Recognition and fallback

The matcher SHALL use explicit CI structures in YAML buffers named `a.yaml` or `*.a.yaml`, prefer loaded target buffers, and decline unresolved context or symbols silently. A fully resolved missing file SHALL report E447 with its path and preserve the cursor.

#### Scenario: Lookalike values

- **WHEN** the cursor selects built-in `dummy`, an expression, an unknown alias, or `task` under arbitrary job input in a `*.a.yaml` template
- **THEN** the matcher declines and preserves normal dispatch and counted fallback.

#### Scenario: Missing registry entry

- **WHEN** a literal job task resolves to an absent registry file
- **THEN** gf reports E447 for that file without moving.
