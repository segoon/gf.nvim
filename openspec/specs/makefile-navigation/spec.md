# makefile-navigation Specification

## Purpose

Open paths built from GNU Make's working directory in makefiles and their includes.

## Requirements

### Requirement: Use the invocation directory

The Makefile matcher SHALL resolve a cursor-selected literal $(CURDIR)/path against Make's known invocation directory after -C processing. Unknown invocation context SHALL decline. A fully resolved missing file SHALL report E447 and preserve the original buffer and cursor.

#### Scenario: Included makefile outside the invocation directory

- **WHEN** an included .mk file references `$(CURDIR)/mk/rules.mk` and both the include directory and the invocation directory contain mk/rules.mk
- **THEN** gf opens the file under the invocation directory.

#### Scenario: Unknown invocation

- **WHEN** the same reference occurs without invocation context
- **THEN** dispatch continues silently even if the editor working directory contains a candidate.
