#!/usr/bin/env bash
# The README must embed the demo image with valid Markdown syntax and a path
# that resolves on GitHub without URL escaping.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readme="$root/README.md"

line="$(grep -E '^!\[[^]]*\]\([^)]+\)$' "$readme" || true)"
[[ -n "$line" ]] || { echo "FAIL: no valid image line in README.md"; exit 1; }
grep -qF '!(docs/' "$readme" && { echo "FAIL: old inverted syntax still present"; exit 1; }

path="$(printf '%s' "$line" | sed 's/^!\[[^]]*\](\(.*\))$/\1/')"
[[ -f "$root/$path" ]] || { echo "FAIL: image path does not resolve: $path"; exit 1; }
[[ "$path" != *' '* && "$path" != *':'* ]] || { echo "FAIL: image path needs URL escaping: $path"; exit 1; }

echo "PASS: README image embeds correctly: $path"
