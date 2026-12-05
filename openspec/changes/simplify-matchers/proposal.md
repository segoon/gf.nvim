## Why

Each bundled matcher currently needs a declaration and a separate Lua entry point. TypeScript import resolution also duplicates language-server navigation, while schema references benefit from knowing which value contains the cursor.

## What Changes

- Define each bundled match callback directly in its discovery file. Keep module-name declarations available for extensions.
- Use cursor syntax to recognize JSON/YAML references when available. Preserve navigation on installations without parsers.
- **BREAKING** Remove the bundled TypeScript import matcher and compiler adapter. Users can use LSP navigation or register an extension.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matcher-activation` — discover inline callbacks and expose four bundled providers.
- `plugin-identity` — show bundled callbacks in health inspection.
- `schema-reference-navigation` — use optional cursor syntax for reference recognition.
- `typescript-navigation` — retire bundled alias resolution.

## Impact

Updates provider layout, discovery validation, health examples, navigation tests, contributor guidance and indexed help. Removes the TypeScript compiler dependency from the test suite. The schema adapter still needs Node.js and YAML support.
