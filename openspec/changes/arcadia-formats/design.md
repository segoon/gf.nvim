# Design

## Context

The dispatcher already opens paths, declarations and URLs. The built-in CI matchers handle all the a.yaml positions in this inventory. The ya_make matcher currently recognizes variable-led arguments and discovers them with the yamake grammar. New matches must also work through the discovery and activation APIs exercised by tests/bundled_spec.lua and tests/candidate_spans_spec.lua.

## Goals / Non-Goals

Keep target resolution local and deterministic. Opening a verified web destination uses the normal URL result. A namespace, generated output or runtime endpoint alone does not establish a navigation target.

## Decisions

Use the following acceptance matrix. “Root” means the source checkout owning the buffer. A build URI requires a known build root.

| Format | Accepted behavior | Deferred positions or limits |
|---|---|---|
| a.yaml | Exercise existing service, include, registry task, prerequisite and flow links as regressions | Existing matchers own those positions |
| i.yaml | Negative fixture for the namespace field | Namespace identifies infrastructure; no unique source declaration or web route established |
| t.yaml | Open ABC service, literal HTTP(S) documentation/support links and the root-relative proto schema directory | Tasklet namespace, container network and message types need separate lookup contracts |
| ya.make | Add literal PEERDIR from root, RECURSE and INCLUDE from the containing file, and SRCS for a verified module-local input | Skip modifiers, ambiguous source searches and generated sources lacking context |
| templates.yaml | In devtools/ya/handlers/project/templates/templates.yaml resolve templates[].{create,update}.path from the registry directory | Generic templates.yaml files are common |
| recipe-config.yml | Source-side context mapping keys with arcadia:// and build:// select their corresponding roots | Destination in the copied context is an output |
| codegen-module.yaml | Root-relative slash-qualified plugin keys, external-includes of the ya-make plugin from root, literal recurse entries of that plugin from the module | Other plugins define their own fields |
| clownductor_service_info.yaml | Open a literal HTTP(S) design_review URL and duty.abc_slug as an ABC service | Duty schedule names have no verified route here |
| aisuite.yaml | Follow parent presets, rule files or directories, local skill entrypoints, plain SkillStore URLs and native hook target directories | Multiple glob matches, versioned SkillStore URLs and built-in hook names decline |
| idp.yaml | Schema property refs of the form #/infra/idp/refs/<name> open infra/idp/refs/<name>.yaml; the mobile-bootstrap arcadia_path default opens its checkout directory when the form declares x-format arcadia-path | Ordinary JSON Pointer semantics remain with the schema provider |
| .yfm | Resolve docs-viewer.abc-slug via the established ABC service page | Releaser identity-to-page lookup deferred |

Use schema positions and basename or registry location as guards. Prefer the existing JSON/YAML cursor helpers for scalar keys and list items and the yamake grammar for macro arguments. Share checkout-root lookup, safe path construction and ABC link formatting where existing callers have identical semantics. Avoid a general YAML string scanner because it would claim similarly named fields in unrelated documents. For an IDP fragment that also looks like a JSON Pointer, give the verified IDP form deterministic ownership in that document.

Distinguish a missing destination with a known path (E447) from an unknown resolution base (decline). Preserve the dispatcher’s error handling and directory opener. Derive discovery spans from the same structural evidence as navigation; viewport scans must not visit other buffers, invoke external tools or perform registry-wide searches.

Evidence for the less obvious rules is in the [ya.make macros](https://a.yandex-team.ru/arcadia/docs/yateam/build/manual/common/macros.md), [template registry](https://a.yandex-team.ru/arcadia/devtools/ya/handlers/project/templates/templates.yaml), [AI Suite preset guide](https://a.yandex-team.ru/arcadia/ai/tools/aisuite/doc/presets/yamlconfig.md), [IDP refs](https://a.yandex-team.ru/arcadia/infra/idp/refs) and the [AI Suite native hook guide](https://a.yandex-team.ru/arcadia/ai/tools/aisuite/doc/hooks/native.md).

For AI Suite, resolve scalar or list parents in registry-first order, then explicit checkout paths. Accept canonical absolute or home-based file:// paths for local parents, rules and skills. Keep explicit rule extensions. Follow a unique local skill to SKILL.md and a native hook path to its build directory. Enumerate glob matches only on invocation and stop once ambiguity is established. [Preset reference](https://a.yandex-team.ru/arcadia/ai/tools/aisuite/doc/presets/reference.md)

## Risks / Trade-offs

- Common filenames or overlapping matchers could steal native gf. Test unrelated files with identical text, deferred positions and counted fallback.
- Normalizing a URI too early loses its root or double-decodes a value. Decode scalar quoting once, then dispatch by field and supported prefix.
- Named checks can imply remote requests. Verify URLs with a stubbed opener and keep fixtures self-contained.
