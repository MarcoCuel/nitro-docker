# Nitro Docker (PT-BR)

Quick-to-setup Docker dev environment for a Portuguese-localised Arcturus + Nitro React Habbo hotel. Runs on Windows, Linux or macOS with a few commands.

The whole stack lives behind a single nginx reverse proxy (`hotel-proxy`) on **port 8088** — that is the only URL you need to remember. Every other port is either for debugging or for inter-container traffic.

---

## Requirements

- [`just`](https://github.com/casey/just#installation) — task runner
- Docker Desktop (on Windows: enable WSL support)

---

## Quick start

```bash
git clone <this repo>
cd nitro-docker
just install         # git submodule init + update
just start-all       # docker compose up
```

Wait **5-10 minutes** on the first run — the entrypoint scripts compile Arcturus with Maven and install npm dependencies for both `nitro-react` and `nitro-converter`. Subsequent starts use cached volumes and are much faster.

When everything is up, open:

> **http://127.0.0.1:8088**

The hotel uses a CMS-backed auth flow (no more `?sso=123`). On the first visit you will see the registration screen — create an account and you are in.

> ⚠️ **"20% error" or missing `ExternalText`?** Run `just extract-nitro-assets` once the stack is up. This pulls the gamedata out of the SWF pack and feeds it into the asset pipeline.

---

## What's inside

| Service        | Image                                | Role                                                                       | Published ports                |
| -------------- | ------------------------------------ | -------------------------------------------------------------------------- | ------------------------------ |
| `arcturus`     | `amazoncorretto:17` + `openjdk21`    | Java/Maven Habbo emulator with NitroWebSocket plugin                       | 3000, 3001, 2096 (debug)       |
| `nitro`        | `node:20.2.0-alpine`                 | Vite dev server (nitro-react) + 2 static http-servers + CMS API            | 1080, 8080, 8081 (debug)       |
| `hotel-proxy`  | `nginx:1.27-alpine`                  | **The public entry point** — single origin for client, ws, assets, swf     | **8088 (use this)**            |
| `mysql`        | `mariadb:10.6`                       | Arcturus database (3.0.0 base + 3.5.0 migration)                          | 13306 (debug)                   |

All four services share the `nitro` Docker network. Only `hotel-proxy` is meant to be reached from the host browser.

### Public route map (port 8088)

| Path        | Upstream                | Notes                                                  |
| ----------- | ----------------------- | ------------------------------------------------------ |
| `/`         | `nitro:5154` (vite)     | Nitro React client (HMR-enabled)                       |
| `/ws`       | `arcturus:2096`         | NitroWebSocket plugin — upgrade-aware, 24h read timeout|
| `/assets/`  | `nitro:8080`            | Static nitro-assets (bundled figures, furniture, etc.) |
| `/swf/`     | `nitro:8081`            | Morningstar SWF pack (`gordon/PRODUCTION`, gamedata)   |

> The old direct entry `http://127.0.0.1:1080` still works for vite-only debugging, but the runtime config uses proxy-relative URLs (`/ws`, `/assets`, `/swf/...`) and will break outside the proxy. **Use 8088 for everything except direct HMR debugging.**

---

## Authentication

There is no longer a fixed SSO ticket flow. Authentication is handled by a built-in CMS API running inside the `nitro` container (port 3002, internal only — not exposed to the host).

Endpoints (all `POST`, JSON body):

| Endpoint              | Body fields                                       | Returns                  |
| --------------------- | ------------------------------------------------- | ------------------------ |
| `/api/register`       | `username`, `email`, `password`                   | `{ user: { id, ..., ssoTicket } }` |
| `/api/login`          | `username`, `password`                            | `{ user: { id, ..., ssoTicket } }` |
| `/api/session`        | `id`, `ssoTicket`                                 | refreshed session        |
| `/api/settings`       | `id`, `ssoTicket`, `email`, `currentPassword`, `newPassword?` | updated profile |
| `/api/delete-account` | `id`, `ssoTicket`, `currentPassword`              | `{ deleted: true }`      |

New users start with **100 credits**, 500 pixels, 10 points and the default figure
`hr-115-42.hd-195-19.ch-3030-82.lg-275-1408.fa-1201.ca-1804-64`.

The vite dev server proxies `/api/*` to the CMS API internally (see
`nitro/nitro-react/vite.config.ts`), so the browser always talks to a single origin.

---

## Useful commands (`just --list`)

| Command                    | What it does                                                                |
| -------------------------- | --------------------------------------------------------------------------- |
| `just start-all`           | Build & start all containers in foreground                                  |
| `just clean-docker`        | Stop containers, drop images and volumes (**destructive** — wipes the DB)   |
| `just mysql`               | Open the MariaDB console                                                    |
| `just restart-arcturus`    | Recycle only the Arcturus Java process (via supervisor)                    |
| `just stop-arcturus`       | Stop the Arcturus process                                                   |
| `just start-arcturus`      | Start the Arcturus process                                                  |
| `just recompile-arcturus`  | Force a `mvn package` rebuild of the emulator                               |
| `just watch-arcturus`      | Tail the Arcturus supervisor log                                            |
| `just shell-arcturus`      | `docker exec -it arcturus bash`                                             |
| `just restart-nitro`       | Recycle the vite dev server and re-copy `configuration/nitro-react/public/*` |
| `just stop-nitro` / `start-nitro` | Toggle the vite dev server                                          |
| `just shell-nitro`         | `docker exec -it nitro bash`                                                |
| `just watch-nitro`         | Tail the Nitro dev server log                                               |
| `just extract-nitro-assets`| Run the nitro-converter + merge PT-BR gamedata, then rsync into `nitro-assets` |

---

## Submodules

| Submodule                | Upstream                                                                     | Notes                              |
| ------------------------ | ---------------------------------------------------------------------------- | ---------------------------------- |
| `emulator/arcturus`      | krews.git/morningstar/Arcturus-Community                                     | Java/Maven build                   |
| `nitro/nitro-react`      | github.com/billsonnn/nitro-react                                             | Currently on `codex/wasd-character-movement` |
| `nitro/nitro-converter`  | github.com/billsonnn/nitro-converter                                         | SWF → nitro-asset converter        |
| `nitro/nitro-swf`        | krews.git/arcturus-morningstar-default-swf-pack                              | On `codex/nitro-swf-ptbr-gamedata` |
| `nitro/nitro-assets`     | krews.git/nitro/default-assets                                               | On `codex/nitro-assets-ptbr`       |

Pin with `git submodule update --init --recursive` after `git pull`. To work inside a submodule, `cd` into it and commit there — submodule pointers are tracked by the parent repo.

---

## PT-BR customisations

This fork ships with a few Portuguese-localised assets out of the box.

- **Arcturus JVM locale** — started with `-Duser.country=BR -Duser.language=pt` (see `emulator/supervisor/supervisord.conf`).
- **Catalog page names** — `nitro/scripts/catalog-ptbr-safe.sql` rewrites the default Arcturus catalog captions (`Front Page` → `Página inicial`, `Furni` → `Mobis`, `Marketplace` → `Feira Livre`, etc.). Auto-applied by the MySQL init script on first start.
- **PT-BR gamedata** — `nitro/nitro-swf` and `nitro/nitro-assets` are pinned to branches that carry translated furniture/product names. The script `nitro/scripts/convert-habbo-br-gamedata.js` merges English gamedata with the translated sources before the nitro-converter runs.
- **gamedata merge** — when you change the gamedata, run `just extract-nitro-assets` so the converter picks up the latest sources.

---

## MySQL credentials

```yaml
MYSQL_ROOT_PASSWORD=arcturus_root_pw
MYSQL_USER=arcturus_user
MYSQL_PASSWORD=arcturus_pw
MYSQL_DATABASE=arcturus
```

The first-time database is loaded from `mysql/dumps/`. After that the volume persists between restarts — `just clean-docker` is the only thing that wipes it.

---

## Internal architecture notes

- **Process supervision** — both `arcturus` and `nitro` run `supervisord` inside the container. The `just restart-*` commands recycle individual processes via `supervisorctl`, not the whole container. Much faster than `docker restart`.
- **Maven cache** — `~/.m2` and `/app/arcturus/target` are named volumes. The first run downloads the world; later runs only recompile what changed.
- **npm cache** — `node_modules` for both `nitro-react` and `nitro-converter` are named volumes. Edit source, hit save, vite HMR handles the rest.
- **WS timeouts** — the proxy sets `proxy_read_timeout 86400` on `/ws` to keep long-lived WebSocket connections alive (24h). Other routes use nginx defaults (60s).
- **Internal-only ports** — 3002 (CMS API), 3000/3001/2096 (emulator), 1080/8080/8081 (vite/assets/swf) are reachable from the host for debugging but should not be relied on for the normal flow.

---

## Have fun <3
