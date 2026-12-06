# compose-navigation Specification

## Purpose

Navigate Compose service dependencies and inheritance to local service definitions.

## Requirements

### Requirement: Resolve service names

In a recognized Compose document, gf SHALL follow depends_on entries and extends service references to the named key in services. Explicit extends.file resolves from the known base Compose directory.

#### Scenario: Dependency forms

- **WHEN** the cursor selects a service in a depends_on list or a key in its mapping form
- **THEN** gf lands on the corresponding service key in the current document

#### Scenario: Explicit inheritance

- **WHEN** extends specifies file: common.yml and service: web in a known base configuration
- **THEN** gf on web opens common.yml at services.web and gf on common.yml opens that file

#### Scenario: Local inheritance

- **WHEN** extends names a service in the same file
- **THEN** gf lands on its definition

#### Scenario: Unknown base

- **WHEN** an override alone needs an unknown base directory to resolve extends.file
- **THEN** the matcher declines silently
