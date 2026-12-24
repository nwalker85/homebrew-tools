# homebrew-tools

This repository is Nate's private Homebrew tap for local CLI tools.

## Authority

- Forgejo is the preferred canonical host.
- The tap name is `nate/tools`.
- The expected remote is:
  `ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/homebrew-tools.git`.

## Formula Rules

- Keep formulae under `Formula/`.
- Prefer Forgejo SSH git URLs with SemVer tags for private source repos.
- Do not point committed formulae at local `file://` archives.
- Do not hardcode tokens or credentials.
- Keep formulae source-built unless a bottle pipeline exists.

## Cask Rules

- Keep casks under `Casks/`.
- Public download casks may use public HTTPS release URLs (Photon uses the
  public GitHub release `nwalker85/photon-releases`, tag `latest`).
- Do not hand-edit `Casks/photon.rb` version or sha256: Photon's
  `scripts/release-photon.sh publish` renders the file from the published DMG.
- Homebrew 7 or later refuses casks from untrusted third-party taps. Document
  `brew trust --cask <tap>/photon` before `brew install --cask photon` for
  public taps.
- Do not hardcode tokens or credentials.

## Verification

```sh
ruby -c Formula/noise-watch.rb
brew audit --formula Formula/noise-watch.rb
brew install --build-from-source Formula/noise-watch.rb
brew test noise-watch

ruby -c Casks/photon.rb
brew audit --cask --strict nate/tools/photon
brew install --cask photon
```

Some formulae may be macOS-only. Run build verification on macOS when the
formula depends on Apple frameworks.
