# Tasks

## 1. Configure and verify the master branch rules

- [x] 1.1 Read existing repository rulesets and effective rules for master, and confirm the four context names and GitHub Actions app ID against recent check runs.
- [x] 1.2 Create or reconcile the active master ruleset described in design.md. Retrieve it by ID and verify its branch target, enforcement mode, empty bypass list, PR requirement, zero required approvals, and four source-bound checks with strict mode off.
- [x] 1.3 Query `gh api repos/segoon/gf.nvim/rules/branches/master` and confirm both rules are effective on master. Compare the returned required checks with the spec, including the nightly job.
