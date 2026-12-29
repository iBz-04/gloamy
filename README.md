<div align="center">

<img src="assets/gloamy-round.png" alt="Gloamy, a green owl" width="150">

<h1>gloamy</h1>

<b>A small, fast AI agent that does real work, on the model you choose.</b>

<a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-1c6b3a" alt="MIT license"></a> <img src="https://img.shields.io/badge/built_with-Rust-1c6b3a" alt="Built with Rust"> <a href="https://github.com/antinet-ai/anet"><img src="https://img.shields.io/badge/local_models-anet-1c6b3a" alt="Local models with anet"></a> <img src="https://img.shields.io/badge/status-preview-8a9a90" alt="Status: preview">

<a href="#quick-start">Quick start</a> · <a href="#what-it-does">What it does</a> · <a href="#models">Models</a> · <a href="#you-stay-in-control">Control</a> · <a href="#documentation">Docs</a>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/overview-dark.svg">
  <img src="docs/images/overview-light.svg" alt="Telegram, WhatsApp, the terminal, webhooks and MQTT reach gloamy, one Rust binary, which uses tools and runs on hosted or local models" width="860">
</picture>

</div>

## Quick start

Install it with a [Rust toolchain](https://rustup.rs):

```bash
cargo install --locked --git https://github.com/iBz-04/gloamy gloamy
```

Pick a model and set it up:

```bash
gloamy onboard --interactive
```

Give it something to do:

```bash
gloamy agent -m "Summarize the log files in this folder"
```

Keep it running in the background, for Telegram, WhatsApp and scheduled jobs:

```bash
gloamy service install && gloamy service start
```

Docker, prebuilt binaries and a one-line bootstrap are in the [install guide](docs/one-click-bootstrap.md).

## What it does

| Gloamy | How |
|---|---|
| **Works for you** | Runs commands, edits files, searches and reads the web, uses git, writes documents |
| **Stays reachable** | Answers on Telegram and WhatsApp, voice notes included, and in your terminal |
| **Remembers** | Keeps facts and past conversations in a local SQLite database |
| **Works on a schedule** | Runs cron jobs and a regular heartbeat, and messages you only when something matters |
| **Finishes long jobs** | Shortens old results, hands over its notes when the context fills up, and stops repeating itself |
| **Watches the bill** | Tracks what it spends and stops at the daily and monthly caps you set |
| **Reaches hardware** | Talks to STM32, Arduino and Raspberry Pi boards |

## Models

Gloamy works the same on a hosted model and on one in your own room. Switch with one line, or name a fallback for when the first is down.

| Where | Providers |
|---|---|
| **Hosted** | Claude, GPT, Gemini, Mistral, Groq, DeepSeek, xAI, Qwen, OpenRouter and any OpenAI-compatible API |
| **Your hardware** | [anet](https://github.com/antinet-ai/anet), Ollama, llama.cpp, vLLM, SGLang, LM Studio |

To run on your own machine with anet:

```bash
curl -fsSL https://antinet.co/install.sh | bash
anet pull qwen3:4b
gloamy onboard --provider anet --model qwen3-4b
```

Local models get shorter prompts, trimmed tool results and the time a CPU needs to answer. The [provider guide](docs/providers-reference.md) has the settings for each one.

## You stay in control

- **You set the leash.** Gloamy starts with full autonomy in your home folder. Set `level` to `supervised` to be asked first, or to `read_only` to let it only look.
- **Some things are off limits.** `~/.ssh`, `~/.gnupg` and `~/.aws` are blocked, and so are high-risk commands.
- **Only your people get in.** Channels ignore everyone who is not on your allowlist.
- **Local by default.** The gateway listens on localhost and asks for a pairing code.
- **Keys stay private.** API keys and tokens are encrypted in the config file.

The [security guide](docs/security/README.md) covers the rest.

## Repository

| Path | What it is |
|---|---|
| [`src/agent/`](src/agent) | The loop that plans, calls tools and checks results |
| [`src/providers/`](src/providers) | Model providers |
| [`src/channels/`](src/channels) | Telegram, WhatsApp, MQTT and the terminal |
| [`src/tools/`](src/tools) | What the agent can do |
| [`src/memory/`](src/memory) | Memory backends |
| [`src/security/`](src/security) | Command policy, pairing and secrets |
| [`src/gateway/`](src/gateway) | HTTP and WebSocket API |
| [`crates/robot/`](crates/robot) | Optional robot control for a Raspberry Pi |

Each part sits behind a trait, so you can add a provider, channel or tool without touching the rest.

## Documentation

| Start | Look up | Run |
|---|---|---|
| [Install](docs/one-click-bootstrap.md) | [Commands](docs/commands-reference.md) | [Operations](docs/operations-runbook.md) |
| [Features](docs/feature-overview.md) | [Configuration](docs/config-reference.md) | [Docker](docs/docker-deployment.md) |
| [All docs](docs/README.md) | [Channels](docs/channels-reference.md) | [Troubleshooting](docs/troubleshooting.md) |

## Contributing

Read [`AGENTS.md`](AGENTS.md) for the rules and [`docs/pr-workflow.md`](docs/pr-workflow.md) for the steps. Ask questions in [Discussions](https://github.com/iBz-04/gloamy/discussions).

[MIT](LICENSE)
