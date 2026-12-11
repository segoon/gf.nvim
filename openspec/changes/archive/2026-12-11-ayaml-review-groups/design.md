# Design

## Context

Reviewer references can appear as either a mapping or an element of a sequence. Several adjacent fields use strings with unrelated meanings.

## Goals / Non-Goals

Resolve explicit literal references from buffer contents on demand. Runtime evaluation and remote service lookup are outside this change.

## Decisions

Use one discoverable YAML provider. Inspect the selected scalar's ancestry and accept precisely the two schema paths under `arcanum.review.rules[].reviewers`. Compare decoded scalar values case-sensitively.

Scan the current buffer's explicit `arcanum.review.groups` sequence and keep the source position of the matching `name` value. Require one match. A text search would also find the invoking rule or a role bearing the same name.

Same-file lookup needs no checkout root or registry. Use the existing YAML reader and return the normal matcher destination.

## Risks / Trade-offs

Duplicate names would make a first-match jump arbitrary. Cover duplicates, unknown names and quoted values in headless tests.
