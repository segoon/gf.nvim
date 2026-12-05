# Design

## Context

The SSH origin points to segoon/neogf.nvim. The Lua entry module, provider paths, buffer variables, health discovery, help tags and lazy.nvim fixture all embed the old name. The pending desc change also names the public registry query.

## Goals / Non-Goals

Apply a mechanical rename across the live project. Keep matcher identifiers and method names such as gf() stable. Historical archived proposals describe earlier releases.

## Decisions

- Move the entry point to lua/gf.lua, the module tree to lua/gf/, and the manual to doc/gf.nvim.txt. Use gf.nvim-* for topic tags to avoid claiming Neovim's gf tag.
- Rename internal references along with public examples, including LuaCATS types, mapping descriptions, diagnostics, test variables and GF_TEST_TYPESCRIPT. Update active proposals and current specification wording where they still refer to the old plugin.
- Use GitHub's in-place repository rename so history, issues and repository identity travel together. Record the repository ID first and explicitly target the owner and repository. Update this checkout's origin using its existing SSH transport after verifying the rename.

## Risks / Trade-offs

- Existing configurations need edits. Show the new lazy.nvim spec, require path and buffer variable together in the README.
- Permissions or a taken repository name can block the hosted rename. Check both before the operation. On retry, compare the remote ID against the recorded ID before changing origin.
