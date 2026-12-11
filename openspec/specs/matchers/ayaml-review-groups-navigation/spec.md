# ayaml-review-groups-navigation Specification

## Purpose

An Arcanum review rule names its reviewer groups separately from their declarations. A direct jump makes it easier to inspect who can approve a change.

## Requirements

### Requirement: Local reviewer group declarations

In a YAML buffer named `a.yaml`, `<C-]>` SHALL follow a literal `name` in `arcanum.review.rules[].reviewers` to the unique equal `name` value in `arcanum.review.groups[]` in the current buffer, supporting both a reviewer mapping and a sequence of mappings.

#### Scenario: Single reviewer

- **WHEN** a rule's `reviewers.name` is `developers`
- **THEN** `<C-]>` lands on the `developers` value in the explicit group declaration.

#### Scenario: Reviewer list

- **WHEN** the cursor selects the second reviewer in a list and its group was just renamed in the buffer
- **THEN** `<C-]>` follows the selected name using current buffer contents.

### Requirement: Group lookup boundaries

The matcher SHALL decline silently when the group is absent or ambiguous, the value is outside a reviewer name, or the document is unrelated.

#### Scenario: Ambiguous group

- **WHEN** two groups have the selected name
- **THEN** the matcher declines and preserves the invoking key’s ordinary fallback if other providers decline.

#### Scenario: Rule filter

- **WHEN** the cursor selects a `subpaths` glob or a group role
- **THEN** the matcher declines.
