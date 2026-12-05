# Tasks

## 1. Inspect runtime configuration

- [x] 1.1 Test and implement annotated read-only snapshots for the registry and session scope. Cover callbacks, unloaded modules, empty states, explicit filetypes and the single literal wildcard.
- [x] 1.2 List active loaded buffers by number with effective group labels and explicit name= selections. Test two distinct buffers, overlapping activations and omission of inactive buffers.

## 2. Present and verify the health report

- [x] 2.1 Render Registered matchers, Filetypes and Buffers through native health reporting. Exercise the real headless command and verify the compact rows, including the default wildcard, and that deferred providers and callbacks remain untouched.
- [x] 2.2 Document the command and sample output in README.md and doc/neogf.txt. Verify help tags and run project tests, formatting and lint.
