## ADDED Requirements

### Requirement: Select the available parser installer

For missing managed grammars in automatic modes, gf SHALL select the callable Lua installer when available, otherwise use an available TSInstallSync command. It SHALL verify grammar availability before resuming navigation.

#### Scenario: Both interfaces present

- **WHEN** both installers are available and a managed grammar is missing
- **THEN** gf invokes only the Lua installer, waits with a finite timeout and continues the original operation when the grammar loads

#### Scenario: Legacy interface only

- **WHEN** the Lua installer is unavailable and TSInstallSync exists
- **THEN** gf uses the command and verifies the grammar

#### Scenario: Failure or timeout

- **WHEN** the chosen installer fails, times out or leaves the grammar unavailable
- **THEN** gf warns with the grammar and cause, preserves fallback and does not invoke another installer for that attempt

#### Scenario: Provisioning unnecessary

- **WHEN** the grammar already loads or the policy is ignore or hint
- **THEN** gf does not load or invoke an installer
