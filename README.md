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

## Install Casks

```sh
brew tap nwalker85/tools
brew trust --cask nwalker85/tools/photon
brew install --cask photon
```

Homebrew 7 or later requires `brew trust --cask nwalker85/tools/photon` before
it loads the cask from this third-party tap. Skip that line on older Homebrew
versions.

From the private Forgejo tap instead: `brew install --cask nate/tools/photon`.

## Repository Model

- Installable formulae live under `Formula/`; casks live under `Casks/`.
- Public download casks may use public HTTPS release URLs (for example Photon's
  public GitHub release `nwalker85/photon-releases`, tag `latest`).
- `Casks/photon.rb` is rendered by Photon's `scripts/release-photon.sh publish`
  with the published DMG version and sha256, and committed to the public GitHub
  tap `nwalker85/homebrew-tools` main; mirror the same file here for the
  canonical Forgejo tap. Do not edit its version or sha256 by hand. The cask
  installs `Photon.app` and links the app binary as `photon`, so OTA updates and
  `brew upgrade --cask photon` update both the desktop app and the CLI.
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
commands. Cask files under `Casks/` get a Ruby syntax check in CI and a
`brew audit --cask --strict` check when Homebrew is available.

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

## Casks

| Cask | Purpose |
| --- | --- |
| `photon` | Photon desktop app and CLI; OTA and `brew upgrade` update both |
