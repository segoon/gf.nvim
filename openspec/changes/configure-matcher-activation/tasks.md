# Tasks

## 1. Registration and configuration

- [x] 1.1 Test and implement annotated registration and setup APIs, including replacement order, wildcard and empty scopes, both provider forms, and registrations across setup calls. Document them in Neovim help.
- [x] 1.2 Implement validation with diagnostics naming the operation, offending value and remedy. Test rejected mutations preserve configuration and mappings.

## 2. Buffer selection and enforcement

- [x] 2.1 Test and implement live enable/disable selectors, buffer zero, late registration, filetype changes, duplicate selections and wipe cleanup. Document precedence and scoped examples.
- [x] 2.2 Verify local gf installation in already-open and newly loaded buffers, exact restoration of displaced mappings, preservation of subsequent remaps, and repeated reconciliation across two buffers.

## 3. Dispatch and integration

- [x] 3.1 Implement context-aware dispatch and lazy provider loading. Test named, explicit filetype, automatic and wildcard ordering, direct invocation, early exit, and counted fallback.
- [x] 3.2 Register the bundled ya.make provider and exercise automatic filename/filetype recognition and scratch-buffer selection. Confirm the legacy factory, ordered callback lists and empty-list fallback still pass headless checks.
- [x] 3.3 Verify a real lazy.nvim first keypress for a handled reference and counted native fallback. Update README, architecture guidance and help with verified setup, defaults, and migration examples. Run project tests, formatting and lint checks.
