# CI Workflow Map

This document explains what each current GitHub workflow does, when it runs, and whether it blocks normal PR merge flow.


## Merge-Blocking vs Optional

### Merge-Blocking

- `.github/workflows/ci.yml` (`CI`)
  - Trigger: pull requests targeting `main`, and pushes to `main`
  - Purpose: run tests on Linux and Windows and build the Linux release, and check that gloamy compiles on the oldest Rust version it promises. Mac tests run after merge, because Mac machines can queue for a long time
  - Skipped when a change only touches the docs, the top-level `.md` files, the licence or the citation
  - Merge gate: this is the primary PR quality gate

### Non-Blocking but Important

- `.github/workflows/ci-full.yml` (`CI Full Matrix`)
  - Trigger: manual (`workflow_dispatch`)
  - Purpose: run expanded cross-platform release builds (Linux ARM64, macOS Intel, Windows)
  - Usage: deeper compatibility verification before high-risk merges/releases

- `.github/workflows/release.yml` (`Beta Release`)
  - Trigger: push to `master`
  - Purpose: build artifacts, publish prerelease tags, and push `beta` Docker image

- `.github/workflows/promote-release.yml` (`Promote Release`)
  - Trigger: manual (`workflow_dispatch`) with explicit semver input
  - Purpose: validate release version, publish stable GitHub release, and push `latest` Docker image

- `.github/dependabot.yml` (Dependabot)
  - Trigger: scheduled runs managed by GitHub
  - Purpose: dependency update PR automation

## Trigger Map

- `CI`: PRs to `main`, pushes to `main`
- `CI Full Matrix`: manual dispatch
- `Beta Release`: pushes to `master`
- `Promote Release`: manual dispatch with `version` input
- `Dependabot`: scheduled updates

## Fast Triage Guide

1. PR check failure: inspect `.github/workflows/ci.yml` run logs.
2. Cross-target build concern: run `.github/workflows/ci-full.yml` manually and inspect matrix job logs.
3. Beta release issue after merge: inspect `.github/workflows/release.yml` `version`, `build`, `publish`, and `docker` jobs.
4. Stable promotion failure: inspect `.github/workflows/promote-release.yml` `validate` job first (version/tag checks), then `publish` and `docker`.
5. Dependency update noise: inspect `.github/dependabot.yml` grouping/schedule settings.

## Maintenance Rules

- Keep merge-blocking checks deterministic and reproducible (`--locked` where applicable).
- Keep `docs/operations/release.md` aligned with release workflow behavior.
- Keep this map synchronized whenever workflow filenames, triggers, or gate semantics change.
- Prefer explicit workflow permissions and least-privilege defaults.
