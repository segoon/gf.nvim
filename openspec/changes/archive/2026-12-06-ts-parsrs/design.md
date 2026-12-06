# Design

## Context

Parser access occurs in gf/context.lua, the ya.make and schema-reference matchers, and the shared JSON/YAML format helper. A destination document can require a different grammar from the source.

## Goals / Non-Goals

Preserve the original gf invocation during synchronous provisioning. Keep optional yamake and injected languages outside the managed installation list. Hint mode may still explain a missing required yamake grammar.

## Decisions

- Validate the option before changing configuration. Run eager provisioning during setup, which lazy.nvim can defer until the first gf.
- Share a grammar availability check across source and destination lookups. Distinguish an absent grammar from a missing syntax node, a parse failure or an unrelated buffer language. Preserve each caller's existing fallback.
- For the initial installer, target the synchronous TSInstallSync command from an independently configured nvim-treesitter master installation on Neovim 0.11. Probe for the command only when installation is necessary. Document this prerequisite and give an actionable diagnostic if unavailable. Passive modes and already available grammars work independently of the manager.
- Verify language loadability after installation before continuing the same call. Avoid duplicate installation attempts within one operation. Allow a later operation to retry a failure.
- Keep scheduling inside the plugin so ordinary setup and lazy.nvim share behavior. A build hook cannot implement the requested first-use timing.

## Risks / Trade-offs

Downloading and compiling can block the first keypress or setup. Synchronous completion preserves cursor context and count. The initial adapter limits automatic installation to environments exposing the supported command. Test manager integration separately from deterministic navigation fixtures.
