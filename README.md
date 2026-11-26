# edostavka-grocery

Переносимый skill для закупки продуктов с edostavka.by. Работает там, где агент умеет skills и shell: MCP-сервер и homelab не нужны.

## Установка

```bash
git clone <repo-url> ~/.agents/skills/edostavka-grocery
export EDOSTAVKA_API_TOKEN='<значение cookie apiToken с edostavka.by>'
```

`~/.agents/skills/` — кросс-рантаймный алиас, который понимают Claude Code, Codex, Copilot CLI и Gemini CLI. Можно также symlink'нуть папку в каталог скиллов конкретного агента.

Токен один раз берётся в DevTools → Application → Cookies → `apiToken` на сайте edostavka.by. Он не хранится в репозитории и не должен попадать в логи или чат.

## Проверка

```bash
bash tests/test_cart.sh
```

Тест поднимает локальный мок API и проверяет точные методы, заголовки и тела запросов. Живые запросы не делает.

## Что внутри

- `SKILL.md` — когда применять, workflow и абсолютная анти-цель (не оформлять заказ).
- `api.md` — проверенные эндпоинты, заголовки и поля ответов.
- `scripts/cart.sh` — руки: `cart`, `add`, `remove`, `search`, `orders`, `order`, `product`, `user`.

Дизайн проверен RED-GREEN: см. `tests/BL_BASELINE.md` и `tests/GREEN.md`.
