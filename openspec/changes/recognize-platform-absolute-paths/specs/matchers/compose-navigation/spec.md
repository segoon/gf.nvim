## ADDED Requirements

### Requirement: Follow host-absolute inheritance files

For a literal host-absolute local extends.file, gf SHALL resolve the file directly, including in an override whose base directory is unknown.

#### Scenario: Windows drive path

- **WHEN** on Windows an override names C:/cfg/common.yml and service web
- **THEN** gf on the file opens that path and gf on web lands on services.web there

#### Scenario: Relative override

- **WHEN** the same override uses a relative file and the base directory is unknown
- **THEN** the matcher declines silently
