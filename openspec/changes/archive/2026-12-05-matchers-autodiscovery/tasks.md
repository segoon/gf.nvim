# Tasks

## 1. Discover declarations and publish one registry

- [x] 1.1 Exercise discovery across two temporary runtime roots, dotted names, missing and malformed fields, errors during evaluation, deterministic order and explicit overrides before and after discovery.
- [x] 1.2 Implement discovery and replace the bundled table and order list with five declarations. Verify pre-setup queries and the real health report list each winner once without loading its module.
- [x] 1.3 Document the declaration and implementation paths, precedence and errors in README and indexed help. Exercise the documented company.paths example.

## 2. Refresh when visible paths change

- [x] 2.1 Implement automatic refresh for root addition, removal and reordering. Exercise loaded buffers, original mapping restoration, dormant explicit selectors, the ya.make filename shortcut and health or registry queries immediately after path changes.
- [x] 2.2 Verify a late-loaded lazy.nvim extension activates an already-open buffer without manual refresh. Exercise startup path changes, first-keypress dispatch, counted fallback, and repeated queries and dispatch with unchanged paths.
- [x] 2.3 Document refresh timing and scope in help, and verify the example by adding and removing a runtime root during one Neovim session.

## 3. Integration checks

- [x] 3.1 Run make format, make lint, make test, verify help tags and validate the change with strict OpenSpec checks.
