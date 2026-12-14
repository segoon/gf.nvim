# arcadia-config-navigation Specification

## Purpose

Follow verified field-specific destinations in Arcadia configuration files while preserving other matchers and native counted navigation.

## Requirements

### Requirement: Resolve configuration paths from their owning context
The plugin SHALL support the following positions and destinations when the cursor selects the reference. Source and build roots SHALL come from the owning buffer’s context. Directory destinations SHALL use the normal directory opener.

#### Scenario: Resolve each supported path position
- **WHEN** gf selects a reference at one of the positions below with its required context
- **THEN** it opens the corresponding destination.

| Format | Position | Destination |
|---|---|---|
| t.yaml | spec.proto_schema.path | Directory from the source root |
| Arcadia project template registry | templates[].create.path and templates[].update.path | Directory relative to devtools/ya/handlers/project/templates/templates.yaml |
| recipe-config.yml | Source key of context.<name>[] | arcadia:// from source root or build:// from known build root |
| codegen-module.yaml | Top-level plugin path key | Plugin directory from the source root |
| codegen-module.yaml | external-includes[] and recurse[] under taxi/tplatform/uservices/plugins/ya-make | Source-root file and module-relative directory respectively |
| idp.yaml | schema property $ref matching #/infra/idp/refs/<name> | Source-root infra/idp/refs/<name>.yaml |
| Mobile-bootstrap idp.yaml | schema.properties.arcadia_path.default with x-format arcadia-path | Source-root directory, including slash-prefixed form defaults |

#### Scenario: Source and build copies have the same suffix
- **WHEN** a recipe lists arcadia://tool/data and build://tool/data and both roots are known
- **THEN** each source key opens the file under its own root and its destination value receives no recipe match.

#### Scenario: IDP reference resembles a JSON Pointer
- **WHEN** gf selects #/infra/idp/refs/IDPApplication at the supported form position
- **THEN** it opens infra/idp/refs/IDPApplication.yaml under the checkout; ordinary local JSON Pointers elsewhere retain their existing handling.

#### Scenario: Unrelated template registry
- **WHEN** another templates.yaml contains the same create.path text as the Arcadia registry
- **THEN** the registry-specific matcher declines.

### Requirement: Follow AI Suite configuration references
For aisuite.yaml the plugin SHALL resolve the following fields using the checkout owning the buffer. It SHALL accept canonical absolute and home-based file:// references for local parents, rules and skills.

#### Scenario: Parent preset lookup
- **WHEN** the cursor selects a scalar extends value or one of its list items
- **THEN** gf opens the registry preset at ai/artifacts/presets/<name>.yaml first, then an explicitly named checkout-relative *.aisuite.yaml when appropriate. A canonical file:// parent opens its named file directly.

#### Scenario: Rule and skill selection
- **WHEN** gf selects a rules[] file or directory or a skills[] entry identifying a single local skill
- **THEN** it opens the named rule file with its supplied .md or .mdc extension, the named rule directory, or the skill’s SKILL.md, respectively.

#### Scenario: Glob ambiguity
- **WHEN** a rule or local skill glob has exactly one qualifying target
- **THEN** gf opens that file or skill entrypoint. Zero or multiple matches decline and preserve counted native fallback.

#### Scenario: Native hook target
- **WHEN** gf selects hooks.aisuite[].path on a native hook entry
- **THEN** it opens the Arcadia-relative build-target directory containing ya.make. Selecting the handler name or a built-in hook without a path yields no native-hook match.

### Requirement: Resolve known external destinations
The plugin SHALL offer the established ABC service page for t.yaml meta.service and clownductor_service_info.yaml duty.abc_slug. It SHALL open the UPlatform project catalog page for Clownductor clownductor_project. It SHALL open literal HTTP(S) links in Tasklet meta.doc_link.url and meta.support_links[].url. An aisuite.yaml skills[] scalar of the form skillstore://<plain-name> SHALL open https://skillstore.yandex-team.ru/skills/<plain-name>.

#### Scenario: Navigate from a service alias
- **WHEN** gx follows an aliases[].name value
- **THEN** the plugin opens the alias application in IDP.
- **WHEN** gx follows duty.abc_slug at the top level, under service, or inside an alias
- **THEN** the plugin opens the corresponding ABC service page.

#### Scenario: Select a Tasklet support URL
- **WHEN** the cursor selects a quoted support URL containing a query and fragment
- **THEN** gf passes the complete decoded URL to the normal URL opener.

### Requirement: Decline unresolved positions and preserve discovery
Each new matcher SHALL advertise precise spans for eligible references and silently decline unrelated fields, missing context, unsupported schemes and unresolved substitutions. A fully determined missing filesystem destination SHALL receive the existing handled missing-path error. Existing a.yaml service, includes, task, needs and flow navigation SHALL remain available.

#### Scenario: Unknown namespace and build root
- **WHEN** the user types 2gf on i.yaml namespace or on a recipe build URI without a build root and all matchers decline
- **THEN** native gf receives the original count.

#### Scenario: Known path is missing
- **WHEN** a supported Tasklet schema path resolves under a known checkout but the directory is absent
- **THEN** the plugin reports E447 with the resolved path and preserves the cursor.

#### Scenario: Discovery and selection agree
- **WHEN** a recipe entry contains a quoted source key and a destination value
- **THEN** its navigation hint covers only the source key content and gf on that span follows the same source.


### Requirement: Resolve Clownductor database links

The plugin SHALL open the logical database in IDP for uplatform_db_name and the YC cluster root page for clusters[].cluster_name.

#### Scenario: Look up a cluster on activation
- **WHEN** gx follows an MDB cluster name
- **THEN** it queries UPlatform for that service and exact cluster name and opens the destination only for a unique matching database type and cluster.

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
