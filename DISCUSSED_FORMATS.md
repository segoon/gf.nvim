# Configuration formats for gf.nvim

The strongest first candidates are GitHub Actions workflow job dependencies, Docker Compose service dependencies, and Gradle version catalog references. Each turns a short name under the cursor into a precise declaration in the current file. CMake Presets and Cargo workspaces offer particularly useful cross-file jumps.

This survey screens 100 application-level configuration formats across JSON, YAML, and TOML. The numbers identify entries. There is no verified adoption ranking across all three syntaxes. Filename variants with the same semantics count once. Distinct tool configurations can share a container such as pyproject.toml. JSONC is called out where common editor and build configurations require it. Schema catalogs help identify formats, while published frequency studies cover narrower populations. [SchemaStore catalog](https://www.schemastore.org/api/json/catalog.json) · [Taplo catalog](https://taplo.tamasfe.dev/schema_index.json) · [Dotfile frequency study](https://martina.lindorfer.in/files/papers/dotfiles_msr23.pdf#page=4)

## Priority candidates

| Priority | Format | Cursor example and destination | Resolution boundary |
|---|---|---|---|
| 1 | GitHub Actions workflow | In `needs: [lint, build]`, open the declaration of the job under the cursor. A job-level local `uses` opens a reusable workflow relative to the repository root. | Recognize the workflow directory. Step-level `uses` follows action resolution rules. [Workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax) |
| 2 | Docker Compose | Follow a service name from either the array or mapping form of `depends_on` to `services.<name>`. With `extends: {file: common.yml, service: web}`, open the declaration of `web` in the specified file. | Start with same-file declarations. An override opened alone may lack the base file needed for path resolution. [Service reference](https://docs.docker.com/reference/compose-file/services/) · [Multiple-file paths](https://docs.docker.com/compose/how-tos/multiple-compose-files/extends/) |
| 3 | Gradle version catalog | Follow `version.ref = "kotlin"` to the alias in `[versions]` and bundle members to aliases in `[libraries]`. | Both destinations are in the current TOML document. Recognize dotted keys, inline tables, and array elements. [Version catalogs](https://docs.gradle.org/current/userguide/version_catalogs.html) |
| 4 | CMake Presets | Follow `configurePreset` to a configure preset and `inherits` to a preset of the same kind. | Restrict lookup to visible files and the expected preset kind. Different kinds can share a name. [Presets manual](https://cmake.org/cmake/help/latest/manual/cmake-presets.7.html) |
| 5 | Cargo manifest | Follow `serde = { workspace = true }` to the workspace dependency declaration. Open a path dependency's Cargo.toml. | Honor explicit `package.workspace`. The nearest manifest is often the current member. [Cargo workspaces](https://doc.rust-lang.org/cargo/reference/workspaces.html) |
| 6 | Taskfile | Follow `task: docs:build` via `includes.docs` to `tasks.build` in the included Taskfile. Follow local task dependencies directly. | Start with literal task names and explicit local includes. The include key supplies the namespace. [Includes](https://taskfile.dev/docs/guide/includes) · [Schema](https://taskfile.dev/docs/reference/schema) |
| 7 | Kustomization | Follow a base directory to its Kustomization. In a generator entry such as `app.conf=config/prod.conf`, open the source after the equals sign. | Distinguish files, directories, inline patches, and remote bases. [Kustomize guide](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/) |
| 8 | GitLab CI | Follow `extends: .build` to the hidden job. Follow `!reference [.build, script]` to the nested key. | Begin in the current document. Cross-file lookup requires include and override semantics when definitions overlap. [Configuration reuse](https://docs.gitlab.com/ci/yaml/yaml_optimization/) |

## Survey inventory

The remaining entries are leads for format-specific investigation. A glob, generated path, or runtime identifier may have no unique source destination.

### CI, automation, and deployment

| ID | Format | Reference and destination |
|---:|---|---|
| 1 | GitHub Actions workflow | Job dependencies point to jobs. Local reusable workflow calls point to repository-root-relative files. |
| 2 | GitHub action manifest | JavaScript action entry points in runs.main, pre, and post point to files beside action.yml. |
| 3 | GitLab CI | extends and !reference point to jobs or nested job keys. |
| 4 | CircleCI | Workflow job invocations, reusable commands, and named executors point to their respective declaration maps. |
| 5 | Azure Pipelines | Local templates point to YAML files. Literal dependsOn entries identify stages or jobs in scope. |
| 6 | Bitbucket Pipelines | Step aliases point to YAML anchors. Named services point into definitions.services. |
| 7 | Buildkite pipeline | depends_on identifies a step by key. Dynamic uploads can supply additional steps. |
| 8 | Tekton Pipeline | runAfter identifies a sibling task. Resolving taskRef.name requires a known Task resource source. |
| 9 | Argo Workflows | A step or DAG task's template name identifies an entry in spec.templates. |
| 10 | Argo CD Application | Source paths and Helm value files need a checkout matching the repository and revision. |
| 11 | AWS CodeBuild buildspec | Cache and artifact paths commonly denote patterns or generated output. Low value for a single-file jump. |
| 12 | AWS CodeDeploy AppSpec | A lifecycle hook location identifies a script in the deployment revision. |
| 13 | AWS SAM | A local DefinitionUri identifies an API definition. CodeUri may identify a directory with several handlers. |
| 14 | CloudFormation | Ref identifies a parameter or resource. Fn::GetAtt identifies a resource. Pseudo-parameters require separate handling. |
| 15 | Serverless Framework | `${file(./env.yml):stage}` identifies the stage value inside env.yml. |
| 16 | Skaffold | A local requires.path identifies another Skaffold config. Literal manifests identify files. |
| 17 | Helmfile | Bases, local values files, and nested helmfiles resolve from the declaring state. |
| 18 | Helm Chart.yaml | A file:// dependency repository identifies a directory containing the dependency's Chart.yaml. |
| 19 | Docker Compose | Service, network, volume, config, and secret references point into distinct declaration maps. |
| 20 | Kustomization | A base directory identifies a Kustomization. Generator key=path entries identify source files. |

### Build systems, packages, and workspaces

| ID | Format | Reference and destination |
|---:|---|---|
| 21 | Taskfile | Namespaced task calls identify an included Taskfile and a task within it. |
| 22 | CMake Presets | Inheritance, configurePreset, and workflow steps identify typed presets. |
| 23 | Cargo manifest | Inherited dependencies point to workspace declarations. Path dependencies point to manifests. |
| 24 | Cargo config.toml | An explicitly local build.rustc-wrapper identifies a wrapper file when Cargo's path base is known. |
| 25 | npm package.json | bin, literal exports branches, and local imports targets identify package-relative files. |
| 26 | pnpm-workspace.yaml | Catalog references identify dependency declarations. A workspace glob may match several packages. |
| 27 | Deno config | Local imports targets identify modules. Workspace members can have their own config files. |
| 28 | TypeScript project config | A project reference directory implies tsconfig.json. Local extends identifies a base config. Support JSONC. |
| 29 | Nx project.json | Target dependencies identify project targets. Selectors can cover several dependency projects. |
| 30 | Turborepo turbo.json | package#task identifies a package task. A dependency such as ^build can fan out. |
| 31 | Gradle version catalog | Version aliases point into versions. Bundle members point into libraries. |
| 32 | Dart pubspec | A path dependency identifies a package directory containing pubspec.yaml. |
| 33 | Julia Project.toml | A local sources path identifies the dependency project. |
| 34 | Composer composer.json | Path repositories identify package manifests. PSR-4 prefixes identify source directories. Wildcards may match multiple packages. |
| 35 | Conda environment.yml | Package names usually identify registry packages. A pip requirement can contain a local project path. |
| 36 | Pixi manifest | Task dependencies identify task definitions within the applicable feature or environment. |
| 37 | mise config | Task dependencies identify configured or file-based tasks. Definitions can span directories. |
| 38 | Bun bunfig.toml | A literal preload path identifies a module. Package specifiers require module resolution. |
| 39 | Lerna config | Package globs commonly select multiple manifests, limiting single-destination navigation. |
| 40 | Angular workspace | A buildTarget such as app:build:production identifies a project, target, and named configuration. |

### APIs, schemas, infrastructure, and observability

| ID | Format | Reference and destination |
|---:|---|---|
| 41 | OpenAPI | Local pointer-based $ref is covered. A Link Object's operationId could identify an operation declaration. |
| 42 | JSON Schema | Local pointer-based $ref is covered. A plain-name fragment could identify a declared $anchor. |
| 43 | AsyncAPI | Local $ref forms may overlap existing behavior. Verify coverage and semantics by AsyncAPI version. |
| 44 | Redocly config | An API alias can lead to its configured root specification. |
| 45 | Spectral ruleset | Local extends identifies a ruleset. A custom function can resolve under the configured function directory. |
| 46 | GraphQL Config | A singular local schema or documents entry identifies a file. URLs and globs need different handling. |
| 47 | Buf module config | A local modules entry identifies a module directory, often without a unique destination file. |
| 48 | Buf generation template | An explicitly path-qualified local plugin identifies an executable. |
| 49 | Kubernetes resource manifest | A configMapKeyRef identifies a ConfigMap and key given the namespace and a known manifest set. |
| 50 | Kubeconfig | A context's cluster and user identify named entries. Merged configs require source provenance. |
| 51 | OpenTelemetry Collector | A pipeline component ID such as batch/fast identifies an entry in its receiver, processor, or exporter map. |
| 52 | Prometheus config | rule_files and file discovery entries identify files or globs. |
| 53 | Alertmanager config | A route receiver identifies a name in the top-level receivers list. |
| 54 | Grafana dashboard JSON | Datasource UIDs usually identify runtime objects. Dashboard-local variable definitions offer a narrower target. |
| 55 | Grafana dashboard provisioning | A provider's options.path identifies a deployment directory that may lack a checkout equivalent. |
| 56 | Traefik dynamic config | Router service and middleware names identify declarations in the applicable protocol and provider. |
| 57 | Envoy bootstrap | A static route cluster name identifies a static cluster. Dynamic discovery needs runtime state. |
| 58 | Ansible playbook | import_playbook, import_tasks, and include_tasks can identify local YAML files. Role-relative paths need role context. |
| 59 | Ansible requirements.yml | Collection and role sources commonly identify external artifacts. Local paths are a limited subset. |
| 60 | Terraform JSON configuration | A local module source identifies a directory. Terraform loads multiple files from that directory. |

### Editors, tooling, and language configuration

| ID | Format | Reference and destination |
|---:|---|---|
| 61 | VS Code launch.json | preLaunchTask identifies a task label in tasks.json. A compound member identifies a launch configuration. Support JSONC. |
| 62 | VS Code tasks.json | dependsOn identifies a task label. Detected tasks and multi-root workspaces complicate lookup. |
| 63 | VS Code workspace | Folder paths identify directories. Named roots supply context for references in related configs. |
| 64 | Dev Container config | dockerComposeFile identifies a file. service identifies a declaration inside the Compose project. Support JSONC. |
| 65 | Chrome extension manifest | Content scripts, background service workers, and popups identify extension-root files. |
| 66 | Web app manifest | Icon URLs and start_url need the serving layout to identify a local project file. |
| 67 | Biome config | Local extends identifies a base config. The special root form needs project-root discovery. |
| 68 | Legacy ESLint config | Local extends identifies a file. Shareable configs require ESLint package naming rules. |
| 69 | Babel JSON config | Local extends identifies a base file. Plugins and presets also have package naming conventions. |
| 70 | SWC config | A literal plugin path identifies a module. Ordinary transform options offer few targets. |
| 71 | Stylelint config | Local extends identifies a file. A package preset needs installed-package resolution. |
| 72 | Prettier config | A local plugin path identifies a file. Most options are scalar preferences. |
| 73 | markdownlint-cli2 config | Local custom rules and configuration modules identify files. |
| 74 | yamllint config | Local extends identifies a base file. Built-in presets lack a project file. |
| 75 | Ruff config | extend identifies a parent config in standalone TOML or the tool.ruff table of pyproject.toml. |
| 76 | mypy in pyproject.toml | files contains paths or patterns. Module overrides usually identify import names. |
| 77 | Pyright config | Local extends identifies a base config. stubPath identifies a directory. |
| 78 | Python packaging metadata | project.readme can identify a file. Script entry points identify a module and callable given the package layout. |
| 79 | uv config | A path source identifies a local project. A workspace dependency can identify a member manifest. |
| 80 | Poetry config | A dependency path identifies an artifact or project. Package include and from fields jointly identify source locations. |

### Documentation, data projects, hosting, and application configuration

| ID | Format | Reference and destination |
|---:|---|---|
| 81 | MkDocs | A nav page resolves under docs_dir. INHERIT identifies a parent config. |
| 82 | Jekyll config | Collections, layout directories, and include/exclude patterns rarely identify a precise file. |
| 83 | Hugo config | A module mount source identifies a project path when the mount belongs to the local project. |
| 84 | mdBook book.toml | Additional HTML stylesheets and scripts identify book-relative assets. |
| 85 | Quarto project config | A literal chapter or sidebar entry identifies a document in the project. |
| 86 | Read the Docs config | Sphinx and MkDocs configurations and requirements entries identify repository-relative files. |
| 87 | dbt project config | Model and seed paths identify directories. Resource configuration keys need dbt's project layout. |
| 88 | dbt properties YAML | A model name can identify a SQL or Python model when package and model version are known. |
| 89 | Databricks bundle config | Includes identify resource files. A resource substitution can identify a named job declaration. |
| 90 | Home Assistant config | !include identifies one YAML file. Directory-merge tags designate multiple inputs. |
| 91 | Netlify config | Functions and publish directories resolve under the effective base. Publish output can be generated. |
| 92 | Vercel config | A literal function key can identify a source file. Route destinations often identify deployed URLs. |
| 93 | Cloudflare Wrangler config | main identifies a worker entry point. A named environment can identify an environment table in context. |
| 94 | Fly.io config | An explicit build dockerfile identifies a file when the build context is known. |
| 95 | Render Blueprint | fromService.name can identify a service declared in the same blueprint. |
| 96 | Firebase config | Firestore rule and index definitions and Storage rule settings identify configured files. |
| 97 | DVC pipeline | Stage dependencies and outputs resolve relative to the stage's wdir. |
| 98 | pre-commit config | A hook ID identifies a declaration if its manifest is available. Remote repositories limit local resolution. |
| 99 | Dependabot config | A directory identifies a repository location. The ecosystem determines candidate manifests. |
| 100 | Renovate config | A repository-local preset can identify a preset file given host, repository, and naming conventions. |

## Implications for matcher design

The [existing schema matcher](lua/gf/matchers/jsonschema_ref.lua) resolves a local document and locates a value inside it. The [navigation spec](openspec/specs/matchers/schema-reference-navigation/spec.md) covers same-document and cross-document JSON Pointers, array indices, escaped keys, and nested resource bases. OpenAPI operation IDs and JSON Schema anchors are separate extensions to investigate.

Scope lookup to the field under the cursor and the format's declaration namespace. A workflow job name belongs to one workflow. A CMake inherited preset belongs to one preset kind and a visible include graph. A Kubernetes object name may need a namespace and a manifest set outside the buffer. Preserve native fallback when required context is missing. Once a local file destination is fully resolved, a missing file is a handled error under the plugin's existing rules.

A first slice covering GitHub needs, Compose depends_on, and Gradle version.ref and bundle members would exercise array elements, mapping keys, and strings inside inline tables. CMake Presets would then exercise cross-file symbol resolution. Two further candidates illustrate complementary cases: VS Code preLaunchTask crosses between conventional JSONC files, while an OpenTelemetry component ID such as batch/fast contains a slash but names a declaration inside the configuration. [VS Code debug configuration](https://code.visualstudio.com/docs/debugtest/debugging-configuration) · [Collector configuration](https://opentelemetry.io/docs/collector/configuration/)
