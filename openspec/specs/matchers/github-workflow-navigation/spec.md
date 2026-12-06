# github-workflow-navigation Specification

## Purpose

Follow literal dependencies and reusable workflow calls in GitHub Actions workflow files.

## Requirements

### Requirement: Resolve workflow references

In .github/workflows/*.yml or *.yaml, gf SHALL follow a scalar or list item in jobs.<id>.needs to its job key and a literal job-level local uses path to the workflow file relative to the repository root.

#### Scenario: Selected dependency

- **WHEN** the cursor is on build in needs: [lint, build]
- **THEN** gf lands on the build key under jobs

#### Scenario: Reusable workflow

- **WHEN** a job calls ./.github/workflows/test.yml
- **THEN** gf opens that workflow regardless of the editor working directory

#### Scenario: Other uses forms

- **WHEN** the cursor is on step-level uses or an external workflow call
- **THEN** the workflow matcher declines silently
