## ADDED Requirements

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
