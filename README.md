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
```

## Repository Model

- This tap repository contains Homebrew formulae only.
- CLI source code lives in its own repo, tagged with SemVer releases.
- Formulae should point at Forgejo git tags over SSH for private tools.
- Do not vendor large source trees or generated binaries into the tap.

## Release Flow

1. Land and tag the CLI source repo, for example `noise-watch` at `v0.1.0`.
2. Update the matching formula in `Formula/`.
3. Run `brew audit --formula Formula/<name>.rb` where practical.
4. Run `brew install --build-from-source Formula/<name>.rb` from a machine that
   can access the private Forgejo source repo.
5. Open a PR in Forgejo and merge after review.

## Formulae

| Formula | Purpose |
| --- | --- |
| `noise-watch` | macOS audio/notification diagnostics |
| `reclaim-space` | Rust/Ratatui disk cleanup cockpit |
