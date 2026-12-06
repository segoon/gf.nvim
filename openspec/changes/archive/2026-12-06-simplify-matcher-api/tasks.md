# Tasks

## 1. Grammar-aware syntax lookup

- [x] 1.1 Extend headless syntax tests first. Cover invalid selectors, absent grammar followed by a hit, parser lookup and range parse counts, repeated hits, and host versus injected selection in either list order. Confirm the new cases expose the old API.
- [x] 1.2 Implement validated grammar selection and dispatch-local caching in lua/gf/context.lua with LuaCATS annotations. Verify syntax tests pass, including text-only and unavailable-parser cases.
- [x] 1.3 Migrate Make, CMake, schema-reference matchers and remaining test callers. Remove Make's duplicate host lookup and verify bundled navigation including recipe paths and both schema grammars.
- [x] 1.4 Remove the broad syntax pcall, both bundled get_parser wrappers and the guarded file URI conversion. Test an injected node-selection error reaching the caller, missing parsers in each lookup, and valid and malformed file references. Change the optional Bash test probe to branch on parser availability using the nonthrowing API so an unavailable grammar skips only the injected case.
- [x] 1.5 Update README.md and doc/gf.nvim.txt with the required selector, list semantics, mismatch behavior and a migration example. Check every runnable example supplies lang.

- [x] 1.6 Share the private cursor-range and node lookup with ya.make. Verify basename-only activation with empty filetype, explicit yamake filetype, missing parser and host/injection selection at a multibyte cursor position.

## 2. Matcher context conveniences

- [x] 2.1 Test ctx:capture with repeated paths, multibyte text before the cursor and a cursor between matches. Add the annotated method delegating to capture_at and verify identical results without a parser lookup.
- [x] 2.2 Use the shorthand in the README matcher example and document it alongside capture_at in Vim help. Verify the example still selects the second quoted path.

- [x] 2.3 Test named, renamed and unnamed buffer snapshots. Add the LuaCATS-annotated filename field, migrate all four bundled matchers and verify filename-independent resolution in an unnamed buffer with explicit ya.make context.
- [x] 2.4 Document the filename field and unnamed-buffer behavior in the README and Vim help. Check the example guards the field before deriving a directory.

## 3. Integration

- [x] 3.1 Run make format, make lint and make test. Verify the complete headless suite passes with the migrated API.
