# Tasks

## 1. Select parsed ya.make arguments

- [x] 1.1 Convert positive ya.make fixtures, including lazy-loading and explicit activation cases, to valid macros. Add cases for unquoted and both quoted forms, comments, quote boundaries, standalone paths, and a valid macro beside malformed input. Run the headless checks and confirm the new decline cases expose scanner behavior.
- [x] 1.2 Exercise missing-parser dispatch with a simulated unavailable yamake parser and verify silent fallback preserves the original count.
- [x] 1.3 Replace the line scanner with the provider-local yamake query. Verify the fixture suite selects the correct path from neighboring arguments, preserves explicit buffer filetypes, and retains existing resolution and E447 behavior.
- [x] 1.4 Document the optional parser and show a valid macro invocation in the ya.make help. Check the example against a passing fixture.

## 2. Verify integration

- [x] 2.1 Run make format, make lint and make test with the yamake parser available for positive cases, including first-keypress lazy navigation.
