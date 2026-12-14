# Proposal

## Why

Developers reading Arcadia configuration can already follow many CI references. Several destinations available in Arcanum still require copying a login, resource ID or repository path out of Neovim.

## What Changes

- Open individual owners and subscribers in Staff from parsed ya.make arguments.
- Extend a.yaml navigation to nested services, release timelines, tenant-aware CI pages, Sandbox resources, YAV fragments and additional literal task fields.
- Follow registry sources and open maintainer and Sandbox task pages throughout ci/registry.
- Defer membership resolution for review groups, including both ya.make prefixes.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matchers/ya-make-navigation` covers Staff logins.
- `matchers/ayaml-web-navigation` covers service, CI, Sandbox and YAV links.
- `matchers/ayaml-core-navigation` covers broader task-file recognition.
- `matchers/registry-sources-navigation` covers registry source and service destinations.

## Impact

The change affects Arcadia matcher declarations, buffer-local tenant context, headless navigation tests, README and Vim help. All destinations can be constructed locally.
