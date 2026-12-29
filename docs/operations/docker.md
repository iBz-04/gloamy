# Running Gloamy in Docker

This guide covers the container images in this repository and the Compose stack
that runs the agent daemon.

Last verified: **August 24, 2026**.

## What Ships Where

| File | Purpose |
|---|---|
| `Dockerfile` | The `gloamy` binary. Stages: `builder`, `runtime`, `dev`, `release` (default) |
| `docker-compose.yml` | Production-shaped stack: the daemon |
| `dev/docker-compose.yml` | Sandboxed development stack (agent + Ubuntu sandbox) |
| `dev/docker-compose.ci.yml` | Local CI runner (`dev/ci.sh`) |

## Quick Start

Requires Docker Compose v2.24 or newer.

```bash
cp .env.example .env
```

Set at least one provider API key in `.env`, then:

```bash
docker compose up -d --build
```

The first build compiles the Rust binary with `lto = "fat"` and
`codegen-units = 1`, so expect a long initial build. Later builds reuse the
cargo cache mounts and are much faster.

Read the one-time pairing code the gateway prints on first start:

```bash
docker compose logs gloamy
```

API clients exchange that code for a bearer token over `POST /pair`.

## Ports and Exposure

| Service | Container | Host | Notes |
|---|---|---|---|
| `gloamy` | 42617 | `127.0.0.1:42617` | Gateway REST/SSE API |

The host mapping is bound to loopback deliberately. Gloamy can execute shell
commands, so publishing the port on `0.0.0.0` exposes that capability to your
whole network. To reach it from elsewhere, put it behind a reverse proxy with
TLS and authentication, or use a tunnel (`[tunnel]` in config).

Inside the container the gateway binds `0.0.0.0` so Docker's port mapping can
reach it. That trips the gateway's public-bind guard,
which is why the Compose file sets `GLOAMY_ALLOW_PUBLIC_BIND=true`. The guard is
about accidental internet exposure; the loopback-only `ports` mapping is what
actually contains it here.

## Configuration

Compose passes `.env` through to the daemon container, so every variable in
[.env.example](../../.env.example) works, including provider-specific keys such as
`OPENROUTER_API_KEY`. The environment overrides that matter for containers:

| Variable | Effect |
|---|---|
| `GLOAMY_API_KEY` | Provider credential (generic fallback) |
| `GLOAMY_PROVIDER` / `GLOAMY_MODEL` | Default provider and model |
| `GLOAMY_GATEWAY_HOST` / `GLOAMY_GATEWAY_PORT` | Gateway bind address |
| `GLOAMY_ALLOW_PUBLIC_BIND` | Opt out of the non-loopback bind guard |
| `GLOAMY_WORKSPACE` | Workspace root (`/gloamy-data/workspace` in the image) |

Everything mutable lives under `$HOME`, which the image sets to `/gloamy-data`
and Compose backs with the `gloamy-data` named volume:

- `/gloamy-data/.gloamy/` — `config.toml`, memory, secret store
- `/gloamy-data/workspace/` — agent working files

To edit the config file directly:

```bash
docker compose exec gloamy sh -c 'cat /gloamy-data/.gloamy/config.toml'
```

For interactive onboarding inside the container instead of hand-editing:

```bash
docker compose run --rm gloamy onboard --interactive
```

## Common Operations

```bash
docker compose ps                      # service + health status
docker compose logs -f gloamy          # follow daemon logs
docker compose exec gloamy gloamy doctor   # diagnostics inside the container
docker compose restart gloamy          # restart after a config change
docker compose down                    # stop, keep the data volume
docker compose down -v                 # stop and delete all agent state
```

Any `gloamy` subcommand works as a one-shot, because `gloamy` is the image
entrypoint:

```bash
docker compose run --rm gloamy status
docker run --rm gloamy:local --version
```

## Image Targets

```bash
docker build --target release -t gloamy:local .   # production runtime (default)
docker build --target dev     -t gloamy:dev   .   # adds shell tooling
```

The `release` stage carries `ca-certificates`, `curl`, `git`, `jq`, and `tzdata`
so the shell tool's default command allowlist is usable out of the box. The
`dev` stage adds `python3`, `ripgrep`, editors, and process tools for when you
exec into a container.

Both stages run as uid 1000 and are non-root. `scripts/bootstrap.sh --docker`
runs the `release` target with `--user $(id -u):$(id -g)` and bind-mounts host
directories over `/gloamy-data/.gloamy` and `/gloamy-data/workspace`, which is
why those paths tolerate arbitrary uids.

## Development Stack

`dev/docker-compose.yml` is a separate stack that runs the agent alongside an
Ubuntu sandbox container for testing shell commands safely:

```bash
./dev/cli.sh up       # start agent + sandbox
./dev/cli.sh agent    # shell into the agent container
./dev/cli.sh shell    # shell into the Ubuntu sandbox
./dev/cli.sh down
```

`./dev/cli.sh up` creates `target/.gloamy/config.toml` from
`dev/config.template.toml`, a `.env` stub, and `playground/` if any are missing.
Local CI runs in containers too — see `./dev/ci.sh` and
[../contributing/ci-map.md](../contributing/ci-map.md).

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| API calls fail or hang | Daemon unhealthy or still initializing | `docker compose ps`, check daemon logs |
| `401` on every API call | Not paired, or the token was cleared | Re-pair with the code from the daemon logs |
| No pairing code in logs | A token already exists in the volume | Use the existing token, or `docker compose down -v` to reset |
| `Refusing to bind to 0.0.0.0` | `GLOAMY_ALLOW_PUBLIC_BIND` not set | Keep the Compose default, or bind loopback |
| Provider auth errors | `.env` missing or not picked up | Confirm the key, then `docker compose up -d` to recreate |

## Related Docs

- [../getting-started/install.md](../getting-started/install.md) — `bootstrap.sh --docker`
- [runbook.md](runbook.md) — day-2 operations
- [network.md](network.md) — safe gateway exposure
- [../reference/config.md](../reference/config.md) — full config surface
- [../reference/gateway-api.md](../reference/gateway-api.md) — gateway endpoints
- [troubleshooting.md](troubleshooting.md) — general troubleshooting matrix
