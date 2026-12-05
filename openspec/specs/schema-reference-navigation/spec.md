# schema-reference-navigation Specification

## Purpose

Navigate from a local schema reference to its precise value in a JSON or YAML document.

## Requirements

### Requirement: Follow a local reference and pointer

The matcher SHALL recognize a string-valued $ref in supported OpenAPI and JSON Schema documents, resolve its local document URI against the applicable base, and move to the JSON Pointer target. It SHALL handle mapping keys, array indices, URI fragment decoding and JSON Pointer escapes. Navigation SHALL work without Node.js. Unsupported references, insufficient context and unavailable required Tree-sitter parsers SHALL cause a silent decline.

#### Scenario: Same-document escaped pointer

- **WHEN** a YAML reference contains `#/components/schemas/a~1b/properties/~0x`
- **THEN** gf lands on the value reached through keys components, schemas, a/b, properties and ~x in the current document.

#### Scenario: Cross-document array

- **WHEN** a JSON OpenAPI document references `./models.yaml#/items/0`
- **THEN** gf opens the local YAML document and lands on the first element of items.

#### Scenario: Nested schema resource

- **WHEN** a JSON Schema subschema declares a relative $id and contains a relative $ref
- **THEN** gf uses the resolved resource base at that reference, including its resource root for fragment-only pointers.

#### Scenario: Known destination is missing

- **WHEN** a resolved local document is missing or its requested pointer cannot be found
- **THEN** the matcher reports E447 for a missing file or identifies the unresolved pointer for a missing value, keeps the original position, and ends dispatch.

#### Scenario: Cursor syntax identifies an unrelated value

- **WHEN** Tree-sitter identifies the cursor inside a JSON or YAML string value belonging to a key other than $ref
- **THEN** the matcher declines silently.

#### Scenario: Parser unavailable

- **WHEN** the source document’s Tree-sitter parser is unavailable on a supported local $ref
- **THEN** the matcher returns an empty result and dispatch continues.

#### Scenario: Destination parser unavailable

- **WHEN** a parsed JSON reference points into an existing YAML file and the YAML parser is unavailable
- **THEN** the locator returns an empty result and dispatch continues silently with the source buffer and cursor still in place.
