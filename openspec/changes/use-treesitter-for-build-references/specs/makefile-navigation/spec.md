## REMOVED Requirements

### Requirement: Use the invocation directory

**Reason**: Navigation now uses the directory of the file being edited.
**Migration**: Remove vim.b.gf.make_curdir and install the make grammar for GNU Make navigation.

## ADDED Requirements

### Requirement: Follow CURDIR references beside the Makefile

The Make matcher SHALL use the make Tree-sitter parser to select a literal $(CURDIR)/path under the cursor in includes, prerequisites, assignment values and recipe commands. It SHALL resolve the suffix against the named buffer’s parent directory. Missing syntax or filename SHALL silently decline. A resolved missing file SHALL report E447 and preserve the source buffer and cursor.

#### Scenario: Included file independent of invocation

- **WHEN** an included .mk file contains an include directive referencing $(CURDIR)/rules.mk and the editor working directory and obsolete make_curdir setting both point elsewhere
- **THEN** gf opens rules.mk beside the .mk file using the cursor on either the variable or the suffix.

#### Scenario: Prerequisite, assignment or recipe

- **WHEN** the cursor selects $(CURDIR)/src/a.c in a prerequisite, $(CURDIR)/config.ini in an assignment value, or $(CURDIR)/doc.txt in a recipe command
- **THEN** gf follows the selected token relative to the containing file, including with another path on the same line.

#### Scenario: Missing context

- **WHEN** the make parser is unavailable or the buffer has no filename
- **THEN** the matcher declines silently and native gf receives the original count if all matchers decline.

#### Scenario: Nonliteral reference

- **WHEN** the cursor is in a comment or the selected suffix contains another expansion or a wildcard
- **THEN** the matcher declines.
