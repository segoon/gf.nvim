#!/usr/bin/env bash
set -euo pipefail

site="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/parser"
mkdir -p "$site"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

install_parser() {
    local lang=$1 repo=$2 revision=$3
    if nvim -u NONE -l /dev/stdin <<< "assert(vim.treesitter.language.add('$lang'))" 2>/dev/null; then
        return
    fi
    local dir="$work/$lang"
    mkdir "$dir"
    curl -fsSL --retry 3 "https://codeload.github.com/$repo/tar.gz/$revision" |
        tar -xz --strip-components=1 -C "$dir"
    local sources=("$dir/src/parser.c")
    if [[ -f "$dir/src/scanner.c" ]]; then
        sources+=("$dir/src/scanner.c")
    fi
    cc -O2 -fPIC -shared -I"$dir/src" "${sources[@]}" -o "$site/$lang.so"
}

install_parser cmake uyha/tree-sitter-cmake a3ec2b2144daf7132e7ee824d8cab9610523d10f
install_parser make tree-sitter-grammars/tree-sitter-make 70613f3d812cbabbd7f38d104d60a409c4008b43
install_parser json tree-sitter/tree-sitter-json 254c42a6476413b776221e03982ac8ae159eeb72
install_parser yaml tree-sitter-grammars/tree-sitter-yaml a1c4812a73ec5e089de8e441fdea3a921e8d5079
install_parser bash tree-sitter/tree-sitter-bash a06c2e4415e9bc0346c6b86d401879ffb44058f7

nvim -u NONE -l /dev/stdin <<'LUA'
for _, lang in ipairs({ "cmake", "make", "json", "yaml", "lua", "markdown", "bash" }) do
    assert(vim.treesitter.language.add(lang), "Cannot load Tree-sitter parser: " .. lang)
end
assert(vim.treesitter.query.get("markdown", "injections"), "Missing Markdown injection query")
LUA
