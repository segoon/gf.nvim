# Tasks

## 1. Implementation and verification

- [x] 1.1 Add Compose and Taskfile headless fixtures for host-absolute paths. Cover both include forms, qualified calls, override inheritance, relative bases and excluded remote forms.
- [x] 1.2 Use host-aware absolute-path recognition in both matchers, preserving their format-specific URI and interpolation rules.
- [x] 1.3 Run the new cases on native Windows with drive-qualified fixture paths and on POSIX. Run make format, make lint and make test.

## Hosted verification

All four jobs passed for PR head `99d54c7d039c74a8275d2723f7ebf822aff3a884`, tested as merge revision `468cf88b9101d9b95180c054f9a04510ab916b38`. The native Windows full suite passed the Compose absolute inheritance and Taskfile absolute shorthand, mapping and qualified-call fixtures with default path settings. [Test matrix](https://github.com/segoon/gf.nvim/actions/runs/47686252649) · [Windows fixture results](https://github.com/segoon/gf.nvim/actions/runs/47686252649/job/146198314647)
