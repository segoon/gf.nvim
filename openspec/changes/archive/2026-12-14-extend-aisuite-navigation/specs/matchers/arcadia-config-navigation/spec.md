## ADDED Requirements

### Requirement: Follow AI Suite references across preset sources

In Arcadia, the plugin SHALL apply aisuite.yaml reference semantics to registry preset YAML under ai/artifacts/presets/ at any depth and to the effective ya.preset mapping in the opening frontmatter of SKILL.md and Markdown rule sources (.md and .mdc). Resolution SHALL use the checkout owning the buffer.

#### Scenario: Continue through a registry preset

- **WHEN** a user follows extends from aisuite.yaml into a registry preset and selects extends, a rules or skills item, or a Skillstore reference there
- **THEN** the destination and hint span follow the same rules as in aisuite.yaml, including file:// paths and unique glob resolution.

#### Scenario: Select the effective embedded preset

- **WHEN** a skill or rule begins with a closed YAML frontmatter block
- **THEN** references are eligible within the literal ya.preset key, falling back to preset under ya if the literal key is absent or null. A non-null literal value takes precedence even when both spellings appear.

#### Scenario: Follow a native hook alongside a built-in hook

- **WHEN** a registry or embedded preset has a built-in hook followed by a named native hook with hooks.aisuite[].path
- **THEN** gf on the path opens the checkout-relative build-target directory. Only the path value receives a hook hint. A missing target produces E447 with the resolved path and preserves the cursor.

#### Scenario: Decline unrelated selections

- **WHEN** the selection is in a Markdown body, an unterminated header, agent settings under ya.targets, an Arcadia CI review rule, or a lookalike registry outside the owning checkout
- **THEN** the AI Suite matcher declines and other matchers remain available. Native gf receives the original count when all decline, including for ambiguous skill or rule globs.
