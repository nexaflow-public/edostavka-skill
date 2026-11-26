#!/usr/bin/env bash
# Verifies INSTALL.md is executable by an agent: canonical URL, exact target path,
# prerequisites, token handling, verification commands and explicit boundaries.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
doc="$root/INSTALL.md"

[[ -f "$doc" ]] || { echo "FAIL: INSTALL.md missing"; exit 1; }
check() { grep -qF "$1" "$doc" || { echo "FAIL: missing [$1]"; exit 1; }; }

check 'https://github.com/nexaflow-public/edostavka-skill'
check '~/.agents/skills/edostavka-grocery'
check 'git clone'
check 'curl'
check 'coreutils'
check 'only for the local mock server'
check 'secret store'
check 'browser'
check 'clipboard'
check 'do not display'
check 'EDOSTAVKA_API_TOKEN'
check 'bash scripts/cart.sh user'
check 'bash tests/test_cart.sh'
check 'PASS'
check 'DevTools'
check 'never print'
check 'checkout'
check 'Expected:'

echo 'PASS: INSTALL.md is agent-executable'
