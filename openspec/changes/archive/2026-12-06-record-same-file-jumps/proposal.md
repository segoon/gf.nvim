# Proposal

## Why

Following a reference to another line in the same file loses the return position. Users should be able to retrace that jump with `Ctrl-O`.

## What Changes

- Record the invoking position for successful same-file cursor jumps through the shared dispatcher.

## Capabilities

### New Capabilities

### Modified Capabilities

- `matcher-activation` gains same-file jump history semantics.

## Impact

Shared path navigation and its headless tests.
