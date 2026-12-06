## 1. Policy and provisioning

- [x] 1.1 Add failing cases for default and invalid configuration, hint deduplication, available grammars and installer failure.
- [x] 1.2 Implement validated missing_parsers and an annotated shared parser acquisition helper. Add the synchronous installer adapter and verify grammar availability after each attempt.
- [x] 1.3 Integrate eager setup and on-demand lookup in cursor and destination parsing. Exercise cross-format targets and optional yamake behavior.

## 2. First-keypress behavior and documentation

- [x] 2.1 Extend tests/lazy.lua and its runner with deterministic installer fixtures for both installation modes, same-press success and counted fallback.
- [x] 2.2 Verify a real synchronous installation in an isolated Neovim 0.11 data directory with the supported manager configured.
- [x] 2.3 Document mode timing, supported grammars, installer prerequisites, blocking and failure behavior in README and Vim help.
- [x] 2.4 Run make format, make lint and make test.
