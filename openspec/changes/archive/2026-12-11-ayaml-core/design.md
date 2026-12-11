# Design

## Context

CI imports, registry IDs and graph references each have different lookup roots.

## Goals / Non-Goals

Resolve explicit literal references from buffer contents on demand. Runtime evaluation and remote service lookup are outside this change.

## Decisions

Use three discoverable YAML providers for registry tasks, templates and graph links. Classify selected scalars by document basename and exact YAML ancestry using `gf.formats.json_yaml`. Recognize explicit flow jobs, template `jobs` and `ci.definitions.jobs`, and job-shaped diff-action fields. Arbitrary `shared` mappings and nested `input` require additional schema evidence and fall through.

Resolve registry and include paths using the configured source root or `.arcadia.root` discovery as in `ya_make`. Inspect the exact loaded target buffer before disk lookup, as in `taskfile`. Open literal files directly. For symbol jumps, establish a unique source position before handing the result to the dispatcher.

Walk the selected fragment from its CI-defined root. Find job dependencies within their flow. For stages, collect releases that reference the enclosing flow, including hotfix and rollback choices, and require a unique matching declaration. Searching the whole YAML tree for a matching string loses these scopes.

## Risks / Trade-offs

Template expansion and YAML merges can hide a declaration. Restrict symbol jumps to explicit, uniquely traceable declarations. Exercise negative cases with the same names in nearby scopes.
