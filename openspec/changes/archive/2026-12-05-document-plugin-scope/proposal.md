# Proposal

## Why

Agents adding matchers need to know what a successful `gf` jump means and when to hand control back to Neovim. The repository currently distributes that guidance across the README, matcher code, tests, and a survey of possible file types.

## What Changes

- Add a root `AGENTS.md` describing the plugin's purpose: follow project-specific file references under the cursor through opt-in, ordered Normal-mode `gf` matchers.
- Keep the core handler responsible for dispatch and filetype-specific matchers responsible for recognizing, resolving, and opening references. The default matcher list is empty. The first callback that handles a reference ends dispatch. When all decline, native `gf` receives the original count.
- Document full lazy.nvim support as an architectural requirement, including deferred loading where the first `gf` both loads the plugin and follows the reference. The README documents ordinary setup. First-keypress lazy loading still needs verification.
- Show how an ordered callback can target a custom filetype or an individual buffer and decline elsewhere.
- Explain user-facing error reporting. Use the shipped `ya.make` matcher to illustrate the limits of resolution. It expands five documented directory variables using buffer-specific context. If the selected reference needs unknown build or module context, the matcher declines. A resolved missing destination reports E447 with the resolved path and keeps the cursor in place.
- Describe initial coverage for common filetypes. Identify CMake, OpenAPI/JSON Schema, Makefile, and TypeScript as roadmap items. Link to the README for setup and the headless test for executable examples.
- Include the repository conventions supplied by the maintainer for chat diagrams, Arcanum, PR text, and build commands.

## Capabilities

This documentation-only change records current behavior and architectural requirements.

## Impact

The implementation deliverable is the repository-root `AGENTS.md`.
