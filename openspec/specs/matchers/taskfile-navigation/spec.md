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

### Requirement: Follow host-absolute include files

A literal host-absolute local include SHALL resolve independently of the declaring Taskfile directory, in shorthand and taskfile mapping forms.

#### Scenario: Qualified task on Windows

- **WHEN** on Windows a namespace includes C:/cfg/tasks.yml and a task calls that namespace
- **THEN** gf locates the task in C:/cfg/tasks.yml and gf on the include filename opens that file

#### Scenario: Remote include

- **WHEN** the include names an HTTPS URL
- **THEN** the matcher declines silently

### Requirement: Match include buffer names literally

At each namespace hop, gf SHALL use the literal resolved include path and prefer the contents of its loaded buffer.

#### Scenario: Similar buffer already open

- **WHEN** the include names tasks[ab].yml, only tasksa.yml is open, and the literal file exists on disk
- **THEN** gf reads tasks[ab].yml and lands on the requested task in that file

#### Scenario: Unsaved include

- **WHEN** the named include exists only as a loaded buffer with a new task
- **THEN** gf resolves that task using its current buffer contents

#### Scenario: Missing literal file

- **WHEN** the literal include is missing and only a similarly named buffer exists
- **THEN** gf reports E447 for the literal path and preserves the invoking position
