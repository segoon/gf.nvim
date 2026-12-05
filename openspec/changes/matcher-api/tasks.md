# Tasks

## 1. Dispatch with context and destination tables

- [x] 1.1 Test and annotate the context and three result forms. Cover multibyte columns, missing files, literal filenames, current- and cross-file positions, stubbed URL opening and failures, malformed results, and counted fallback.
- [x] 1.2 Implement core destination handling and migrate all five providers and callback fixtures. Verify the bundled navigation suite, especially pointer failure preserving the origin and terminal dispatch.
- [x] 1.3 Document the context, results, coordinates and migration examples in README and indexed help. Exercise a registered path matcher and a URL matcher.

## 2. Publish optional matcher helpers

- [x] 2.1 Test and implement annotated capture_at and expand helpers. Cover two spans, delimiter boundaries, zero matches, repeated and unknown variables, multibyte prefixes and literal percent replacements.
- [x] 2.2 Publish the X-filetype example in indexed help and README. Run it against two quoted references through public gf, including a partial substitution that must decline. Reuse helpers in bundled matchers wherever the grammar already agrees.

## 3. Expose optional cursor syntax

- [x] 3.1 Implement and annotate ctx:parse_treesitter(). Test native node, exact text, grammar, multibyte cursor coordinates, injected languages and nil for a missing parser or node.
- [x] 3.2 Verify zero parser work for setup, registry inspection, health and text-only dispatch. Count parser lookups for repeated hits and misses within one dispatch and confirm a later dispatch can retry.
- [x] 3.3 Add a matcher example to README and indexed help and exercise it with and without a parser.

## 4. Verify integration

- [x] 4.1 Run format, lint, headless tests, help tag checks and strict OpenSpec validation. Verify first-keypress lazy dispatch and registry inspection still defer matcher loading.
