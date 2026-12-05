## ADDED Requirements

### Requirement: Select an expanding CMake argument by cursor syntax

CMake navigation SHALL require the cmake Tree-sitter parser and a cursor-selected reference with a supported leading variable and literal path suffix in a quoted or unquoted argument. Missing syntax, comments, literal bracket arguments and unsupported expressions SHALL decline silently. Only a recognized CMAKE_ROOT reference SHALL trigger its resource lookup.

#### Scenario: Neighboring arguments

- **WHEN** a command has a CMAKE_ROOT reference followed by a quoted PROJECT_SOURCE_DIR path containing spaces, and the cursor is on either the variable or suffix of the second path
- **THEN** gf resolves only the second path beside the current file, with zero cmake invocations.

#### Scenario: Literal or commented text

- **WHEN** a variable-qualified path occurs inside a literal bracket argument or bracket comment
- **THEN** the matcher declines silently.

#### Scenario: Missing CMake parser

- **WHEN** gf runs on a CMAKE_ROOT path without the cmake grammar
- **THEN** dispatch continues without invoking cmake and native gf receives the original count if all matchers decline.
