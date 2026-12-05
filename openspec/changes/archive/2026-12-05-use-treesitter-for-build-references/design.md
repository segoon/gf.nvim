# Design

## Context

The completed use-file-parent-for-cmake-list-dir change supplies the CMake resolution baseline, including the eight directory variables and CMAKE_ROOT probe. Sync its delta before this change when archiving. The new CMake requirement covers recognition and composes with that baseline. The current Make spec and plugin-identity example still describe invocation-based resolution.

## Goals / Non-Goals

Keep recognition local to the two filetype providers. Existing dispatcher outcomes cover success, decline, missing destinations and counted fallback. ya.make has its own scanner.

## Decisions

- Request syntax only during matcher dispatch. Walk from the invoking byte to its containing argument so a cursor anywhere in the suffix selects the same reference. Use the actual parser language and reject inconclusive syntax for the selected expression.
- For CMake, inspect quoted and unquoted argument ranges and their leading normal variable reference. Extract the literal suffix within that argument, accounting for delimiters and byte offsets. Reject comments, bracket literals, additional expansions and globs before calling the existing path resolver.
- For Make, identify include filenames and prerequisites from their Make nodes. In assignment values and recipe commands, check the selected literal token within the syntax-delimited value or command. Recipe syntax may expose shell text as a single node or through an injection. The existing context helper reports the innermost language; consult the host make tree at the same byte where necessary. A shell parser alone cannot establish Make context. Test ordinary recipes with and without shell injection.
- Resolve Make destinations from the named source buffer in the invocation context. Return an empty result before examining paths if the make grammar or filename is missing. Remove both imports and the shared scanner after verifying parity on supported literal tokens.

## Risks / Trade-offs

- Existing tests include standalone CMake fragments and custom scratch filetypes. Use valid build-language constructs and installed grammars for positive cases. Exercise explicitly missing or unrelated syntax separately.
- A whitespace split in a broad grammar node can select a neighboring token or lose a quoted path. Assert byte ranges using multiple references, quoted spaces where supported, nested expansions and cursors just outside the token.
