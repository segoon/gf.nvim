# Design

## Context

The YAML discovery helper filters by basename. The AI Suite field classifier reads paths relative to the document root and looks up a native hook's sibling name from that root.

## Goals / Non-Goals

Share classification and resolution across source formats while preserving buffer coordinates for hints. Limit Markdown parsing to the opening metadata block.

## Decisions

- Select registry YAML by its path relative to the owning Arcadia root. A suffix-only check would also activate in unrelated directories. Give registry CI configuration its existing a.yaml handling.
- Recognize SKILL.md and rule Markdown with an effective embedded preset. Rules can be checkout-relative and live outside the central registry. Exclude command and agent sources where AISuite ignores embedded presets.
- Parse the delimited header as YAML and select the effective mapping before enumerating scalar selections. Preserve original byte ranges, including quotes and multibyte text, when translating parser coordinates. Scanning Markdown for YAML-shaped text would expose examples in the body.
- Supply the preset mapping as the classifier's root along with a path relative to that mapping. This makes the existing sibling-name check work at any embedding depth and keeps registry lookup, URL handling and glob ambiguity in one resolver.

## Risks / Trade-offs

- Markdown and MDC buffers may have different filetypes. Exercise normal buffer opening and matcher activation for each supported extension.
- Missing YAML syntax information or malformed frontmatter can yield partial syntax trees. Decline the embedded preset and preserve counted fallback.
