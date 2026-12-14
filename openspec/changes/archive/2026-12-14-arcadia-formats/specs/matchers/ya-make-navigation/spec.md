## ADDED Requirements

### Requirement: Follow literal build macro paths
In a parsed ya.make macro argument the matcher SHALL open literal PEERDIR directories relative to the source root, RECURSE directories relative to the containing file and INCLUDE files relative to the including file. It SHALL open an existing unambiguous module-local SRCS input. It SHALL preserve quoted argument boundaries, variable expansion and parser-unavailable fallback. Keywords, ambiguous source searches and unsupported macro positions SHALL decline.

#### Scenario: The same spelling has two bases
- **WHEN** a module contains PEERDIR(lib) and RECURSE(lib), with lib directories at the source root and beside the module
- **THEN** gf on the former opens the root library and gf on the latter opens the module’s child directory.

#### Scenario: Literal source with spaces
- **WHEN** the user selects a quoted module-local SRCS argument with spaces
- **THEN** gf opens the complete source filename and discovery identifies the same argument content.
