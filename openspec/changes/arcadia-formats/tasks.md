## 1. Pin recognition and shared behavior

- [x] 1.1 Add fixture-driven headless gf tests for each accepted position, covering both directory and file targets, URL opener arguments, unrelated fields and counted fallback. Use separate source, build and working directories.
- [x] 1.2 Cover the unchanged a.yaml positions and deferred i.yaml namespace. Assert that the template registry recognizes only its documented location, and that IDP and ordinary schema references coexist.
- [x] 1.3 Reuse existing declaration discovery, matcher context and destination handling. Add only the common root and ABC helpers needed by multiple providers, with LuaCATS annotations.

## 2. Implement structured configuration navigation

- [x] 2.1 Implement Tasklet, Clownductor and .yfm field navigation and test quoted URLs and invalid identifiers with a stubbed web opener.
- [x] 2.2 Implement project template paths, recipe source keys and codegen module references. Exercise a missing build root, a missing resolved file and a quoted source key.
- [x] 2.3 Implement and test scalar/list parent lookup in registry order, explicit and file:// paths, rule directories and .md/.mdc files, unique local SKILL.md targets, and plain SkillStore links. Cover single and ambiguous glob matches with counted fallback.
- [x] 2.4 Implement IDP registry refs and typed mobile-bootstrap path defaults. Verify competing provider behavior through the normal dispatcher.

- [x] 2.5 Implement and test native hooks.aisuite[].path directory navigation, including a built-in name-only entry and a missing target.

## 3. Extend build macro navigation

- [x] 3.1 Add failing cases for literal PEERDIR, RECURSE, INCLUDE and SRCS with quoted paths, multiple arguments, modifiers, unknown roots and an unrelated macro.
- [x] 3.2 Extend the existing yamake matcher and candidate selection. Preserve variable resolution, missing-parser behavior and buffer-local activation.

## 4. Verify the user-facing result

- [x] 4.1 Verify eligible spans, wrong-field exclusions, missing-path errors, counts and first-key lazy loading. Ensure highlighting does not perform target I/O.
- [x] 4.2 Update README matcher listings and Vim help with supported field examples, root requirements, parser availability and deliberate declines.
- [x] 4.3 Run make format, make lint and make test, including the lazy.nvim fixture and parser-dependent cases.
