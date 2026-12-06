# pull-request-merging Specification

## Purpose

Define how contributors land changes on master through pull requests checked by the repository's CI.

## Requirements

### Requirement: Updates to master require a pull request

The repository SHALL reject direct pushes to master for every contributor, including administrators.

#### Scenario: Direct push of a tested commit

- **WHEN** a contributor pushes a new commit directly to master, even after its CI checks pass
- **THEN** GitHub rejects the update.

### Requirement: Pull request merges require CI

GitHub SHALL require the GitHub Actions checks `lint`, `Neovim v0.11.5`, `Neovim stable`, and `Neovim nightly` on the revision GitHub evaluates for a pull request into master.

#### Scenario: A required check fails

- **WHEN** any required check fails or is cancelled
- **THEN** GitHub blocks the merge.

#### Scenario: A required check is outstanding

- **WHEN** a required check is missing or pending, even if it passed on a previous revision
- **THEN** GitHub blocks the merge.

#### Scenario: All checks pass

- **WHEN** all four required checks pass on an otherwise mergeable pull request
- **THEN** GitHub permits the merge.
