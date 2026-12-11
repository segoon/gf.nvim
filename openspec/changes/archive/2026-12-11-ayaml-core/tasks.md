# Tasks

## 1. Registry

- [x] 1.1 Write failing headless cases for job task and version jumps, missing files, runtime labels, `dummy`, and nested input lookalikes.
- [x] 1.2 Implement registry lookup and document the registry-file destination in README and Vim help. Verify exact path and version-key position in the fixture.

## 2. Templates

- [x] 2.1 Write failing include and fragment cases using different local and template roots, tagged lists, unknown aliases and unsaved buffers.
- [x] 2.2 Implement the template provider and document both lookup roots. Run the fixture with gf on each list element and verify distinct target keys.

## 3. Flow graph

- [x] 3.1 Write failing cases for action/release flow choices, scalar/list dependencies, diff-action source pairs and shared-flow stage ambiguity.
- [x] 3.2 Implement the graph provider and document declaration scope. Verify cursor coordinates for successful jumps and counted fallback for ambiguous ones.

## 4. Integration

- [x] 4.1 Run `make format`, `make lint` and `make test` and verify the full suite passes with the new provider(s) enabled.
