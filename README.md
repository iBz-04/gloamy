<div align="center">

<img src="assets/gloamy-round.png" alt="Gloamy, a green owl" width="150">

<h1>gloamy</h1>

<b>A small, fast AI agent that does real work, on the model you choose.</b>

<a href="#quick-start">Quick start</a> · <a href="#what-it-does">What it does</a> · <a href="#documentation">Docs</a>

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

Docker, prebuilt binaries and a one-line bootstrap are in the [install guide](docs/getting-started/install.md).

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

## Documentation

| Start | Look up | Run |
|---|---|---|
| [Install](docs/getting-started/install.md) | [Commands](docs/reference/commands.md) | [Operations](docs/operations/runbook.md) |
| [Features](docs/getting-started/features.md) | [Configuration](docs/reference/config.md) | [Docker](docs/operations/docker.md) |
| [All docs](docs/README.md) | [Channels](docs/reference/channels.md) | [Troubleshooting](docs/operations/troubleshooting.md) |

## Contributing

Read [`AGENTS.md`](AGENTS.md) for the rules and [`docs/contributing/pr-workflow.md`](docs/contributing/pr-workflow.md) for the steps. Ask questions in [Discussions](https://github.com/iBz-04/gloamy/discussions).

[MIT](LICENSE)
