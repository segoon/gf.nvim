# Following project-specific references with gf

In a `ya.make` file, `${ARCADIA_ROOT}/some/path` names a file in the Arcadia checkout that owns the buffer. A developer reading that line should be able to press `gf` on either the variable or the path and reach the same file. Two buffers open in different worktrees can contain identical text and refer to different files.

Stock Neovim extracts a filename using `'isfname'`, searches `'path'`, tries extensions from `'suffixesadd'`, and can retry with `'includeexpr'`. Filetype plugins and local settings can already cover some references. Two difficulties remain. Punctuation can split a reference before its prefix has been interpreted. Even a perfectly ordinary filename can resolve to the wrong existing file when the surrounding tool gives it a different base directory. [Neovim file navigation](https://neovim.io/doc/user/editing/#gf)

## Existing behavior

`require("neogf").setup(opts)` maps Normal-mode `gf` to the public Lua function `require("neogf").gf()`. It calls the configured matchers in order with no arguments. A matcher can inspect the buffer and cursor, perform the jump, and return true. A false or nil result passes control to the next matcher. An error interrupts dispatch. With no match, the function runs the built-in `normal! [count]gf`, bypassing mappings and preserving the original count. The default matcher list is empty. [Implementation](lua/neogf.lua) · [Configuration](README.md)

Headless Neovim smoke checks exercised direct invocation, the mapped keypress, matcher order, early exit, and native fallback. With two directories containing a file named `target`, plain `gf` opened the first and `2gf` opened the second. These were manual checks. The project review found no checked-in automated tests or CI configuration.

## Survey of 30 file types

The examples describe common ecosystems and the information needed for a reliable jump. Their order groups similar resolution rules. It does not measure popularity or imply that each example fails under every Neovim configuration.

### Tool-defined prefixes

| # | File type | Reference | How to locate the destination |
|---|---|---|---|
| 1 | `ya.make` | `${ARCADIA_ROOT}/some/path` | Resolve from the current buffer’s Arcadia checkout. Root discovery is an open project decision. This is the motivating example. |
| 2 | CMake lists and modules | `${CMAKE_CURRENT_LIST_DIR}/helpers.cmake` | For a top-level include, use the directory of the list file containing it. [CMake](https://cmake.org/cmake/help/latest/variable/CMAKE_CURRENT_LIST_DIR.html) |
| 3 | MSBuild properties and targets | `$(MSBuildThisFileDirectory)common.props` | The property supplies the containing file’s directory and its trailing separator. [MSBuild](https://learn.microsoft.com/en-us/visualstudio/msbuild/msbuild-reserved-and-well-known-properties) |
| 4 | VS Code tasks and launch configs | `${workspaceFolder:server}/scripts/check.sh` | Find the named folder in the multi-root workspace. [VS Code](https://code.visualstudio.com/docs/reference/variables-reference) |
| 5 | Bash scripts | `"${BASH_SOURCE[0]%/*}/lib.sh"` | When the script name contains a slash, this idiom removes its last path component. Recognizing the literal idiom avoids executing shell code. [Bash variables](https://www.gnu.org/software/bash/manual/html_node/Bash-Variables.html) · [Parameter expansion](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html) |
| 6 | GNU Makefiles | `$(CURDIR)/mk/rules.mk` | Use Make’s working directory after processing `-C`. An included makefile can be elsewhere. [GNU Make](https://www.gnu.org/software/make/manual/html_node/Recursion.html) |
| 7 | Maven POM | `${project.basedir}/config/checkstyle.xml` | Resolve against the relevant Maven project, which can be a child module. [Maven](https://maven.apache.org/pom.html#Properties) |
| 8 | Apache Ant build files | `${basedir}/config/checks.xml` | Inspect the project’s base directory, which the build file may set explicitly. [Ant](https://ant.apache.org/manual/using.html#projects) |
| 9 | Nix expressions | `<nixpkgs/lib>` | Look up the named entry in the Nix search path and append the suffix. The result can be a directory. [Nix](https://nix.dev/manual/nix/stable/language/constructs/lookup-path) |

### Paths whose base depends on their use

| # | File type | Reference | How to locate the destination |
|---|---|---|---|
| 10 | GitLab CI YAML | `local: '/ci/jobs/test.yml'` | Under `include:local`, the leading slash denotes the root of the repository containing the include. [GitLab](https://docs.gitlab.com/ci/yaml/#includelocal) |
| 11 | GitHub Actions workflow | `uses: ./.github/actions/lint` | A local action is relative to the runner workspace. In a typical checkout its definition is the directory’s `action.yml` or `action.yaml`. [GitHub Actions](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#jobsjob_idstepsuses) |
| 12 | Dockerfile | `COPY scripts/start.sh /usr/local/bin/` | Resolve the source against the build context. The destination is inside the image. [Docker](https://docs.docker.com/reference/dockerfile/#copy) |
| 13 | Docker Compose YAML | `dockerfile: docker/api.Dockerfile` | The service’s build context supplies the base directory for this field. [Compose](https://docs.docker.com/reference/compose-file/build/#dockerfile) |
| 14 | Ansible role tasks | `ansible.builtin.copy: { src: app.conf, dest: /etc/app.conf }` | For a controller-side source, search the role’s `files/` and applicable task paths. The destination belongs to the managed host. [Ansible](https://docs.ansible.com/projects/ansible/latest/playbook_guide/playbook_pathing.html) |
| 15 | Protocol Buffers | `import "company/api/user.proto";` | Search the configured `--proto_path` roots in order. [Protobuf](https://protobuf.dev/programming-guides/proto3/#importing-definitions) |
| 16 | Jinja templates | `{% extends "layouts/base.html" %}` | The application’s template loader determines the search roots and their order. [Jinja](https://jinja.palletsprojects.com/en/stable/api/#loaders) |
| 17 | Django templates | `{% include "widgets/card.html" %}` | Resolve through the configured template engines, template directories, and application loaders. [Django](https://docs.djangoproject.com/en/stable/topics/templates/#template-loading) |
| 18 | Apache HTTP Server configs | `Include conf/extra/httpd-ssl.conf` | A relative include starts at `ServerRoot`, including in nested configuration files. [Apache](https://httpd.apache.org/docs/2.4/mod/core.html#include) |

### Labels, aliases, and module names

| # | File type | Reference | How to locate the destination |
|---|---|---|---|
| 19 | Bazel BUILD and Starlark files | `//tools/lint:rules.bzl` | Split package and target. A source label can open a file directly. A rule label may lead to a declaration in `BUILD` or `BUILD.bazel`. [Bazel](https://bazel.build/concepts/labels) |
| 20 | Gradle build scripts | `project(":services:api")` | Read the project mapping from the settings file, including any `projectDir` override. [Gradle](https://docs.gradle.org/current/userguide/multi_project_builds.html) |
| 21 | TypeScript | `import x from "@app/lib/x"` | Apply the active tsconfig’s `paths` mapping and module-resolution rules. [TypeScript](https://www.typescriptlang.org/docs/handbook/modules/reference.html#paths) |
| 22 | Node.js JavaScript | `import "#db/client"` | Use the nearest package’s imports map and the applicable resolution conditions. [Node.js](https://nodejs.org/api/packages.html#subpath-imports) |
| 23 | Sass stylesheets | `@use "theme/colors"` | Search relative to the stylesheet and along load paths. The file can be a partial such as `theme/_colors.scss`. [Sass](https://sass-lang.com/documentation/at-rules/use/#finding-the-module) |
| 24 | Rust source | `mod transport;` | Resolve relative to the parent module, accounting for `transport.rs`, `transport/mod.rs`, and explicit path attributes. [Rust](https://doc.rust-lang.org/reference/items/modules.html#module-source-filenames) |
| 25 | Go source | `import "example.com/acme/app/internal/log"` | Resolve the import in the active module or workspace. Its destination is a package directory which can contain several files. [Go](https://go.dev/ref/mod#resolve-pkg-mod) |
| 26 | PHP source | `use Acme\Billing\Invoice;` | Under Composer PSR-4 autoloading, match the configured namespace prefix and map the remaining class name to a PHP file. [Composer](https://getcomposer.org/doc/04-schema.md#psr-4) |
| 27 | Lua source | `require("neogf.matchers")` | Apply module search patterns. In Neovim, candidates on the runtime path include `lua/neogf/matchers.lua` and `lua/neogf/matchers/init.lua`. [Neovim](https://neovim.io/doc/user/lua/#lua-module-load) |

### References to a location inside a document

| # | File type | Reference | How to locate the destination |
|---|---|---|---|
| 28 | OpenAPI YAML or JSON | `$ref: './models.yaml#/components/schemas/User'` | Open the referenced document, then follow its JSON Pointer. A fragment alone can point into the current document. [OpenAPI](https://spec.openapis.org/oas/v3.0.3.html#reference-object) |
| 29 | JSON Schema | `"$ref": "address.json#postalCode"` | Resolve the URI against the active base, which a nested `$id` can change, then find the named anchor. [JSON Schema](https://json-schema.org/understanding-json-schema/structuring) |
| 30 | Markdown | `[install guide](../guide.md#quick-start)` | Detect the link from its label or destination, open the relative file, and locate the heading using the renderer’s anchor rules. [GitHub Markdown](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#section-links) |

## Design implications and open questions

For an initial Arcadia matcher, recognize the entire literal prefix and suffix under the cursor, excluding surrounding quotes. When a line contains two paths, the cursor position selects one. A recognized reference with a missing target should report the resolved path and count as handled, so a native search cannot silently open an unrelated file. Ordinary filenames should reach the existing fallback.

A small helper could associate a literal prefix with a resolver that receives the current buffer’s filename and returns a directory. This would cover Arcadia and similar CMake or MSBuild cases while preserving the ordered callback API for custom behavior. The outstanding Arcadia question is how to discover the root for each buffer: an ancestor marker, a checkout-aware command, or a session environment variable when its scope is known. Two open worktrees with the same relative path provide a concrete correctness check.

Two additional cases expose the limits of prefix matching. GitLab’s `include:local` needs the enclosing YAML field to interpret a leading slash. An OpenAPI pointer needs a cursor jump after opening the file. Other destinations have their own actions: a bare HTTP URL can open in a browser, while a Markdown link can open either a browser or a local file depending on its destination. A Markdown matcher can run before a bare-URL matcher so the label and destination behave consistently. These are potential matchers; the current plugin supplies the dispatch mechanism.
