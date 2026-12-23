# homebrew-tools

Public Homebrew tap for Nathan Walker's macOS operator tools.

```sh
brew tap nwalker85/tools
brew install noise-watch
brew install --cask photon
```

Photon is a local-first Markdown notebook and execution environment. The cask installs `Photon.app` and links the `photon` CLI to the app binary. Built-in updates (OTA) and `brew upgrade --cask photon` update both the app and the CLI together.

Canonical development for Ravenhelm-private formulae remains on Forgejo `nate/homebrew-tools`. This GitHub tap is the stranger-install surface.
