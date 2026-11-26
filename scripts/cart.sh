#!/usr/bin/env bash
# Hands for the edostavka-grocery skill: exact upstream calls, no order submission.
set -euo pipefail

if [[ -z "${EDOSTAVKA_API_TOKEN:-}" ]]; then
  echo "Missing EDOSTAVKA_API_TOKEN. Copy the apiToken cookie value from edostavka.by DevTools and export it." >&2
  exit 2
fi
if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required but not installed." >&2
  exit 2
fi

BASE="${EDOSTAVKA_API_BASE:-https://api2.edostavka.by/api/v2/}"
BASE="${BASE%/}/"

request() {
  local method="$1" path="$2" body="${3-}" tmp code
  tmp="$(mktemp)"
  local args=(-sS -X "$method"
    -H 'Accept: application/json'
    -H 'Content-Type: application/json'
    -H 'User-Agent: SiteEdostavka/1.0.0'
    -H 'Web-User-Agent: SiteEdostavka/1.0.0'
    -H "apiToken: ${EDOSTAVKA_API_TOKEN}")
  [[ -n "$body" ]] && args+=(-d "$body")
  if ! code="$(curl "${args[@]}" -o "$tmp" -w '%{http_code}' "${BASE}${path}")"; then
    rm -f "$tmp"
    echo "Upstream request failed (network error). Token was not logged." >&2
    exit 1
  fi
  cat "$tmp"
  rm -f "$tmp"
  if [[ "$code" != 2* ]]; then
    echo "Upstream returned HTTP $code for $method $path." >&2
    exit 1
  fi
}

case "${1:-}" in
  cart) request GET basket ;;
  add)
    [[ $# -ge 2 ]] || { echo "Usage: cart.sh add <productId> [quantity]" >&2; exit 2; }
    qty="${3:-1}"
    request POST basket "{\"productId\":$2,\"quantityInBasket\":$qty,\"gtmItemListId\":\"\",\"gtmItemListName\":\"\"}"
    ;;
  remove)
    [[ $# -ge 2 ]] || { echo "Usage: cart.sh remove <productId>" >&2; exit 2; }
    request DELETE basket "{\"productIds\":[$2]}"
    ;;
  search)
    [[ $# -ge 2 ]] || { echo "Usage: cart.sh search <query>" >&2; exit 2; }
    # Percent-encode every UTF-8 byte with coreutils only — no python dependency.
    encoded="$(printf '%s' "$2" | od -An -v -tx1 | tr -d ' \n' | sed 's/../%&/g' | tr 'abcdef' 'ABCDEF')"
    request POST "search/preview/?query=${encoded}" '{}'
    ;;
  orders) request GET orders ;;
  order)
    [[ $# -ge 2 ]] || { echo "Usage: cart.sh order <orderId>" >&2; exit 2; }
    request GET "orders/$2"
    ;;
  product)
    [[ $# -ge 2 ]] || { echo "Usage: cart.sh product <productId>" >&2; exit 2; }
    request GET "product/$2"
    ;;
  user) request GET user/short-profile ;;
  *)
    echo "Usage: cart.sh {cart|add|remove|search|orders|order|product|user}" >&2
    exit 2
    ;;
esac
