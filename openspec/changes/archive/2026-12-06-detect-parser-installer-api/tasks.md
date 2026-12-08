# Tasks

## 1. Implementation and verification

- [x] 1.1 Extend parser policy tests with installer doubles for modern, legacy, both, neither, timeout, invocation error and post-install grammar failure. Assert passive modes and installed grammars bypass detection.
- [x] 1.2 Implement protected capability selection and bounded Lua wait in lua/gf/parsers.lua. Retain the existing legacy command path, load verification, diagnostic and retry behavior.
- [x] 1.3 Extend lazy.nvim first-keypress coverage for Lua installer success and counted fallback. Retain the legacy fixtures and run both without downloading grammars.
- [x] 1.4 Update README and help with automatic selection and failure behavior. Run make format, make lint and make test.
