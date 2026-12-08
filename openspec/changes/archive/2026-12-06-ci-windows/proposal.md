# Proposal

## Why

The pending absolute-path change needs evidence from native Windows. The local CI draft exercises two named specs and duplicates YAML parser setup. Future Windows regressions in other specs would escape that check.

## What Changes

- Run the complete discovered suite on native Windows with Neovim v0.11.5 on pull requests and pushes to master. Keep the three Ubuntu test jobs.
- Share parser pins, dependency setup and the suite entry point. Exercise the host's default path settings and propagate test failures to Actions.

## Capabilities

### New Capabilities

- `ci-test-matrix` describes which platforms run the suite and what a passing test job verifies.

### Modified Capabilities

## Impact

Affects the Tests workflow, parser bootstrap, Makefile test entry point and platform-sensitive fixtures. Adds one hosted Windows job per workflow run. Repository branch protection is a separate policy.
