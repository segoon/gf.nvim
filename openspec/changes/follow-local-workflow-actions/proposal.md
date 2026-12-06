# Proposal

## Why

A workflow can invoke an action defined alongside the project. Users reading a step currently have to find the action metadata themselves.

## What Changes

- Follow literal local action directories in step-level `uses` to their metadata file relative to the repository root.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matchers/github-workflow-navigation` gains local step-action navigation.

## Impact

GitHub workflow matcher, workflow fixtures and plugin help.
