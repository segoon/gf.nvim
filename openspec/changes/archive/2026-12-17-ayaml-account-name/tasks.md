# Tasks

## 1. Cover account navigation

- [x] 1.1 Add shared and inline runtime cases to `tests/ayaml_web_spec.lua` without service or repository context. Check exact URLs for plain and quoted names with trailing comments. Run the spec and confirm the new positive cases fail before implementation.
- [x] 1.2 Cover the unsupported selections in the delta and a different YAML filename. Verify that discovery returns no account destination.

## 2. Implement and verify

- [x] 2.1 In `lua/gf/matchers/arcadia/ayaml_web.lua`, check the final two path keys and literal absolute account value. Encode the decoded name once with `arcadia.component` and return the Arcanum URL locally. Run the focused spec and confirm all cases pass.
- [x] 2.2 Document the supported field and an example in README.md and doc/gf.nvim.txt. Check both describe the same cursor target and destination.
- [x] 2.3 Run `make format`, `make lint` and `make test` and confirm all pass.
