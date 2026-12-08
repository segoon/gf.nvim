## ADDED Requirements

### Requirement: Retrace a same-file jump

When a matcher moves the cursor to a different position in the current file, gf SHALL record the invoking position in the current window's jumplist.

#### Scenario: Return to the reference

- **WHEN** a positioned destination or a successful locator moves the cursor to a definition in the same file
- **THEN** pressing Ctrl-O once returns to the original line and byte column

#### Scenario: No movement

- **WHEN** the destination equals the current position or navigation ends with a missing-target error
- **THEN** the cursor and jumplist retain their prior state
