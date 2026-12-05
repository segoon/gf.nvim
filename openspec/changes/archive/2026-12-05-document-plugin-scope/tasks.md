# Tasks

## 1. Add repository guidance

- [x] 1.1 Write the purpose and limitations in root `AGENTS.md`. Cover the handler/matcher split, lazy.nvim setup and first-keypress loading, initial filetype coverage, user-facing errors, and customization for a filetype or buffer. Label first-keypress loading as a requirement pending verification. Review a scoped callback example for fallthrough outside its selected buffer or filetype. Check the dispatch description against `lua/neogf.lua`, the worked ya.make example against `tests/ya_make.lua`, and the four planned matchers against the initial matcher roadmap. Verify relative links to the README and test resolve.
- [x] 1.2 Include the maintainer's four conventions and check their scope against the supplied instructions: ASCII diagrams in interactive chat, Russian for Arcanum issues/comments/replies, English for PR titles and descriptions, and prohibition of `ya make --no-locked`.
