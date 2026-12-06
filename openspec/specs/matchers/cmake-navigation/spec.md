# cmake-navigation Specification

## Purpose

Follow paths based on CMake's current list, source and binary directories.

## Requirements

### Requirement: Resolve the selected directory variable

The CMake matcher SHALL use the current file’s parent directory for cursor-selected CMAKE_CURRENT_LIST_DIR, CMAKE_CURRENT_FUNCTION_LIST_DIR, CMAKE_CURRENT_SOURCE_DIR, CMAKE_CURRENT_BINARY_DIR, CMAKE_SOURCE_DIR, CMAKE_BINARY_DIR, PROJECT_SOURCE_DIR and PROJECT_BINARY_DIR paths in named buffers. It SHALL decline unknown variables or unavailable context. A fully resolved missing file SHALL report E447 with the path and preserve the cursor and buffer.

#### Scenario: Included list in a different directory

- **WHEN** a module contains two quoted paths and the cursor is on either the variable or suffix of the second `${CMAKE_CURRENT_LIST_DIR}/helpers.cmake` reference in ordinary list-file context
- **THEN** gf opens helpers.cmake beside the module, even when Neovim’s working directory is elsewhere.

#### Scenario: Out-of-tree build

- **WHEN** current source and binary directories differ and the selected expression starts with CMAKE_CURRENT_BINARY_DIR
- **THEN** gf resolves the suffix beside the current file, including when cmake_binary_dir points to the build tree.

#### Scenario: Function or macro with a stale override

- **WHEN** the selected list-directory reference is inside a function or macro and vim.b.gf.cmake_list_dir points elsewhere
- **THEN** gf resolves the suffix beside the file containing that body, even when the working directory and the obsolete setting point elsewhere.

#### Scenario: Project variable in an included module

- **WHEN** a named module contains a PROJECT_SOURCE_DIR or PROJECT_BINARY_DIR reference and the project source and build directories are elsewhere
- **THEN** gf resolves the suffix beside the module, even when no build has been configured.

### Requirement: Follow CMake installation resources

For a CMAKE_ROOT reference, the matcher SHALL use the resource directory reported by the cmake executable on Neovim’s PATH, including in an unconfigured project. If the executable is unavailable or the lookup yields no usable absolute directory, the matcher SHALL decline silently.

#### Scenario: Open a bundled module

- **WHEN** the cursor selects `${CMAKE_ROOT}/Modules/FindZLIB.cmake` and the project has no CMakeCache.txt
- **THEN** gf resolves the module under the resource directory reported by that executable.

#### Scenario: Unsupported root variable

- **WHEN** the cursor selects a CMAKE_SYSROOT or package-specific Foo_ROOT reference
- **THEN** the matcher declines without invoking cmake.

#### Scenario: Lazy resource lookup

- **WHEN** setup, discovery, health checks or navigation run without a cursor-selected CMAKE_ROOT path, including when a different argument on the same line contains CMAKE_ROOT
- **THEN** gf does not invoke cmake. The first selected CMAKE_ROOT path triggers the lookup and subsequent selections reuse a successful result for the same executable.

### Requirement: Select an expanding CMake argument by cursor syntax

CMake navigation SHALL require the cmake Tree-sitter parser and a cursor-selected reference with a supported leading variable and literal path suffix in a quoted or unquoted argument. Missing syntax, comments, literal bracket arguments and unsupported expressions SHALL decline silently. Only a recognized CMAKE_ROOT reference SHALL trigger its resource lookup.

#### Scenario: Neighboring arguments

- **WHEN** a command has a CMAKE_ROOT reference followed by a quoted PROJECT_SOURCE_DIR path containing spaces, and the cursor is on either the variable or suffix of the second path
- **THEN** gf resolves only the second path beside the current file, with zero cmake invocations.

#### Scenario: Literal or commented text

- **WHEN** a variable-qualified path occurs inside a literal bracket argument or bracket comment
- **THEN** the matcher declines silently.

#### Scenario: Missing CMake parser

- **WHEN** gf runs on a CMAKE_ROOT path without the cmake grammar
- **THEN** dispatch continues without invoking cmake and native gf receives the original count if all matchers decline.
