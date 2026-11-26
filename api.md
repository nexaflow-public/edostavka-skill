# Upstream API reference (verified 2026-11-26)

Base: `https://api2.edostavka.by/api/v2/`. Override with `EDOSTAVKA_API_BASE` for offline tests only.

Every request carries exactly these headers:

```
Accept: application/json
Content-Type: application/json
User-Agent: SiteEdostavka/1.0.0
Web-User-Agent: SiteEdostavka/1.0.0
apiToken: <cookie value>
```

401 or 403 means the copied token expired: tell the owner to refresh `EDOSTAVKA_API_TOKEN`. Do not attempt an anonymous re-login.

| Method | Path | Body | Result |
|---|---|---|---|
| GET | `basket` | — | Cart with `availableItems`, `unavailableItems`, `basketPrice` |
| POST | `basket` | `{"productId":ID,"quantityInBasket":N,"gtmItemListId":"","gtmItemListName":""}` | Cart; HTTP 200 does not prove the item landed |
| DELETE | `basket` | `{"productIds":[ID]}` | Updated cart |
| POST | `search/preview/?query=<urlencoded>` | `{}` | `products[]` with cards |
| GET | `orders` | — | `orders[]` summaries with empty `products` |
| GET | `orders/{id}` | — | Order detail with populated `products[]` |
| GET | `product/{id}` | — | Full product card |
| GET | `user/short-profile` | — | Token liveness probe |

## Fields that matter

- Availability: `restInformation.isAvailable` (boolean). There is no top-level `isAvailable` on a card.
- Remaining stock: `restInformation.deliveryCountMax`.
- Minimum pack: `quantityInfo.startOrderFrom`, with `measure` in `quantityInfo.measure`. Weighted goods use fractional values (1.2, 2.5).
- Cart quantity on a live line: `quantityInfo.quantityInBasket`; in a past order: `quantityInfo.quantityInOrder`.
- Price: `price.discountedPrice`.
- Category/brand for comparing substitutes: deepest non-empty `categoryListName` in nested `breadCrumbs`, and `subTitle`.
- Order date: `createdAt` is unix seconds.

## Silent no-op

When a listed product is unavailable, `POST basket` answers 200 but the product does not appear in `availableItems`. Always read `cart` before and after a write and compare by `productId`. Treat absence as failure, then look for an available substitute via `search`.
