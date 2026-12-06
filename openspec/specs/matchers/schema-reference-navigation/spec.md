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

### Requirement: Follow a static schema anchor

For a local JSON Schema $ref with a valid plain-name fragment, gf SHALL resolve the decoded name to a unique $anchor in the addressed schema resource. A missing or ambiguous anchor in a known resource SHALL report the name and preserve the source position.

#### Scenario: Nested resource boundary

- **WHEN** a nested resource and its parent both declare a subschema with $anchor: item and a reference in the nested resource selects #item
- **THEN** gf lands on the anchored subschema of the nested resource

#### Scenario: Cross-file anchor

- **WHEN** a reference selects models.json#pet and the root resource defines pet
- **THEN** gf opens models.json at the anchored subschema

#### Scenario: Annotation data

- **WHEN** a schema example contains a literal object with the same $anchor as a subschema
- **THEN** only the subschema participates in lookup

### Requirement: Follow AsyncAPI local references

In AsyncAPI 2.x and 3.x JSON and YAML, gf SHALL follow local document references and JSON Pointers on Reference Object $ref values relative to the containing document, with the existing pointer decoding and missing-target behavior.

#### Scenario: AsyncAPI 2 message

- **WHEN** a channel operation's message references ./messages.yaml#/components/messages/Order
- **THEN** gf opens the local YAML file at that message

#### Scenario: AsyncAPI 3 channel

- **WHEN** an operation channel references #/channels/orders
- **THEN** gf lands on that channel in the current document

#### Scenario: Remote reference

- **WHEN** the Reference Object contains an HTTPS URI
- **THEN** the matcher declines silently
