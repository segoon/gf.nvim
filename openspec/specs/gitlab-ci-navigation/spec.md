# gitlab-ci-navigation Specification

## Purpose

Navigate local GitLab CI job inheritance and tagged references to configuration keys.

## Requirements

### Requirement: Resolve local job reuse

In .gitlab-ci.yml, gf SHALL resolve scalar and list-valued extends entries to top-level job keys and a !reference sequence to its selected configuration in the current document.

#### Scenario: Multiple parents

- **WHEN** the cursor selects .base in extends: [.docker, .base]
- **THEN** gf lands on the .base job key

#### Scenario: Tagged sequence

- **WHEN** a job contains !reference [.base, variables, MODE] and the cursor selects MODE
- **THEN** gf lands on the MODE key in .base.variables

#### Scenario: External definition

- **WHEN** the target job is absent locally and the pipeline has includes
- **THEN** the matcher declines silently

#### Scenario: Untagged sequence

- **WHEN** an ordinary array contains the same strings as a tagged reference
- **THEN** the matcher declines silently
