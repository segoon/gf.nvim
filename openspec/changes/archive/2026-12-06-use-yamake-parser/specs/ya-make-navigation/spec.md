## MODIFIED Requirements

### Requirement: Select the reference under the cursor

The bundled matcher SHALL register for yamake automatically, recognize files named ya.make and handle explicitly enabled buffers. With the yamake parser available it SHALL select the entire variable-qualified path under the cursor in a valid macro argument, excluding surrounding quotes. Missing parsers and positions outside argument content SHALL silently decline. A syntax error elsewhere SHALL permit selection of a valid argument.

#### Scenario: Two quoted references on one line

- **WHEN** a macro contains two quoted paths and the cursor is on either variable or the suffix of the second path `${ARCADIA_ROOT}/${MODDIR}/config file`
- **THEN** the matcher follows the second path as a single reference.

#### Scenario: Explicit scratch buffer

- **WHEN** a scratch buffer enables the yamake selector and supplies the source root for a valid macro argument
- **THEN** gf resolves the reference while preserving the scratch buffer’s filetype.

#### Scenario: Parser unavailable

- **WHEN** the yamake parser is missing and the user invokes 2gf on a macro argument
- **THEN** the matcher silently declines and native gf receives the count of two if every matcher declines.

#### Scenario: Standalone reference beside a valid macro

- **WHEN** a standalone path line produces a syntax error elsewhere in a buffer containing FILES(${CURDIR}/config)
- **THEN** the standalone path silently declines and selecting the valid macro argument still resolves config.

#### Scenario: Cursor outside the argument content

- **WHEN** the cursor is on a surrounding quote or a variable-qualified path inside a comment
- **THEN** the matcher silently declines.
