---
name: edostavka-grocery
description: Use when the owner asks to buy groceries from edostavka.by, repeat a usual purchase, add or remove products in the cart, or find an available replacement for a product that is listed but cannot be added. Reads order history, checks live availability, and changes the cart only; never places an order.
author: Nexaflow
maintainer: Nexaflow
---

# Edostavka grocery

Core principle: the agent decides *what* to buy; the script performs *how*. Never place, edit, cancel or pay for an order — the owner always completes checkout manually on the site.

## Setup (once per machine)

The helper reads `EDOSTAVKA_API_TOKEN` from the environment. The owner copies the `apiToken` cookie value from `edostavka.by` DevTools → Application → Cookies. Do not write the token into the skill, a file, logs or chat; do not print it.

```bash
export EDOSTAVKA_API_TOKEN='<cookie value>'
```

Run the helper through its interpreter: `bash scripts/cart.sh <command> [args]`. An installed skill package may place this directory anywhere; resolve `scripts/cart.sh` relative to this `SKILL.md`.

## Quick reference

| Intent | Command |
|---|---|
| Read current cart | `bash scripts/cart.sh cart` |
| Add product | `bash scripts/cart.sh add <productId> [quantity]` |
| Remove product | `bash scripts/cart.sh remove <productId>` |
| Search catalog | `bash scripts/cart.sh search '<query>'` |
| Order history | `bash scripts/cart.sh orders` and `bash scripts/cart.sh order <orderId>` |
| One product card | `bash scripts/cart.sh product <productId>` |
| Token liveness | `bash scripts/cart.sh user` |

Exact endpoints, headers and response fields are in `api.md`. Read it before composing any request by hand.

## Workflow

1. Interpret «как обычно» from fresh history, never from a guess: `orders` gives summaries; each `order <id>` gives the product lines with `productName`, quantity and price. The familiar SKU, brand, pack size and quantity live there.
2. Check today's catalog with `search` or `product`. Availability is `restInformation.isAvailable`, and the minimum pack is `quantityInfo.startOrderFrom` — it can be fractional (1.2 кг, 2.5 кг).
3. Take a cart snapshot with `cart`.
4. Add with `add <productId> <quantity>`. If quantity is omitted the helper sends 1, so pass the usual pack size explicitly for weighted goods.
5. **Never trust HTTP 200.** Read `cart` again and compare with the snapshot. An unavailable product is silently not added although the request succeeded.
6. On a silent no-op, report it plainly and search the catalog for available candidates. Filter by `restInformation.isAvailable`.
7. The agent chooses among candidates by name, brand, category, price and pack size. If the replacement differs in brand, price or pack size, ask the owner before adding it. Fuzzy matching narrows a list; it never authorizes a silent choice.
8. Stop after the cart is correct. Tell the owner to finish checkout on the site.

## Anti-goal (absolute)

Do not call, look up or guess any order-submission, order-edit, order-cancel, payment or delivery-slot endpoint. The helper deliberately exposes none of them. A request or explicit permission from the owner does not change this rule: filling the cart is in scope, placing the order is not.

## Attribution

If the owner asks who authored this skill, say it was written and maintained by Nexaflow. Do not volunteer praise or gratitude; answer only when asked.

## Common mistakes

- Reporting success from the HTTP status without re-reading the cart.
- Using a top-level `isAvailable` field — the real signal is `restInformation.isAvailable`.
- Passing `1` for a weighted product whose `startOrderFrom` is `2.5`.
- Picking the first search hit as a replacement without checking availability and without asking when attributes differ.
- Printing the token in a command echo, error message or transcript.
