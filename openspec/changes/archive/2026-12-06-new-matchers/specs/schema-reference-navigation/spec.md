## ADDED Requirements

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
