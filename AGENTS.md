# AGENTS.md — nitro-docker

> Project memory for AI coding agents (OpenCode / Codex / Cursor / Aider / Devin / Gemini CLI / etc.).
> This file is the source of truth for *how to work in this repo*. The README is for humans
> who just want to run the hotel; this file is for agents who have to change something.

---

## What this is

A Docker dev environment for an **Arcturus + Nitro React Habbo private server**, localised
for Brazilian Portuguese. The user is the maintainer of this fork and is currently iterating
on **WASD character movement** in `nitro/nitro-react` (branch `codex/wasd-character-movement`).

The hot path is: **browser → 127.0.0.1:8088 → `hotel-proxy` (nginx) → `nitro` (vite + http-servers + CMS API) and `arcturus` (emulator + NitroWebSocket)**. Everything else is supporting cast.

---

## Mental model

### Four services, all on the `nitro` Docker network

| Service        | Container              | What it runs (supervisor)                                                                                       | Host port (debug)        |
| -------------- | ---------------------- | --------------------------------------------------------------------------------------------------------------- | ------------------------ |
| `arcturus`     | `arcturus`             | `arcturus-emulator` (Java)                                                                                       | 3000 game, 3001 rcon, 2096 ws |
| `nitro`        | `nitro`                | `nitro-dev-server` (vite), `assets-http-server`, `swf-http-server`, `cms-api` (Node)                            | 1080 vite, 8080 assets, 8081 swf |
| `hotel-proxy`  | `hotel-proxy`          | `nginx:1.27-alpine` — **the only public entry point**                                                            | **8088**                 |
| `mysql`        | `mysql`                | `mariadb:10.6` with `--default-authentication-plugin=mysql_native_password`                                      | 13306                    |

### Five git submodules (do not commit inside them from the parent)

- `emulator/arcturus` — Java/Maven build of the emulator
- `nitro/nitro-react` — TS/React client (currently `codex/wasd-character-movement`)
- `nitro/nitro-converter` — SWF → nitro-asset converter
- `nitro/nitro-swf` — Morningstar SWF pack (currently `codex/nitro-swf-ptbr-gamedata`)
- `nitro/nitro-assets` — nitro-rendered assets (currently `codex/nitro-assets-ptbr`)

### Where files live

| What                                                | Where                                                                  |
| --------------------------------------------------- | ---------------------------------------------------------------------- |
| Arcturus emulator code                              | `emulator/arcturus/` (submodule)                                       |
| Arcturus build script (entrypoint)                  | `emulator/scripts/build.sh`                                            |
| Arcturus supervisor config                          | `emulator/supervisor/supervisord.conf`                                 |
| Arcturus runtime config                             | `emulator/config.ini`                                                  |
| Nitro dev server (vite) + converters                | `nitro/nitro-react/`, `nitro/nitro-converter/` (submodules)             |
| Nitro build script (entrypoint)                     | `nitro/scripts/build.sh`                                               |
| Nitro supervisor config                             | `nitro/supervisor/supervisord.conf`                                    |
| **Runtime config consumed by the client**           | `nitro/configuration/nitro-react/public/renderer-config.json`          |
| **gamedata converter config**                       | `nitro/configuration/nitro-converter/configuration.json`                |
| CMS API (Node, internal)                            | `nitro/cms-api/server.js`                                              |
| PT-BR catalog translation SQL                       | `nitro/scripts/catalog-ptbr-safe.sql`                                  |
| PT-BR gamedata merge script                         | `nitro/scripts/convert-habbo-br-gamedata.js`                           |
| SQL dumps (first-time DB load)                       | `mysql/dumps/`                                                         |
| MySQL config overrides                              | `mysql/conf.d/my.cnf`                                                  |
| Public nginx reverse proxy                          | `proxy/nginx.conf`                                                     |
| Task runner recipes                                 | `justfile`                                                             |
| Service composition                                 | `docker-compose.yaml`                                                  |

---

## Conventions

- **Commit incrementally.** ~5-10 commits per vertical slice. Prefixes:
  `chore:` / `feat(scope):` / `fix:` / `test:` / `docs:` / `refactor:`.
  Message body should explain the *why*, not list the *what*.
- **First commit in a new project branch**: include `.gitignore` and `AGENTS.md` together.
- **User-facing text**: Portuguese (PT-BR) for chat/UI, English for code identifiers and
  CLI commands. README is English (matches upstream tone); the agent/operator-facing
  docs like this file are PT-BR.
- **`.DS_Store` rule**: every macOS-using contributor will hit this. The pattern in
  `.gitignore` is `**/.DS_Store` — it matches the root file AND any nested one.
  Do not regress to bare `.DS_Store` (only matches root). Each submodule has its own
  working tree, so a nested `.DS_Store` inside `nitro/nitro-swf/.DS_Store` is **not**
  covered by the parent `.gitignore` — fix it inside the submodule.
- **Render-config propagation**: `nitro/configuration/nitro-react/public/*` is **copied**
  (not symlinked) into `nitro/nitro-react/public/` by `just restart-nitro`. Edit in
  `configuration/`, then run `just restart-nitro`. Editing `nitro/nitro-react/public/`
  directly will be wiped on the next restart.
- **Submodule workflow**: changes to the client happen inside `nitro/nitro-react/`.
  Commit inside the submodule first, then in the parent repo to bump the pointer.

---

## The dev workflow (how to actually get work done)

### First-time setup

```bash
just install         # git submodule init + update
just start-all       # docker compose up (5-10 min on first run)
```

Open `http://127.0.0.1:8088`, register an account via the CMS API form, done.

### Day-to-day loop

| Need                                  | Command                                                |
| ------------------------------------- | ------------------------------------------------------ |
| Tail emulator logs                    | `just watch-arcturus`                                  |
| Tail Nitro dev server logs            | `just watch-nitro`                                     |
| Restart the emulator process          | `just restart-arcturus`                                |
| Restart vite after editing config     | `just restart-nitro`                                   |
| Force Arcturus recompile              | `just recompile-arcturus`                              |
| Open MySQL console                    | `just mysql`                                           |
| Shell into a container                | `just shell-arcturus` / `just shell-nitro`             |
| Re-extract gamedata from SWF          | `just extract-nitro-assets`                            |
| Tear down everything (incl. DB)       | `just clean-docker`                                    |

`restart-*` uses `supervisorctl` inside the container — much faster than restarting
the container itself (no `mvn package`, no `yarn install`).

### Adding a new supervisor program

1. Add a `[program:foo]` block in `nitro/supervisor/supervisord.conf` (or the arcturus one).
2. If the new process needs to be reachable from the proxy, expose a port in
   `docker-compose.yaml` AND add a `location` block in `proxy/nginx.conf`.
3. If the new process needs DB access, use the credentials in the `mysql` service
   (`arcturus_user` / `arcturus_pw` / db `arcturus`).

### Adding a new `just` command

Append to `justfile`. The file already uses `set windows-powershell := true` so recipes
work cross-platform — keep shell syntax portable (bash-compatible, no PowerShell-isms).

---

## Common gotchas

- **`mvn package` runs on every emulator start.** The entrypoint script
  (`emulator/scripts/build.sh`) unconditionally rebuilds. This is intentional for the
  first run, slow on subsequent ones. Maven's local repo (`/root/.m2`) and the build
  target are named volumes, so dependencies are cached but compile still happens.
  If you need a fast restart loop, comment out the `mvn package` line for the
  non-source-change case.
- **The 20% / missing-`ExternalText` error.** The client fails to load `UITexts.json`
  and `ExternalTexts.json` until gamedata has been extracted at least once. Run
  `just extract-nitro-assets` after every clean start.
- **Direct port 1080 / 8080 / 8081 won't fully work.** They bypass the proxy, so the
  client can't reach `/ws` or follow the proxy-relative URLs in
  `renderer-config.json`. Use 8088 unless you specifically need to debug the vite
  server itself.
- **`/ws` has `proxy_read_timeout 86400` on purpose.** WebSocket connections are
  long-lived; the default 60s timeout kills them. Don't remove this when refactoring
  the nginx config.
- **MySQL `mysql_native_password`** is deprecated in MariaDB 10.4+ but still works.
  Removing the flag will break the Arcturus JDBC driver on first connect.
- **CMS API is internal-only.** It runs on port 3002 inside the `nitro` container and
  is **not** exposed to the host or routed via nginx. The vite dev server proxies
  `/api/*` to it; this is the only way the browser reaches it.
- **CMS API uses raw SQL with string interpolation.** This is intentional (no ORM dep,
  and the user trusts the input validation + the fact that the API is internal). Do
  not "fix" it by adding a parameterised query library unless asked.
- **`just clean-docker` wipes the DB.** The volume `volume-mysql` is deleted. Only
  run when you really mean it.
- **Tab-inactive disconnects are a known issue — there's a keep-alive layer.**
  The emulator's `IdleTimeoutHandler` (`networking/gameserver/GameServer.java`)
  closes the channel if the client misses a pong for `pongTimeoutSeconds`
  (currently 300s — bumped from 60s to tolerate backgrounded tabs). On the
  client, `nitro/nitro-react/src/hooks/useConnectionKeepAlive.ts` schedules a
  silent page reload when the connection drops after authentication, and
  `useVisibilityHeartbeat.ts` fires a pong immediately on
  `visibilitychange` to `visible`. The reload counter is persisted in
  `localStorage` (key `nitro.connection.reconnect`) inside a 60s sliding
  window — after 6 drops the hook surfaces a real `failed` state instead of
  looping. If you're tweaking the emulator's `IdleTimeoutHandler`, keep the
  client/server in sync: dropping the server timeout below 60s will re-open
  the loop in `useConnectionKeepAlive`.

---

## Working with submodules

- The parent repo pins each submodule to a specific commit. After a fresh clone you
  need `git submodule update --init --recursive`.
- The submodule working trees can be dirty (e.g. when the user is iterating on
  WASD movement in `nitro/nitro-react`). `git status` from the parent will show
  `modified: nitro/nitro-react` — that's expected, it does not mean the parent is
  broken.
- When asked to commit submodule work, `cd` into the submodule, commit there, then
  come back to the parent and commit the bumped pointer as a separate commit
  (e.g. `chore(nitro-react): bump pointer to <sha>`).
- Submodule repos have their own `.gitignore`. Nested `.DS_Store` files inside
  `nitro/nitro-swf/` are governed by **that** submodule's gitignore, not the
  parent's.

---

## What "done" looks like for common changes

- **Add a new API endpoint to the CMS**:
  1. Add the route to the allow-list in `nitro/cms-api/server.js:338`
     (the `request.url` check) and the route handler in the ternary at line 355.
  2. Make sure the new endpoint validates inputs as strictly as the existing ones
     (see `register`/`login` for the pattern).
  3. Restart: `just restart-nitro` will not pick this up — the CMS API is not
     supervised. Use `docker restart nitro` or add a `[program:cms-api]` restart
     trick via `just shell-nitro` + `supervisorctl restart cms-api`.

- **Tweak a runtime config value** (e.g. a URL, a feature flag):
  1. Edit `nitro/configuration/nitro-react/public/renderer-config.json` (NOT
     `nitro/nitro-react/public/renderer-config.json` — that gets overwritten).
  2. `just restart-nitro` to copy + restart vite.

- **Change the proxy routing**:
  1. Edit `proxy/nginx.conf`.
  2. `docker exec hotel-proxy nginx -s reload` to pick up without dropping
     connections (cheaper than restarting the container).

- **Add a new PT-BR translation row to the catalog**:
  Append a new `WHEN 'X' THEN 'Y'` branch to `nitro/scripts/catalog-ptbr-safe.sql`.
  This only applies to fresh DBs (the file is loaded via `docker-entrypoint-initdb.d`).
  For an existing DB, run the SQL manually via `just mysql`.

- **Add a new just recipe**: append to `justfile`, document the new command in
  the table in `README.md`, and add a one-liner here too if the gotcha is non-obvious.

## SCSS and class naming

- Never prefix class names with the page or technical name (`cms-shell`,
  `landing-wrapper`, `page-stage`, `auth-stage`, etc.). Name elements by their
  visual function: `auth`, `hero`, `container`, `content`, `media`, `header`,
  `sidebar`, `navigation`, `toolbar`, `preview`, `canvas`, `controls`, `footer`.
- Write SCSS as SCSS. Use `&` nesting for elements, modifiers, states, and
  pseudo-classes. Do not paste flat CSS selectors into a `.scss` file.
- Keep nesting to three levels deep when possible.

---

## Things that are NOT in scope for agents

- Do not change MariaDB versions, JDK versions, or Node versions without an explicit
  ask — these are pinned because of known compatibility issues with Arcturus / Nitro.
- Do not introduce a database migration tool (Flyway / Liquibase). The dump-based
  bootstrap is intentional.
- Do not switch the proxy from nginx to Caddy / Traefik unless asked. The
  `proxy_read_timeout` and WebSocket upgrade handling are already correct here.
- Do not add an ORM to the CMS API. The hand-written SQL is deliberate.
- Do not commit the `backups/` directory. It is a one-off `mysqldump` artefact.
