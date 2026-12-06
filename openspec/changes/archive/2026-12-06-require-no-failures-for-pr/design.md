## Context

The Lint and Tests workflows already run on pull requests. GitHub reports their four check runs under the github-actions app (ID 15368). At proposal time, master has no active branch rules.

## Goals / Non-Goals

Limit enforcement to master. Use the existing jobs and GitHub's native required-check conclusions. Reviewer approvals and mandatory updates from the base branch are outside scope.

## Decisions

Use one active GitHub branch ruleset targeting `refs/heads/master`, with an empty bypass list. Combine a pull request rule (zero required approvals) with a required status checks rule (strict mode off). Status checks alone allow a tested commit to be pushed directly. Bind each check context to the GitHub Actions integration so a same-named status from another source cannot satisfy it.

## Risks / Trade-offs

- Renaming a required job can leave merges waiting for a missing context. Coordinate workflow and ruleset changes when renaming jobs.
- A nightly regression can block merges even when stable passes. Nightly is part of the requested gate.
- GitHub accepts successful, skipped, and neutral required-check conclusions. The existing required jobs run unconditionally on PRs. Keep that in mind when changing job conditions.

## Migration Plan

Read the existing rules and check names before applying. Create or reconcile the scoped ruleset, then read back the effective branch rules. Contributors with unpublished master commits can push them to a topic branch and open a PR. If rollback is needed, restore the prior ruleset state.
