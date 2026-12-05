# Tasks

## 1. Resolve and document CMake directories

- [x] 1.1 Add failing headless checks with distinct list-file and working directories. Keep a same-named decoy in the window-local working directory and exercise top-level and function/macro references, a stale override, and E447 for a missing resolved target.
- [x] 1.2 Use the current file’s parent for all eight supported directory variables, including PROJECT_SOURCE_DIR and PROJECT_BINARY_DIR. Test each variable with distinct file, working and configured directories, and test silent decline for an unnamed buffer. Remove the scope scan and obsolete cmake_list_dir, cmake_source_dir and cmake_binary_dir lookups.
- [x] 1.3 Keep the lazy-loading fixture’s working directory distinct from the CMake file’s directory and verify handled first-keypress navigation and counted native fallback.
- [x] 1.4 Document all nine variables and their bases in README and indexed help. Explain the file-relative navigation heuristic and migration from the three removed settings.
- [x] 1.5 Query the cmake executable in script mode only for a selected CMAKE_ROOT path. Use a counting test executable to verify zero calls during setup, registry inspection, health checks and unrelated jumps (including a neighboring CMAKE_ROOT reference), one call for the first selected reference and reuse for subsequent selections. Cover missing executables, unsuccessful probes and navigation without CMakeCache.txt.

## 2. Verify integration

- [x] 2.1 Run make format, make lint, make test and strict OpenSpec validation.
