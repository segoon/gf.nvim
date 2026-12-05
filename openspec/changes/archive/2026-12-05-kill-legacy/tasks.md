# Tasks

## 1. Recognize local references

- [x] 1.1 Replace the parser-free success assertion with a failing silent-decline test, then implement source recognition using cursor syntax. Verify unrelated keys, non-string values, malformed documents and missing source parsers decline. Exercise continued dispatch and counted native fallback.
- [x] 1.2 Implement schema-local Lua helpers with LuaCATS annotations for decoded scalar keys, URI resolution and pointer traversal. Verify nested $id resources, escaped tokens, array indices, YAML block and flow forms and multibyte destination columns with real parsers.

- [x] 1.3 Rename the declaration and matching helper directory to jsonschema_ref and update name-based callers, registry tests, README examples and indexed help. Verify registry inspection and health list only the new schema matcher name, explicit selection works, and automatic activation covers JSON and YAML.

## 2. Resolve external targets and remove the adapter

- [x] 2.1 Add LuaCATS types and validation for path results with locate. Test locate with line alone, col alone, and both together. Verify each diagnostic names the matcher and conflicting fields before buffer loading or callback invocation.
- [x] 2.2 Load or reuse the destination buffer and call locate(bufnr) from the source window. Test positioned success, silent decline, handled error, and E447 before invocation. Document the callback contract in README and help.
- [x] 2.3 Return a schema locator that resolves the captured pointer in the supplied destination buffer. Verify mixed-format jumps, unsaved edits, empty fragments, missing-file and missing-pointer errors, and a silent decline with the destination parser unavailable.
- [x] 2.4 Delete the JavaScript adapter and its subprocess helper. Replace adapter-specific test stubs with observable matcher outcomes. Run positive schema cases with both grammars available and Node.js absent.
- [x] 2.5 Update README and indexed help with optional parser setup and mixed-format behavior. Check runtime and test instructions for obsolete Node.js, yaml v2 and NODE_PATH requirements.

## 3. Verify integration

- [x] 3.1 Run make format, make lint and make test, including the lazy.nvim first-keypress checks. Validate the OpenSpec change in strict mode.
