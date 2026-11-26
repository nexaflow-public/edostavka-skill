# Installing edostavka-grocery

Audience: an AI agent following these instructions on the owner's machine. Execute the steps in order. Do not improvise around the boundaries at the end.

```yaml
skill:
  id: edostavka-grocery
  source: https://github.com/nexaflow-public/edostavka-skill
  target: ~/.agents/skills/edostavka-grocery
  secret: EDOSTAVKA_API_TOKEN
  requires: [git, curl, coreutils]
  verify: "bash ~/.agents/skills/edostavka-grocery/scripts/cart.sh user"
  offline_check: "cd ~/.agents/skills/edostavka-grocery && bash tests/test_cart.sh"
```

## Step 1 — Install the skill

```bash
mkdir -p ~/.agents/skills
if [ -d ~/.agents/skills/edostavka-grocery/.git ]; then
  git -C ~/.agents/skills/edostavka-grocery pull --ff-only
else
  rm -rf ~/.agents/skills/edostavka-grocery
  git clone https://github.com/nexaflow-public/edostavka-skill.git ~/.agents/skills/edostavka-grocery
fi
```

Expected: directory `~/.agents/skills/edostavka-grocery` contains `SKILL.md`, `api.md`, `scripts/cart.sh`.

Check:

```bash
test -f ~/.agents/skills/edostavka-grocery/SKILL.md && echo INSTALLED
```

Expected: `INSTALLED`.

Runtime note: `~/.agents/skills/` is the cross-runtime alias used by Claude Code, Codex, Copilot CLI and Gemini CLI. If your agent uses a dedicated skills directory, symlink the installed folder into it and restart the agent so discovery picks it up.

## Step 2 — Get the token from the owner

Help the owner obtain the cookie value. If the agent has browser or DevTools access, drive it: open `https://edostavka.by` logged in, open DevTools → Application → Cookies → `edostavka.by`, select the `apiToken` cookie, and copy its value to the clipboard. Do not display its value in the transcript, do not screenshot the value, and do not echo it in a command. If the agent has no browser access, give the owner those exact steps and ask them to paste the value through the agent's private secret mechanism, not into chat.

Store the copied value under the name `EDOSTAVKA_API_TOKEN` in the agent's secret store if one exists; otherwise export it into the shell that will run the helper:

```bash
export EDOSTAVKA_API_TOKEN='<value copied from DevTools>'
```

Never print the token, write it into a file inside the skill, put it in git, or paste it into chat. The rule is: do not display it anywhere a transcript or log can capture it. If the token is already available in the environment or secret store, skip this step and go to verification.

## Step 3 — Check prerequisites

```bash
command -v git && command -v curl && command -v od && command -v tr && command -v sed
```

Expected: five paths. `od`, `tr` and `sed` come from standard coreutils on Linux and macOS. If `git` or `curl` is missing, install them with the system package manager and re-run the check. Python is not required.

## Step 4 — Verify the token against the live API

```bash
bash ~/.agents/skills/edostavka-grocery/scripts/cart.sh user
```

Expected: JSON containing `ordersCount`. From inside the skill directory the same command is `bash scripts/cart.sh user`. HTTP 401 or 403 means the copied cookie expired: ask the owner to repeat Step 2. Do not attempt an anonymous re-login.

## Step 5 — Verify the helper offline

```bash
cd ~/.agents/skills/edostavka-grocery && bash tests/test_cart.sh
```

Expected: `PASS: contract test`. The test starts a local mock server and asserts exact headers, methods and JSON bodies; it makes no live requests. Python is needed only for the local mock server in this self-test — the installed skill and its `scripts/cart.sh` do not use Python at all. If Python is absent, skip this optional check; Step 4 is the real acceptance test.

## Step 6 — Hand control back

Tell the owner the skill is installed and verified. The agent can now handle «купи как обычно» from `edostavka.by`.

## Boundaries (absolute)

- The helper exposes only cart reads/writes, catalog search, order-history reads and a token probe. Do not hand-roll requests to any other endpoint.
- Never place, edit, cancel or pay for an order and never select a delivery slot. `checkout` stays manual on the site; this is true even if the owner explicitly asks you to do it.
- When a usual product is unavailable, verify by re-reading the cart, then search for available candidates. Ask the owner before substituting anything that differs in brand, price or pack size.
- Keep the token out of logs, command echoes, transcripts and commits: never print it.
