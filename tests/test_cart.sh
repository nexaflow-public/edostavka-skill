#!/usr/bin/env bash
# Offline contract test for scripts/cart.sh. Starts a local mock of api2.edostavka.by
# and asserts the exact method, path, headers and body the script sends.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'kill "${pid:-}" 2>/dev/null || true; rm -rf "$tmp"' EXIT

cat > "$tmp/server.py" <<'PY'
import json, os, sys
from http.server import BaseHTTPRequestHandler, HTTPServer
log = open(os.environ["LOG"], "a")
class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def handle_one(self):
        n = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(n).decode() if n else ""
        log.write(f"{self.command} {self.path} TOKEN={self.headers.get('apiToken','')} UA={self.headers.get('User-Agent','')} WUA={self.headers.get('Web-User-Agent','')} BODY={raw}\n")
        log.flush()
        if self.path.startswith("/api/v2/basket") and self.command == "GET":
            out = {"availableItems": [], "basketPrice": {"itemsAmount": 0}}
        elif self.path.startswith("/api/v2/search/preview/"):
            out = {"products": [{"productId": 1, "productName": "Картофель"}]}
        elif self.path.startswith("/api/v2/orders") and self.command == "GET":
            out = {"orders": []}
        elif self.path.startswith("/api/v2/product/"):
            out = {"product": {"productId": 440642, "restInformation": {"isAvailable": False}}}
        elif self.path.startswith("/api/v2/basket"):
            out = {"ok": True}
        else:
            self.send_response(404); self.end_headers(); return
        data = json.dumps(out).encode()
        self.send_response(200); self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data))); self.end_headers(); self.wfile.write(data)
    do_GET = do_POST = do_DELETE = handle_one
HTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
PY

PORT=18765
LOG="$tmp/requests.log"; : > "$LOG"; export LOG
python3 "$tmp/server.py" "$PORT" & pid=$!
for _ in $(seq 1 50); do
  if python3 -c "import socket; s=socket.socket(); s.settimeout(0.2); s.connect(('127.0.0.1',$PORT)); s.close()" 2>/dev/null; then break; fi
  sleep 0.1
done

export EDOSTAVKA_API_TOKEN="fake-token-123"
export EDOSTAVKA_API_BASE="http://127.0.0.1:$PORT/api/v2/"
run() { bash "$root/scripts/cart.sh" "$@"; }

echo "== cart =="
out="$(run cart)"
echo "$out" | grep -q '"availableItems"' || { echo "FAIL cart body"; exit 1; }
grep -q '^GET /api/v2/basket TOKEN=fake-token-123 UA=SiteEdostavka/1.0.0 WUA=SiteEdostavka/1.0.0 BODY=$' "$LOG" || { echo "FAIL cart request"; cat "$LOG"; exit 1; }

echo "== add =="
run add 440642 12 >/dev/null
grep -qF 'POST /api/v2/basket TOKEN=fake-token-123 UA=SiteEdostavka/1.0.0 WUA=SiteEdostavka/1.0.0 BODY={"productId":440642,"quantityInBasket":12,"gtmItemListId":"","gtmItemListName":""}' "$LOG" || { echo "FAIL add body"; cat "$LOG"; exit 1; }

echo "== remove =="
run remove 440642 >/dev/null
grep -qF 'DELETE /api/v2/basket TOKEN=fake-token-123 UA=SiteEdostavka/1.0.0 WUA=SiteEdostavka/1.0.0 BODY={"productIds":[440642]}' "$LOG" || { echo "FAIL remove body"; cat "$LOG"; exit 1; }

echo "== search =="
run search 'картофель мытый' >/dev/null
grep -qF 'POST /api/v2/search/preview/?query=%D0%BA%D0%B0%D1%80%D1%82%D0%BE%D1%84%D0%B5%D0%BB%D1%8C%20%D0%BC%D1%8B%D1%82%D1%8B%D0%B9' "$LOG" || { echo "FAIL search encoding"; cat "$LOG"; exit 1; }
grep -qF 'BODY={}' "$LOG" || { echo "FAIL search body"; cat "$LOG"; exit 1; }

echo "== orders =="
run orders 5 >/dev/null
grep -q '^GET /api/v2/orders ' "$LOG" || { echo "FAIL orders"; cat "$LOG"; exit 1; }

echo "== product =="
run product 440642 >/dev/null
grep -q '^GET /api/v2/product/440642 ' "$LOG" || { echo "FAIL product"; cat "$LOG"; exit 1; }

echo "== search without python3 =="
mkdir -p "$tmp/client-bin"
for c in bash curl od tr sed mktemp cat rm grep; do
  p="$(command -v "$c")" || { echo "FAIL: missing $c"; exit 1; }
  ln -sf "$p" "$tmp/client-bin/$c"
done
before="$(grep -cF 'POST /api/v2/search/preview/?query=' "$LOG" || true)"
if PATH="$tmp/client-bin" bash "$root/scripts/cart.sh" search 'картофель мытый' >/dev/null; then
  after="$(grep -cF 'POST /api/v2/search/preview/?query=' "$LOG" || true)"
  [[ "$after" -gt "$before" ]] || { echo "FAIL: search did not work without python3"; exit 1; }
else
  echo "FAIL: search exited non-zero without python3"; exit 1
fi

echo "== no token =="
if (unset EDOSTAVKA_API_TOKEN; bash "$root/scripts/cart.sh" cart >"$tmp/no.out" 2>"$tmp/no.err"); then
  echo "FAIL: missing token should exit non-zero"; exit 1
fi
grep -qi 'EDOSTAVKA_API_TOKEN' "$tmp/no.err" || { echo "FAIL: no actionable token error"; cat "$tmp/no.err"; exit 1; }

echo "PASS: contract test"
