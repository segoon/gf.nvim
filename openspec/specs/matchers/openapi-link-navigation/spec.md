# openapi-link-navigation Specification

## Purpose

Resolve OpenAPI links by operation ID to an operation declared in the local document.

## Requirements

### Requirement: Follow a Link Object operation ID

In OpenAPI 3.x JSON or YAML, `<C-]>` SHALL follow a literal operationId in an inline response link or components.links entry to the unique matching operation declared under paths in that document.

#### Scenario: Response link

- **WHEN** a response link names listPets and GET /pets declares operationId: listPets
- **THEN** `<C-]>` lands on the declaring operation's operationId value

#### Scenario: Reusable link

- **WHEN** a components.links entry names an operation declared under paths
- **THEN** `<C-]>` resolves the operation in the current document

#### Scenario: Unrelated field

- **WHEN** the cursor selects an operationId inside example data or on the operation declaration itself
- **THEN** the link matcher declines silently

#### Scenario: Ambiguous ID

- **WHEN** two operations declare the same referenced ID
- **THEN** `<C-]>` keeps the source position and identifies the ambiguous ID
