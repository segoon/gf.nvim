## ADDED Requirements

### Requirement: Follow host-absolute include files

A literal host-absolute local include SHALL resolve independently of the declaring Taskfile directory, in shorthand and taskfile mapping forms.

#### Scenario: Qualified task on Windows

- **WHEN** on Windows a namespace includes C:/cfg/tasks.yml and a task calls that namespace
- **THEN** gf locates the task in C:/cfg/tasks.yml and gf on the include filename opens that file

#### Scenario: Remote include

- **WHEN** the include names an HTTPS URL
- **THEN** the matcher declines silently
