## Context

Discovery evaluates each declaration while scanning runtime roots. Today it requests module-only validation. The schema callback sends the current buffer and cursor to a Node adapter that also handles resources, pointer decoding and destination positions.

## Goals / Non-Goals

Keep one Lua entry file per bundled matcher and preserve the extension API. Keep syntax inspection optional and local to the matcher that benefits from it.

## Decisions

- Return metadata and a callback from each of cmake.lua, makefile.lua, schema_ref.lua and ya_make.lua. Delete their init.lua files. Keep shared tokenization and the existing schema script as support code. Resolve the script relative to its owning declaration. Load dependencies inside the callback when needed so discovery and health inspection stay cheap.
- Use ctx:parse_treesitter() only during schema dispatch. Walk from the cursor node to the containing JSON pair or YAML mapping pair and check the value range and key. Decline a definite non-reference immediately. For a confirmed reference, retain the adapter for resource bases, cross-document references and positions. For missing, erroneous or inconclusive syntax, delegate to existing recognition. Build matchers already recognize bounded variable expressions using explicit build context.
- Remove TypeScript registration and its script entirely. No LSP detection or forwarding is needed. Native gf fallback and external matcher registrations keep their existing behavior.

## Risks / Trade-offs

Discovery compiles the callback body on scan. Tests should distinguish compiling it from executing it. YAML quoting, nested pairs and flow mappings can change node shapes. Treat unknown shapes as inconclusive and test with real parsers as well as a parser-free session.
