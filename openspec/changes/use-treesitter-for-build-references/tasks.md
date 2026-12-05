# Tasks

## 1. CMake cursor recognition

- [x] 1.1 Add failing headless checks with real cmake syntax for two adjacent arguments, quoted spaces, cursor on variable or suffix, comments, bracket literals and unsupported suffixes. Simulate a missing parser and verify silent decline, counted fallback and zero resource probes.
- [x] 1.2 Implement CMake argument selection with LuaCATS annotations. Exercise all eight file-relative variables, resolved missing-file E447 and the existing per-executable CMAKE_ROOT cache with syntax-valid fixtures. Update README and indexed help with the parser requirement.

## 2. GNU Make cursor recognition and migration

- [x] 2.1 Add real make fixtures for include directives, prerequisites, assignment values and recipe commands. Test both cursor positions, multiple references, comments, wildcard and dynamic suffixes, and recipe syntax with and without a shell injection.
- [x] 2.2 Resolve recognized paths beside the Makefile or .mk file. Verify distinct source and invocation directories, ignored legacy overrides, silent decline for missing parser or unnamed buffer, preserved position on E447, and continued dispatch including counted fallback.
- [x] 2.3 Update README, indexed help, matcher description and contributor notes to describe file-relative navigation and removal of make_curdir. Revise explicit-activation fixtures to exercise available and unavailable Make syntax.

## 3. Remove the scanner and verify

- [x] 3.1 Delete build_reference.lua when both callers have migrated. Search runtime code for remaining imports and verify ya.make navigation still passes.
- [x] 3.2 Use a valid CMake command for lazy.nvim’s handled first keypress and run the counted fallback case. Run make format, make lint and make test with cmake and make grammars available alongside existing test dependencies. Validate the OpenSpec change in strict mode.
