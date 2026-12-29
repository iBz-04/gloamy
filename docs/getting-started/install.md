# Install Gloamy

## One line (recommended)

Mac (Apple silicon) and Linux:

```bash
curl -fsSL https://gloamy.antinet.co/install.sh | sh
```

Windows, in PowerShell:

```powershell
irm https://gloamy.antinet.co/install.ps1 | iex
```

This downloads the latest release, checks it against its checksum, and installs it for your user only. It needs no password and no Rust. Run it again to update.

| Setting | What it does |
|---|---|
| `GLOAMY_VERSION=1.0.0` | Installs one version instead of the latest |
| `GLOAMY_INSTALL_DIR=/path` | Installs somewhere other than `~/.local/bin` (Windows: `%LOCALAPPDATA%\Programs\gloamy`) |
| `GLOAMY_NO_MODIFY_PATH=1` | Leaves your PATH alone |

Put a setting before `sh`, for example `curl -fsSL https://gloamy.antinet.co/install.sh | GLOAMY_VERSION=1.0.0 sh`. To read the script first, open the address in a browser.

Intel Macs and Alpine Linux have no download. Use crates.io or [Docker](#containerized-onboarding-docker) there.

## crates.io

With Rust 1.89 or newer, install from [crates.io](https://crates.io/crates/gloamy):

```bash
cargo install gloamy --locked
```

Then run onboarding:

```bash
gloamy onboard --interactive
```

## Option A: Clone + local script

```bash
git clone https://github.com/antinet-ai/gloamy.git
cd gloamy
./bootstrap.sh
```

What it does by default:

1. `cargo build --release --locked`
2. `cargo install --path . --force --locked`

### Resource preflight and pre-built flow

Source builds typically require at least:

- **2 GB RAM + swap**
- **6 GB free disk**

When resources are constrained, bootstrap now attempts a pre-built binary first.

```bash
./bootstrap.sh --prefer-prebuilt
```

To require binary-only installation and fail if no compatible release asset exists:

```bash
./bootstrap.sh --prebuilt-only
```

To bypass pre-built flow and force source compilation:

```bash
./bootstrap.sh --force-source-build
```

## Dual-mode bootstrap

Default behavior is **app-only** (build/install Gloamy) and expects existing Rust toolchain.

For fresh machines, enable environment bootstrap explicitly:

```bash
./bootstrap.sh --install-system-deps --install-rust
```

Notes:

- `--install-system-deps` installs compiler/build prerequisites (may require `sudo`).
- `--install-rust` installs Rust via `rustup` when missing.
- `--prefer-prebuilt` tries release binary download first, then falls back to source build.
- `--prebuilt-only` disables source fallback.
- `--force-source-build` disables pre-built flow entirely.

## Option B: Remote bootstrap

```bash
curl -fsSL https://raw.githubusercontent.com/antinet-ai/gloamy/main/scripts/bootstrap.sh | bash
```

For high-security environments, prefer Option A so you can review the script before execution.

If you run Option B outside a repository checkout, the bootstrap script automatically clones a temporary workspace, builds, installs, and then cleans it up.

## Optional onboarding modes

### Containerized onboarding (Docker)

```bash
./bootstrap.sh --docker
```

This builds a local Gloamy image and launches onboarding inside a container while
persisting config/workspace to `./.gloamy-docker`.

Container CLI defaults to `docker`. If Docker CLI is unavailable and `podman` exists,
bootstrap auto-falls back to `podman`. You can also set `GLOAMY_CONTAINER_CLI`
explicitly (for example: `GLOAMY_CONTAINER_CLI=podman ./bootstrap.sh --docker`).

For Podman, bootstrap runs with `--userns keep-id` and `:Z` volume labels so
workspace/config mounts remain writable inside the container.

If you add `--skip-build`, bootstrap skips local image build. It first tries the local
Docker tag (`GLOAMY_DOCKER_IMAGE`, default: `gloamy-bootstrap:local`); if missing,
it pulls `ghcr.io/antinet-ai/gloamy:latest` and tags it locally before running.

### Quick onboarding (non-interactive)

```bash
./bootstrap.sh --onboard --api-key "sk-..." --provider openai
```

Or with environment variables:

```bash
GLOAMY_API_KEY="sk-..." GLOAMY_PROVIDER="openai" ./bootstrap.sh --onboard
```

### Interactive onboarding

```bash
./bootstrap.sh --interactive-onboard
```

## Useful flags

- `--install-system-deps`
- `--install-rust`
- `--skip-build` (in `--docker` mode: use local image if present, otherwise pull `ghcr.io/antinet-ai/gloamy:latest`)
- `--skip-install`
- `--provider <id>`

See all options:

```bash
./bootstrap.sh --help
```

## Related docs

- [README.md](../../README.md)
- [../reference/commands.md](../reference/commands.md)
- [../reference/providers.md](../reference/providers.md)
- [../reference/channels.md](../reference/channels.md)
