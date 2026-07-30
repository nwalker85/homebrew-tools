# Homebrew Tools Tap

Private Forgejo-backed Homebrew tap for Nate's local CLI tools.

## Tap

```sh
brew tap nate/tools ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/homebrew-tools.git
```

## Install Formulae

```sh
brew install nate/tools/noise-watch
brew install nate/tools/reclaim-space
brew install nate/tools/ioslogs
brew install nate/tools/labmon
brew install nate/tools/import-backup
```

## Repository Model

- Installable formulae live only under `Formula/`.
- CLI source code lives in its own repo, tagged with SemVer releases.
- Formulae should point at Forgejo git tags over SSH for private tools.
- Do not vendor large source trees or generated binaries into the tap.
- `release-candidates/` contains non-installable preparation metadata for
  upstream tools that do not yet have immutable tags.

## Validation

```sh
ruby test/tap_validator_test.rb
scripts/validate-formulae
scripts/ci-validate
```

Forgejo CI uses the substantiated `docker` runner label. The CI driver runs the
Ruby tests, formula syntax/policy validation, and workflow/policy/candidate
YAML parsing there. Because Homebrew is outside the Docker runner contract, it
reports both `brew audit` and `brew test` as skipped, release-only checks when
Homebrew is unavailable.

Strict audit, source installation, and formula tests run later on a trusted
macOS release host with authorized private-source access. When
`scripts/ci-validate` is invoked on such a host, it runs the strict offline
audit; formula installation and `brew test` remain explicit release-gate
commands.

See:

- [formula release governance](docs/formula-release-governance.md)
- [untagged release candidates](docs/release-candidates.md)
- [open formula PR drift](docs/formula-drift.md)

## Formulae

| Formula | Purpose |
| --- | --- |
| `codex-orchestrate` | Task-file driven Codex worker orchestration |
| `doom` | Latveria thought-container engine and command deck |
| `frs-console` | Forgejo runner scheduler operator console |
| `hc` | Heimdall operator console; local-source debt is grandfathered exactly |
| `import-backup` | iOS backup ingest orchestrator; operational runs require the upstream bootstrap environment |
| `ioslogs` | Umbrella CLI for backup and sysdiagnose workflows |
| `labmon` | Lab health and coding-agent presence dashboard |
| `noise-watch` | macOS audio/notification diagnostics |
| `reclaim-space` | Rust/Ratatui disk cleanup cockpit |
