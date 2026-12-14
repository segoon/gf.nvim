# Tasks

## 1. Registry preset navigation

- [x] 1.1 Extend the existing headless AI Suite cases to open a preset via extends and follow each supported field there. Confirm failure for the new context before changing the matcher.
- [x] 1.2 Add checkout-relative registry detection and reuse the field classifier. Verify nested and direct-child presets, native hook directory opening and E447, CI review fields, lookalike paths and counted fallback.
- [x] 1.3 Document registry navigation in Vim help and check its example against the headless fixture.

## 2. Skill and rule frontmatter

- [x] 2.1 Add failing cases for SKILL.md, .md and .mdc rule buffers. Cover both spellings, precedence and null fallback, adjacent built-in and native hooks, quoted spans, malformed headers, fenced examples, commands and agents.
- [x] 2.2 Register the source filetypes and adapt frontmatter selections to the effective preset root. Verify exact hint ranges, local and external destinations, sibling-name lookup, ambiguous globs and counted fallback through the headless cases.
- [x] 2.3 Update the README matcher table and Vim help with the supported sources and a native hook example. Verify the documented path opens from skill frontmatter.

## 3. Integration

- [x] 3.1 Run make format, make lint and make test. Confirm the full suite passes, including lazy-loading and existing aisuite.yaml cases.
