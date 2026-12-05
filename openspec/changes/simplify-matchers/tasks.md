## 1. Simplify discovery and bundled providers

- [x] 1.1 Accept discovered inline callbacks and deferred module strings. Test registry inspection, refresh, health and first-keypress dispatch for both forms.
- [x] 1.2 Move the four retained callbacks into their declarations and delete their init.lua files. Verify discovery performs no parsing or adapter work and schema script lookup works outside the checkout.
- [x] 1.3 Remove the TypeScript provider, compiler script, compiler-specific fixtures and test setup. Verify the four remaining names and native mapping ownership in a TypeScript buffer. Exercise an externally registered matcher there.

## 2. Recognize schema references with cursor syntax

- [x] 2.1 Inspect JSON and YAML cursor syntax during schema dispatch and skip the adapter for definite non-reference values. Preserve existing recognition for unavailable or inconclusive syntax.
- [x] 2.2 Cover positive and negative cursor positions with JSON and YAML parsers, including nested and quoted keys. Exercise same-file and cross-file pointers, missing destinations and parser-free fallback.

## 3. Update documentation and verify

- [x] 3.1 Update README, indexed Neovim help and contributor notes with an inline example, retained module support, optional parsers, TypeScript migration and revised dependencies.
- [x] 3.2 Run format, lint, headless navigation and lazy.nvim tests, help-tag checks and strict OpenSpec validation.
