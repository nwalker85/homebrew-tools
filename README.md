# homebrew-tools

Public Homebrew tap for Nathan Walker's macOS operator tools.

```sh
brew tap nwalker85/tools
brew install noise-watch
brew trust --cask nwalker85/tools/photon
brew install --cask photon
```

Homebrew 7 or later requires the `brew trust --cask` line before it loads the Photon cask from this third-party tap. Skip that line on older Homebrew versions.

Photon is a local-first Markdown notebook and execution environment. The cask installs `Photon.app` and links the `photon` CLI to the app binary. Built-in updates (OTA) and `brew upgrade --cask photon` update both the app and the CLI together.

Canonical development for Ravenhelm-private formulae remains on Forgejo `nate/homebrew-tools`. This GitHub tap is the stranger-install surface.
