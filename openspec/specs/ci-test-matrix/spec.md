# ci-test-matrix Specification

## Purpose

Give contributors repeatable platform and Neovim compatibility results for the complete headless plugin test suite.

## Requirements

### Requirement: Run the platform test matrix

For every pull request and push to master, GitHub Actions SHALL run the full discovered suite on Ubuntu with Neovim v0.11.5, stable and nightly, and on a native Windows runner with Neovim v0.11.5. Each job SHALL report its own result and fail on required dependency setup or suite failure.

#### Scenario: New spec included automatically

- **WHEN** a contributor adds a spec following the existing tests directory conventions
- **THEN** all four jobs discover the spec through the same entry point

#### Scenario: Native Windows navigation

- **WHEN** the suite contains the Compose and Taskfile absolute-path fixtures
- **THEN** the Windows job exercises drive-qualified temporary paths under default Windows path settings and a failed navigation assertion fails the job

### Requirement: Provide reproducible test dependencies

Both hosts SHALL use a common set of pinned grammar sources for CI-built parsers, verify the required parsers and injection queries, and retain the existing optional-parser semantics.

#### Scenario: Required YAML grammar fails to load

- **WHEN** native Neovim cannot load the provisioned YAML parser
- **THEN** the test job fails and identifies the unavailable grammar
