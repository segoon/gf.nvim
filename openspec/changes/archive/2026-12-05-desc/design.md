# Design

## Context

The dispatcher already maintains registrations keyed by name, a separate dispatch order, and reconciled active names per loaded buffer. A registration stores normalized filetypes and either a callback or a deferred module name.

## Goals / Non-Goals

Provide a read-only view through ordinary Lua tables. Keep dispatch order an internal concern and keep the existing health report format.

## Decisions

- Store desc alongside match and filetypes. Validate the entire declaration before replacing a registration. A generated description based on the name would omit the information the extension author can supply.
- Copy each result record and its filetypes array. Preserve callback identity and module strings. Returning the internal table directly would allow callers to bypass configuration reconciliation.
- Use the reconciled active names for a buffer. Inferring them from its filetype would miss explicit selections and setup restrictions. Before setup or during legacy callback dispatch, a buffer query returns an empty table. An unfiltered registry query still works.
- Treat omitted filetypes as unrestricted and an empty query list as selecting nothing. Validate option names, list values and buffer handles using the existing diagnostic conventions.

## Risks / Trade-offs

- Existing custom registrations will fail until migrated. Document the required field and include a working example.
- Lua map iteration order is unspecified. Consumers can sort names for display.

## Migration Plan

Add a short description of the references followed to every bundled registration, test fixture and documented registration example. Users upgrading a custom provider add the same field on each registration or replacement.
