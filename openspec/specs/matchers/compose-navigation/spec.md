# compose-navigation Specification

## Purpose

Navigate Compose service dependencies and inheritance to local service definitions.

## Requirements

### Requirement: Resolve service names

In a recognized Compose document, `<C-]>` SHALL follow depends_on entries and extends service references to the named key in services. Explicit extends.file resolves from the known base Compose directory.

#### Scenario: Dependency forms

- **WHEN** the cursor selects a service in a depends_on list or a key in its mapping form
- **THEN** `<C-]>` lands on the corresponding service key in the current document

#### Scenario: Explicit inheritance

- **WHEN** extends specifies file: common.yml and service: web in a known base configuration
- **THEN** `<C-]>` on web opens common.yml at services.web and gf on common.yml opens that file

#### Scenario: Local inheritance

- **WHEN** extends names a service in the same file
- **THEN** `<C-]>` lands on its definition

#### Scenario: Unknown base

- **WHEN** an override alone needs an unknown base directory to resolve extends.file
- **THEN** the matcher declines silently

### Requirement: Follow host-absolute inheritance files

For a literal host-absolute local extends.file, gf SHALL resolve the file directly, including in an override whose base directory is unknown.

#### Scenario: Windows drive path

- **WHEN** on Windows an override names C:/cfg/common.yml and service web
- **THEN** gf on the file opens that path and `<C-]>` on web lands on services.web there

#### Scenario: Relative override

- **WHEN** the same override uses a relative file and the base directory is unknown
- **THEN** the matcher declines silently
