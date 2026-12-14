# Design

## Context

The dispatcher already distinguishes file and URL candidates. The YAML helpers expose decoded scalars, source ranges and structural paths. The ya.make matcher already locates macro arguments using the optional grammar.

## Goals / Non-Goals

Construct direct destinations locally on the existing gf and gx mappings. Group membership and its interaction model belong to a later change.

## Decisions

- Extend the existing Arcadia providers so named registrations and explicit activation keep working. Share the existing ABC URL and checkout-root helpers. A generic matcher for arbitrary YAML would lose the filename and path boundaries.
- Match complete scalar or macro argument content and preserve source byte ranges. Select direct ci.includes aliases before generic service or task fields so aliases keep their file meaning.
- Read optional tenant from vim.b[buf].gf.tenant. A checkout directory can be renamed, so inferring the repository slug from its basename would produce unreliable URLs. Percent-encode query values, path segments and fragments separately.
- Share task filename normalization with version lookup. Widen task recognition only in exact-name a.yaml. Keep existing template job rules. Resolve registry paths against the owning checkout and reuse existing literal-path guards.
- Restrict broader registry recognition to .yaml files while preserving existing project sources behavior. Keep the existing registry_sources registration. Guard web and file references by the checkout-relative registry directory.

## Risks / Trade-offs

- Broad named-field recognition can claim arbitrary job input in a.yaml. This deliberately follows Arcanum's lookup there. Cover the existing template exclusions separately.
- Lua numeric conversion can lose large Sandbox IDs. Use decoded decimal text when constructing the URL.
