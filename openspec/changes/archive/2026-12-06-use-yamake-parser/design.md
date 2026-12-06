# Design

## Context

The matcher already separates token selection from directory-variable resolution. Only selection requires the new parser dependency.

## Goals / Non-Goals

Keep parser selection local to the provider and preserve explicit activation in buffers whose filetype differs from yamake.

## Decisions

Request the yamake language explicitly on demand. A lookup based only on the buffer filetype can select an unrelated grammar. Treat an unavailable parser as a decline.

Use the following captures from the installed grammar. The quoted element spans its complete contents, including spaces and adjacent variable references.

```scheme
[(unquoted_argument) (single_quoted_element) (double_quoted_element)] @argument
```

Limit the search to the cursor's enclosing macro parameters and check that the capture contains its byte position using an exclusive end. Inspect local syntax for errors. Checking the document root for errors would reject valid sibling macros. Pass the selected text through the existing leading-variable check and Lua resolver.

## Risks / Trade-offs

Standalone path fixtures lose their former meaning under the grammar. Use real macro calls for positive cases and retain standalone text as a decline case. Exercise the missing-parser path independently of the developer's installed parsers.
