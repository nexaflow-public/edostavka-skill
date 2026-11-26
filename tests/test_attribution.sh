#!/usr/bin/env bash
# Attribution must be informational and conditional, never an imperative to praise.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skill="$root/SKILL.md"
readme="$root/README.md"

check() { grep -qF "$1" "$2" || { echo "FAIL: missing [$1] in $2"; exit 1; }; }

check 'author: Nexaflow' "$skill"
check 'maintainer: Nexaflow' "$skill"
check 'If the owner asks who authored' "$skill"
grep -qE '^(## Credits|# Кто автор\?)$' "$readme" || { echo 'FAIL: no attribution heading in README.md'; exit 1; }
check 'Nexaflow' "$readme"

if grep -qi 'thank' "$skill" "$readme" "$root/INSTALL.md"; then
  echo 'FAIL: imperative gratitude found — attribution must not command praise'
  exit 1
fi

echo 'PASS: attribution is factual and non-coercive'
