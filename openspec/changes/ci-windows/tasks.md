# Tasks

## 1. Share CI setup and suite discovery

- [x] 1.1 Extract the existing CI-built parser pins into one manifest. Provide native Linux and Windows build paths and verify each runner can load all required grammars plus the Markdown injection query.
- [x] 1.2 Share the Plenary directory launcher between CI and make test. Verify make test NVIM=/path/to/nvim uses the selected binary, discovers the suite and propagates a failing spec's exit status.
- [x] 1.3 Replace the draft windows-paths job with four matrix entries using shared dependency checkout steps. Validate the workflow with actionlint and check its rendered job names against the existing merge policy.

## 2. Exercise host behavior

- [x] 2.1 Port the CMake executable fixture and file-identity comparisons where necessary. Run the affected specs on both hosts and verify invocation counts, error handling and exact path-input assertions still hold.
- [x] 2.2 Verify the Windows suite uses default shellslash behavior and a real drive-qualified temporary location. Confirm both absolute-path fixture groups execute in the discovered suite.

## 3. Verify the hosted matrix

- [x] 3.1 Run format, lint and the complete suite locally, then verify all four hosted test jobs pass on the same revision. Record the Windows run URL and revision alongside the path fixture results for the pending absolute-path change.

## Hosted verification

All four jobs passed for PR head `99d54c7d039c74a8275d2723f7ebf822aff3a884`, tested as merge revision `468cf88b9101d9b95180c054f9a04510ab916b38`. The native Windows full suite passed the Compose absolute inheritance and Taskfile absolute shorthand, mapping and qualified-call fixtures with default path settings. [Test matrix](https://github.com/segoon/gf.nvim/actions/runs/47686252649) · [Windows fixture results](https://github.com/segoon/gf.nvim/actions/runs/47686252649/job/146198314647)
