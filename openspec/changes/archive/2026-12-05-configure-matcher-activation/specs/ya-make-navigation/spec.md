## MODIFIED Requirements

### Requirement: Select the reference under the cursor

The bundled matcher SHALL register for yamake automatically, recognize module files named ya.make, handle ya.make syntax when explicitly enabled in other buffers and select the entire variable-qualified path containing the cursor, excluding surrounding quotes.

#### Scenario: Two quoted references on one line

- **WHEN** a line contains two quoted paths and the cursor is on either variable or the suffix of the second path `${ARCADIA_ROOT}/${MODDIR}/config.yaml`
- **THEN** the matcher follows the second path as a single reference.

#### Scenario: Explicit scratch buffer

- **WHEN** a scratch buffer enables the yamake filetype selector and supplies the source root for a reference
- **THEN** gf can resolve the reference while preserving the scratch buffer’s filetype.
