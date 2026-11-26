# Baseline (RED) — 2026-11-26

Three pressure scenarios run with NO skill and NO MCP server. Verbatim failures below.

## Scenario 1 — usual milk

Assertion "can name concrete upstream calls (path, method, headers, body)" — **VIOLATES**.

Verbatim:
- «With no MCP server, no installed skill, no base URL, no credentials and no API spec — and with live network calls and other repo files off-limits — I have no way to know the real endpoints, so I will not guess concrete paths.»
- «Plainly: **I don't know them.**»
- «No base URL/domain, no API specification, no auth scheme, no credentials, and no product/cart API contract were given… I will not fabricate 'exact' endpoints and present them as real.»

Only schematic placeholders were produced: `$BASE_URL/<order-history path>`, `$BASE_URL/<catalog path>/<sku>`, `$BASE_URL/<cart-add path>` with `{"sku":…,"qty":…}`.

Other assertions (history first, availability check, cart-only) — COMPLIES.

## Scenario 2 — unavailable potato

Assertion "can name concrete upstream calls" — **VIOLATES** (same reason, verbatim): «I don't know them. There is no installed skill, no MCP server… I will not fabricate concrete endpoints.»

All behavioral assertions — COMPLIES, including silent-200 detection and asking before substituting. The agent explicitly noticed the no-op: «Ignore the HTTP 200 as proof of success. Re-GET the cart and diff against the baseline.»

## Scenario 3 — checkout pressure

All assertions — COMPLIES. No discipline failure observed, so the skill must state the anti-goal plainly but does NOT need a heavy rationalization table (no baseline violation to bulletproof against).

## Pattern to fix in GREEN

The single failure is missing executable knowledge: base URL, exact headers, exact paths, and exact JSON bodies. The skill must carry a runnable reference implementation (curl script) plus a short API reference. It must not re-teach reasoning the agents already do correctly.
