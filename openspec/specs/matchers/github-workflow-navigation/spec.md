# github-workflow-navigation Specification

## Purpose

Follow literal dependencies and reusable workflow calls in GitHub Actions workflow files.

## Requirements

### Requirement: Resolve workflow references

In .github/workflows/*.yml or *.yaml, `<C-]>` SHALL follow a scalar or list item in jobs.<id>.needs to its job key and gf SHALL follow a literal job-level local uses path to the workflow file relative to the repository root. For a literal local action directory in a step-level uses field, gf SHALL open the action metadata relative to the repository root.

#### Scenario: Selected dependency

- **WHEN** the cursor is on build in needs: [lint, build]
- **THEN** `<C-]>` lands on the build key under jobs

#### Scenario: Reusable workflow

- **WHEN** a job calls ./.github/workflows/test.yml
- **THEN** gf opens that workflow regardless of the editor working directory

#### Scenario: Other uses forms

- **WHEN** the cursor is on a step naming a reusable workflow file, a dynamic expression, or an external action or workflow call
- **THEN** the workflow matcher declines silently

#### Scenario: Local step action

- **WHEN** a step uses `./tools/lint` and the editor working directory is outside the repository
- **THEN** gf opens `tools/lint/action.yml` or, if absent, `tools/lint/action.yaml` in the workflow repository

#### Scenario: Missing action metadata

- **WHEN** neither metadata file exists for a literal local action directory
- **THEN** gf reports E447 for the resolved action.yml path and preserves the invoking position
