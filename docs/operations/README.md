# Operations & Deployment Docs

For operators running Gloamy in persistent or production-like environments.

## Core Operations

- Day-2 runbook: [runbook.md](runbook.md)
- Docker / Compose deployment: [docker.md](docker.md)
- Release runbook: [release.md](release.md)
- Troubleshooting matrix: [troubleshooting.md](troubleshooting.md)
- Safe network/gateway deployment: [network.md](network.md)
- Proxy setup by tool call: [proxy.md](proxy.md)

## Common Flow

1. Validate runtime (`status`, `doctor`, `channel doctor`)
2. Apply one config change at a time
3. Restart service/daemon
4. Verify channel and gateway health
5. Roll back quickly if behavior regresses

## Related

- Config reference: [../reference/config.md](../reference/config.md)
- Security collection: [../security/README.md](../security/README.md)
