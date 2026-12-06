# taskfile-navigation Specification

## Purpose

Follow Taskfile task calls and dependencies across explicit local namespaces.

## Requirements

### Requirement: Resolve literal task references

Within a recognized Taskfile, gf SHALL follow literal deps entries and task calls to task keys. For a qualified name, gf SHALL follow the declared namespace through explicit local include files relative to each declaring file.

#### Scenario: Local dependency

- **WHEN** deps lists lint or a task mapping names lint
- **THEN** gf on lint lands on tasks.lint

#### Scenario: Qualified call

- **WHEN** task: docs:build refers to includes.docs with taskfile: ./automation/site.yml
- **THEN** gf opens automation/site.yml at tasks.build

#### Scenario: Include path

- **WHEN** the cursor selects a literal include filename in shorthand or taskfile mapping form
- **THEN** gf opens the included file

#### Scenario: Unresolvable namespace

- **WHEN** resolution encounters a template, cyclic include chain, or unsupported include form
- **THEN** the matcher declines silently
