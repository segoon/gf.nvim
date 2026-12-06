## Context

The workflow matcher already derives the repository root and reads the selected YAML scalar and its structural path.

## Goals / Non-Goals

Recognize actions at jobs.<id>.steps[index].uses within the existing workflow filename scope. Expressions and external actions continue through dispatch.

## Decisions

Reuse the workflow matcher so recognition shares one root and one syntax lookup. Treat a literal ./ path as an action directory, excluding reusable workflow file references. Choose action.yml first and action.yaml second. If both are missing, return the resolved action.yml destination so the dispatcher supplies its standard diagnostic. Opening the directory itself would leave the user to locate the metadata.

## Risks / Trade-offs

Both filenames can exist. A fixture containing both makes the selection order explicit.
