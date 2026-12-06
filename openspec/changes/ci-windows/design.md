# Design

## Context

The Ubuntu matrix already pins Plenary and lazy.nvim, provisions missing parsers and launches Plenary directory discovery. The local Windows draft duplicates checkouts and YAML setup, selects two specs, and enables shellslash. Existing merge rules reference the three Ubuntu check names.

## Goals / Non-Goals

Exercise the complete suite at the tested minimum on Windows with a single additional job per workflow run. Retain the local make test interface and NVIM override. Branch protection and Windows stable/nightly coverage are separate decisions.

## Decisions

- Use explicit OS/version matrix entries and a distinct Windows check name. Preserve the existing Ubuntu check names and PR/master triggers. A focused job misses future matchers. A full cross-product adds two Windows runs beyond the selected coverage.
- Move the existing grammar pins into one manifest. Use native Neovim to identify its data directory and verify parser loading. Build missing parsers using the host compiler and library format. Keep platform-specific build details in bootstrap code. Reuse shared Plenary and lazy.nvim checkout steps.
- Put Plenary directory discovery in one launcher callable from both CI jobs and make test. Propagate its exit status and use the selected executable for workers and lazy.nvim subprocesses.
- Use default Windows separator behavior. Normalize both sides of file-identity assertions in shared test helpers where appropriate. Keep raw drive and separator inputs for path interpretation tests.

## Risks / Trade-offs

The CMake root fixture currently generates a shell executable, sets Unix permissions and changes PATH. Port the fixture while retaining executable selection, invocation counting and error coverage. Check failures from the whole suite for actual plugin defects before adjusting assertions. Existing optional-parser skips can remain conditional on parser availability.

## Verification

Record the tested revision and hosted Windows run URL. It can supply the pending native evidence for recognize-platform-absolute-paths only if that revision includes its implementation and both fixture groups actually pass.
