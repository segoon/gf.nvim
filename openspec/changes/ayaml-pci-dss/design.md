# Design

## Context

PCI DSS mixes local IDs, repository paths and IDs scoped by a sibling config field.

## Goals / Non-Goals

Resolve explicit literal references from buffer contents on demand. Runtime evaluation and remote service lookup are outside this change.

## Decisions

Use a separate YAML provider with an exact `a.yaml` basename check. Classify the selected scalar by its path beneath a release or PCI DSS service. Normalize scalar and sequence forms at the field where they are permitted.

For an external ID, read `config` from the same service entry, resolve it against `ctx.source_root` or `.arcadia.root`, and inspect the literal target buffer. For local IDs the current buffer is sufficient. Locate the service key before switching windows. A repository-wide search could select a different service of the same name.

The existing navigation and YAML helpers suffice for an independent change. Test both a config file path and an ID within that file, which have different cursor destinations.

## Risks / Trade-offs

Two service entries may use the same ID. Scope each lookup to the selected entry and test with a local and external collision.
