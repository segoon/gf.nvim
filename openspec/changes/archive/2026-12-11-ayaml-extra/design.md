# Design

## Context

The dispatcher already opens typed link results. The shared a.yaml selection helper filters out keys, while the underlying YAML syntax helper can distinguish keys from values.

## Goals / Non-Goals

Keep URL construction local to a bundled matcher. Resolve destinations from the current buffer, using the default Arcadia web hosts and local repository context.

## Decisions

- Use structural YAML selection for both discovery and resolution. A line pattern would also match comments, nested CI keys and secret-shaped mapping keys. Compare source row bounds and the decoded value for the single-line secret rule.
- Resolve a secret-shaped value first so the document-wide rule also applies in a roles list. For other role values, select the comma-delimited term at the cursor, allowing a leading exclusion marker. Use the source span to locate the term before interpreting YAML quoting or escapes.
- Read the root service only when the link needs it. For actions, reuse the existing source-root override and marker lookup, taking the containing directory relative to that root. Encode dynamic URL components while preserving directory separators.
- Use Arcanum's YamlConfigFormatter as the reference for service, action and secret routes. Construct ABC role URLs locally because Arcanum's role formatter resolves membership.

## Risks / Trade-offs

- YAML quoting and multibyte text can shift byte offsets. Exercise cursor placement on consecutive terms and compare discovery with actual navigation.
- ABC controls its fragment names. Preserve each selected role slug and apply the documented reviewer exception.
