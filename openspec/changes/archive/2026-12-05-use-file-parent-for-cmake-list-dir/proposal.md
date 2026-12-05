# Proposal

## Why

A buffer-local list directory can become stale, and scanning for functions and macros cannot identify their runtime callers. The directory containing the current CMake file gives gf a predictable base for navigation, including inside function and macro bodies.

## What Changes

- **BREAKING** Use the current CMake file’s parent as the navigation base for `CMAKE_CURRENT_LIST_DIR`, `CMAKE_CURRENT_FUNCTION_LIST_DIR`, `CMAKE_CURRENT_SOURCE_DIR`, `CMAKE_CURRENT_BINARY_DIR`, `CMAKE_SOURCE_DIR` and `CMAKE_BINARY_DIR`. Remove the function/macro scan and the list, source and binary directory overrides.
- Apply the same file-parent rule to `PROJECT_SOURCE_DIR` and `PROJECT_BINARY_DIR`, including in nested projects and out-of-tree builds.
- Query `cmake` only when the cursor selects a supported `CMAKE_ROOT` path. Cache a successful resource directory per executable path. This works without a configured build.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cmake-navigation` defines the base directory for each supported variable.

## Impact

Update the CMake matcher, headless navigation and lazy-loading fixtures, README and indexed help. Users can remove the obsolete cmake_list_dir, cmake_source_dir and cmake_binary_dir settings.
