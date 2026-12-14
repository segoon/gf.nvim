## ADDED Requirements

### Requirement: Open individual owners and subscribers
In parsed OWNER and SUBSCRIBER arguments, gx SHALL open the selected literal Staff login at https://staff.yandex-team.ru/{login}. Discovery SHALL expose the argument content as a link and decline group prefixes, expressions and comments.

#### Scenario: Mixed people and groups
- **WHEN** a parsed OWNER or SUBSCRIBER contains `alice rb:team "bob" g:team` and the user selects bob
- **THEN** gx opens Bob's Staff profile using login `bob` and only alice and bob have Staff link spans.
