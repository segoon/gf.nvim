# ya-make-navigation Specification

## Purpose

Let developers follow directory-variable references from ya.make files into the owning checkout or build tree.

## Requirements

### Requirement: Select the reference under the cursor

The bundled matcher SHALL register for yamake automatically, recognize files named ya.make and handle explicitly enabled buffers. With the yamake parser available it SHALL select the entire variable-qualified path under the cursor in a valid macro argument, excluding surrounding quotes. Missing parsers and positions outside argument content SHALL silently decline. A syntax error elsewhere SHALL permit selection of a valid argument.

#### Scenario: Two quoted references on one line

- **WHEN** a macro contains two quoted paths and the cursor is on either variable or the suffix of the second path `${ARCADIA_ROOT}/${MODDIR}/config file`
- **THEN** the matcher follows the second path as a single reference.

#### Scenario: Explicit scratch buffer

- **WHEN** a scratch buffer enables the yamake selector and supplies the source root for a valid macro argument
- **THEN** gf resolves the reference while preserving the scratch buffer’s filetype.

#### Scenario: Parser unavailable

- **WHEN** the yamake parser is missing and the user invokes 2gf on a macro argument
- **THEN** the matcher silently declines and native gf receives the count of two if every matcher declines.

#### Scenario: Standalone reference beside a valid macro

- **WHEN** a standalone path line produces a syntax error elsewhere in a buffer containing FILES(${CURDIR}/config)
- **THEN** the standalone path silently declines and selecting the valid macro argument still resolves config.

#### Scenario: Cursor outside the argument content

- **WHEN** the cursor is on a surrounding quote or a variable-qualified path inside a comment
- **THEN** the matcher silently declines.

### Requirement: Resolve directory variables in buffer context

The matcher SHALL expand ARCADIA_ROOT to the owning source root, ARCADIA_BUILD_ROOT to its applicable build root, MODDIR to the module path relative to the source root, CURDIR to the module source directory, and BINDIR to the module output directory. It SHALL use only the context required for the selected expression.

#### Scenario: Two worktrees with identical module paths

- **WHEN** two buffers in different worktrees reference an existing file via `${ARCADIA_ROOT}/${MODDIR}/config.yaml` or `${CURDIR}/config.yaml`
- **THEN** either spelling opens the current module's copy with Neovim's working directory held fixed.

#### Scenario: Generated file

- **WHEN** the build root and module path are known and the generated file exists
- **THEN** both `${BINDIR}/generated.h` and `${ARCADIA_BUILD_ROOT}/${MODDIR}/generated.h` open the same module output file.

### Requirement: Decline unresolved context and report missing files

The matcher SHALL decline ordinary filenames, unsupported references, and expressions lacking required context. For a fully resolved missing file it SHALL stop dispatch, preserve the current buffer and cursor, and report E447 with the resolved path.

#### Scenario: Shared include with unknown module

- **WHEN** the cursor selects `${CURDIR}/config.yaml` in a shared ya.make include whose owning module is unknown
- **THEN** dispatch continues silently to the next matcher.

#### Scenario: Native count on fallback

- **WHEN** the user types `2gf` on an ordinary filename and all matchers decline
- **THEN** native gf receives the count of two.

#### Scenario: Same-named file elsewhere

- **WHEN** the resolved file is missing and another worktree contains a same-named file on the search path
- **THEN** the matcher reports E447 for the resolved path and leaves the cursor in the original buffer.

### Requirement: Follow literal build macro paths
In a parsed ya.make macro argument the matcher SHALL open literal PEERDIR directories relative to the source root, RECURSE directories relative to the containing file and INCLUDE files relative to the including file. It SHALL open an existing unambiguous module-local SRCS input. It SHALL preserve quoted argument boundaries, variable expansion and parser-unavailable fallback. Keywords, ambiguous source searches and unsupported macro positions SHALL decline.

#### Scenario: The same spelling has two bases
- **WHEN** a module contains PEERDIR(lib) and RECURSE(lib), with lib directories at the source root and beside the module
- **THEN** gf on the former opens the root library and gf on the latter opens the module’s child directory.

#### Scenario: Literal source with spaces
- **WHEN** the user selects a quoted module-local SRCS argument with spaces
- **THEN** gf opens the complete source filename and discovery identifies the same argument content.

### Requirement: Open individual owners and subscribers
In parsed OWNER and SUBSCRIBER arguments, gx SHALL open the selected literal Staff login at https://staff.yandex-team.ru/{login}. Discovery SHALL expose the argument content as a link and decline group prefixes, expressions and comments.

#### Scenario: Mixed people and groups
- **WHEN** a parsed OWNER or SUBSCRIBER contains `alice rb:team "bob" g:team` and the user selects bob
- **THEN** gx opens Bob's Staff profile using login `bob` and only alice and bob have Staff link spans.
