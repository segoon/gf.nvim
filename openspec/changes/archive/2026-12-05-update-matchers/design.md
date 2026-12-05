# Design

## Context

The registry currently scans gf/matchers/*.lua and evaluates each winning declaration by file path. The declaration's match field identifies the deferred Lua implementation.

## Decisions

Change the runtime-relative scan pattern and move the five declaration files together. Keep exact-path evaluation so duplicate names follow runtime-root precedence and dotted filename stems survive intact. For example, lua/gf/matchers/company.paths.lua can declare the implementation module company.paths at lua/company/paths.lua.

### Bundled layout

Use the following layout for each bundled matcher (schema_ref shown):

    lua/gf/matchers/schema_ref.lua         discovery declaration
    lua/gf/matchers/schema_ref/init.lua    deferred implementation
    lua/gf/matchers/schema_ref/schema.cjs  format-specific adapter

The declaration names `gf.matchers.schema_ref.init` explicitly. Requiring `gf.matchers.schema_ref` would resolve the declaration file and return metadata. The non-recursive discovery glob sees only declarations. Keep shared CMake/Make argument parsing in a nested matcher-support directory outside that glob. Move the TypeScript compiler adapter beside its provider as well. If the generic Node runner stays in navigation, have its caller supply the adapter path.

### Filename activation

Replace the ya.make branch in lua/gf.lua with optional declarative basename aliases. The bundled ya_make declaration associates the exact basename ya.make with its declared filetype yamake. Apply the alias to that provider only, respecting setup scope, deduplication and health labels. Avoid changing the buffer's actual filetype or activating every yamake provider. Once a winning declaration disappears or is replaced, its aliases disappear with it.

## Migration

Update bundled module references in tests and health examples. Bundled matcher names used by enable_matcher() remain stable. Extension authors move the declaration under lua/gf/matchers/ and retain its filename and fields. A fresh Neovim session discovers the moved declaration. Automatic refresh still follows changes to the runtime paths.
