# Tasks

## 1. Establish the harness

- [x] 1.1 Run the existing `make test` and record results for all 14 invocations, including prerequisite failures, as the migration baseline.
- [x] 1.2 Add the minimal Plenary startup configuration and scope test globals for linting. Run one named spec headlessly and verify a missing Plenary checkout produces an actionable error and nonzero exit.
- [x] 1.3 Document checkout and parser prerequisites plus single-spec execution in contributor instructions. Run the documented single-spec command from the project root.

## 2. Migrate existing coverage

- [x] 2.1 Port registry, discovery, matcher API, syntax, health and activation checks to named cases. Run each spec independently and verify the original assertions on mappings, setup and diagnostics are represented.
- [x] 2.2 Port bundled, CMake root, Makefile and ya.make navigation checks. Run each spec independently, including parser failure, missing destination and counted fallback cases. Update contributor references to renamed files and verify they resolve.
- [x] 2.3 Wrap the lazy.nvim fixture in four named subprocess cases. Run the spec and confirm yamake, handled, counted and extension each starts with gf.nvim unloaded and reaches its expected destination.

## 3. Switch the entry point

- [x] 3.1 Point `make test` at Plenary discovery, preserve the `NVIM` override and document the full-suite command. Verify a temporary failing assertion reports its case name and makes the command exit nonzero, then remove the temporary failure.
- [x] 3.2 Run `make format`, `make lint` and `make test`. Compare the discovered coverage with the baseline and confirm all four fresh-process cases execute.

### Baseline

Nine invocations passed with the default runtime path: health, registry, discovery, matcher_api, syntax, activation, ya_make, lazy yamake and lazy counted. Five failed: bundled, cmake_root, lazy handled and lazy extension lacked the CMake parser, and makefile lacked the Make parser. After make stopped at bundled, each invocation was run independently.
