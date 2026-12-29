<div align="center">

<img src="assets/gloamy-round.png" alt="Gloamy, a green owl" width="150">

<h1>gloamy</h1>

<b>A secure, fast and low memory AI agent for real work </b>

<a href="#quick-start">Quick start</a> · <a href="#documentation">Docs</a>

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

Assign a task:

```bash
gloamy agent -m "Summarize the log files in this folder"
```

Keep it running in the background:

```bash
gloamy service install && gloamy service start
```

Docker, prebuilt binaries and a one-line bootstrap are in the [install guide](docs/getting-started/install.md).



## Documentation

| Start | Look up | Run |
|---|---|---|
| [Install](docs/getting-started/install.md) | [Commands](docs/reference/commands.md) | [Operations](docs/operations/runbook.md) |
| [Features](docs/getting-started/features.md) | [Configuration](docs/reference/config.md) | [Docker](docs/operations/docker.md) |
| [All docs](docs/README.md) | [Channels](docs/reference/channels.md) | [Troubleshooting](docs/operations/troubleshooting.md) |

## Contributing

Read [`AGENTS.md`](AGENTS.md) for the rules and [`docs/contributing/pr-workflow.md`](docs/contributing/pr-workflow.md) for the steps. Ask questions in [Discussions](https://github.com/iBz-04/gloamy/discussions).

[MIT](LICENSE)
