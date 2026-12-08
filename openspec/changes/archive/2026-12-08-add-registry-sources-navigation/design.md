# Design

## Context

The existing `ayaml_registry` matcher recognizes job fields in a.yaml and its templates. Project registry entries have ordinary YAML filenames. Shared navigation currently treats a directory as missing because Neovim's file readability check excludes directories.

## Goals / Non-Goals

Keep registry-specific recognition in a discoverable YAML matcher and directory handling in the dispatcher. Browser selection belongs to the user's Neovim configuration.

## Decisions

- Add `registry_sources` with its own filename scope. Broadening the existing a.yaml selector would expose unrelated job matchers to registry documents.
- Use the existing Arcadia root precedence (buffer-local source root, then the checkout marker). Check the normalized buffer path against that root's exact registry subtree, including a path component boundary. Use the YAML scalar selection helper to require a value with precisely one ancestry component, `sources`.
- Strip the optional leading slash before resolving through the Arcadia path helper, preserving its rejection of expressions and parent traversal. Return the plain resolved path so regular files also follow the existing file behavior.
- In the dispatcher, admit an existing directory for path-only results at the readability check. Use the existing literal edit command. Calling a browser directly would couple dispatch to a particular plugin.

## Risks / Trade-offs

Browser plugins can replace the directory buffer during the edit. Exercise the edit handoff with a controlled directory handler in headless tests so assertions do not depend on browser UI.
