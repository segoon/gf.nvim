# Tasks

## 1. Arcanum service and action links

- [x] 1.1 Add failing headless navigation and discovery cases for root CI and action keys. Assert exact browser URLs for nested and root directories, unsaved service edits, missing context, unrelated files and lookalike keys.
- [x] 1.2 Implement the bundled YAML link matcher using structural key selection and repository context. Run the new cases and document the two key positions in the user guide and Vim help.

## 2. ABC role links

- [x] 2.1 Add cursor-based cases for scalar and list roles, multiple terms in a quoted item, a qualified role without a root service, a bare role, an exclusion and the reviewer fragment override. Check exact URLs and discovery spans.
- [x] 2.2 Resolve the selected term and document qualified and bare examples. Verify the role cases and the existing reviewer tag-jump tests pass.

## 3. YAV links

- [x] 3.1 Cover plain and quoted values in mappings and sequences, including ci.secret, an unrelated nested field and a secret-shaped role value. Assert fallback for keys, comments, multiline values and an embedded prefix.
- [x] 3.2 Implement document-wide secret recognition and encode the decoded value as one URL path segment. Document an example outside ci.secret and verify the navigation and discovery cases pass without service or root context.

## 4. Integration

- [ ] 4.1 Run make format, make lint and make test. Check that existing file and tag navigation tests pass alongside the new browser cases.
