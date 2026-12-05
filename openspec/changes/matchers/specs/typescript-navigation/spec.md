## Purpose

Resolve aliased TypeScript imports using the configuration governing the importing buffer.

## ADDED Requirements

### Requirement: Resolve configured path aliases

The TypeScript matcher SHALL recognize an import module specifier under the cursor that matches a configured paths alias and open its resolved local file using the active project's TypeScript resolution settings. It SHALL honor inherited mappings, wildcard substitution and candidate order. Missing project context or unrelated text SHALL decline.

#### Scenario: Two projects share an alias

- **WHEN** two buffers from different projects both import `@app/lib/x` with different paths mappings
- **THEN** gf opens each importing project's own module while the editor working directory stays fixed.

#### Scenario: Ordered substitutions and inherited configuration

- **WHEN** an inherited alias has two substitutions and only the second resolves under the project settings
- **THEN** gf opens the compiler-resolved file from the second substitution.

#### Scenario: Missing aliased target

- **WHEN** a configured alias matches and the resolver exhausts its local candidates
- **THEN** the matcher reports E447 with target path information and keeps the original buffer and cursor.
