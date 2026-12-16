# makefile-navigation Specification

## Purpose

Open paths built from GNU Make's working directory in makefiles and their includes.

## Requirements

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

### Requirement: Follow literal prerequisites to local Make targets

The Make matcher SHALL expose each literal normal or order-only prerequisite as an exact tag span. On `<C-]>` it SHALL jump to the first byte of the first case-sensitive matching explicit rule target in the current named buffer, including unsaved edits.

#### Scenario: Jump and return
- **WHEN** the user presses `<C-]>` inside `test` in `check: build test` with an unsaved rule `lint test:`
- **THEN** the cursor lands on `test` in that rule and `<C-t>` returns to the original cursor position.

#### Scenario: Repeated definitions
- **WHEN** `all: app | out` references `out` and the buffer contains `OUT:`, `out-old:` and two `out:` rules
- **THEN** the tag span covers only `out` after the separator and the jump selects the first `out:` rule.

#### Scenario: File and target share a name
- **WHEN** `app.o` in `all: app.o $(CURDIR)/config` names both a file and an explicit target
- **THEN** `<C-]>` on `app.o` follows the target, `gf` retains ordinary file behavior there and the CURDIR path remains a file reference.

### Requirement: Decline unsupported Make target jumps

The matcher SHALL silently decline tag navigation without a filename, usable Make syntax, literal prerequisite or exact local definition.

#### Scenario: No local definition
- **WHEN** a prerequisite has only an included definition or an implicit pattern rule
- **THEN** the matcher declines without reading includes or reporting a missing file and normal tag fallback retains the count.

#### Scenario: Unsupported source
- **WHEN** the cursor selects a target declaration, recipe, comment, assignment, wildcard or variable expansion
- **THEN** the matcher exposes no prerequisite tag there.
