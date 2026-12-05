# cmake-navigation Specification

## Purpose

Follow paths based on CMake's current list, source and binary directories.

## Requirements

### Requirement: Resolve the selected directory variable

The CMake matcher SHALL resolve the cursor-selected variable-qualified path against the directory identified by its variable. It SHALL decline unknown variables or unavailable context. A fully resolved missing file SHALL report E447 with the path and preserve the cursor and buffer.

#### Scenario: Included list in a different directory

- **WHEN** a module contains two quoted paths and the cursor is on either the variable or suffix of the second `${CMAKE_CURRENT_LIST_DIR}/helpers.cmake` reference in ordinary list-file context
- **THEN** gf opens helpers.cmake beside the module, even with Neovim's working directory elsewhere.

#### Scenario: Out-of-tree build

- **WHEN** current source and binary directories differ and the selected expression starts with CMAKE_CURRENT_BINARY_DIR
- **THEN** the matcher uses the known binary directory and declines if that directory is unknown.
