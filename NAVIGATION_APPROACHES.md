# Choosing a resolver for gf and CTRL-]

Status — preliminary comparison. No particular language server has been selected or tested.

The project currently extends Normal-mode gf. Consider two decisions independently. Which component can resolve the reference accurately? Which Neovim command should open the result and maintain navigation history?

| Question | gf.nvim matcher | Language server |
|---|---|---|
| Who understands the reference? | A bundled or configured matcher interprets the token using buffer and project context. Each supported format needs resolver logic. | An existing server can supply the answer if it understands this reference. A custom server still needs resolver logic, but can expose it to multiple editors. |
| How does gf behave? | The dispatcher owns the mapping, reports a fully resolved missing path and preserves the count on native fallback. | A Neovim integration must decide when to request a target, how to handle an empty or late response and when to run counted native gf. |
| How does CTRL-] behave? | Extending it would add a new public behavior. Define which references count as definitions and how the user returns with CTRL-T. | Definition lookup is a natural fit for declarations. Verify the actual server response and Neovim tag-stack behavior. A file link alone does not establish a definition. |
| What must be available? | The plugin, matcher context and any parser required by that matcher. | A suitable server, client attachment and project configuration. A custom server adds distribution and lifecycle work. |

## Evidence to collect

Use the same file, cursor position and expected destination for each candidate. Start with a Make CURDIR path, a local OpenAPI reference with a JSON Pointer fragment, and a plain filename exercised with counted gf. Include a resolved missing file, unavailable project context and a declaration reached with CTRL-] followed by CTRL-T.

For each run, record the fixture and cursor, key and count, expected and actual path and position, error or fallback, and return location. Identify Neovim, plugin and server versions and whether the server was attached. Link the test or reproduction. Leave untested cases open.

## Decision and OpenSpec handoff

Keep the existing gf dispatcher as the baseline. Evaluate an existing server on a concrete reference before proposing an adapter or a custom server. Revisit this recommendation if a server demonstrably improves reference coverage or another editor needs the same resolver.

When a behavior change is selected, link this comparison from its OpenSpec design.md and record the selected option and deciding evidence there. Turn observable navigation, fallback and return behavior into delta-spec scenarios. Keep benchmark results and rejected alternatives in this note or the design.
