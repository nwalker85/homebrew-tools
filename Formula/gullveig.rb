# frozen_string_literal: true

# Homebrew formula for gullveig.
class Gullveig < Formula
  desc "Sovereign fleet operations cockpit, causal control plane, and agent MCP core"
  homepage "https://forgejo.ravenhelm.dev/nate/gullveig"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/gullveig.git",
      tag:      "v0.2.0",
      revision: "e6821ec6121a1aec910e05d2c26894a4e2954d0c"
  license :cannot_represent

  depends_on "rust" => :build

  resource "ratatoskr" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ratatoskr.git",
        tag:      "v0.1.0",
        revision: "c62fe1be2085135058a5ed523f9b14125ba83f10"
  end

  def install
    resource("ratatoskr").stage buildpath/"vendor/ratatoskrd"
    inreplace "Cargo.toml", "[workspace]\nmembers = [", "[workspace]\nexclude = [\"vendor\"]\nmembers = ["
    inreplace ["crates/gullveig-core/Cargo.toml", "crates/gullveig-desktop/Cargo.toml"],
              'path = "../../../../ratatoskrd/crates/',
              'path = "../../vendor/ratatoskrd/crates/'
    system "cargo", "install", "--locked", "--path", "crates/gullveig-cli", "--root", prefix
  end

  test do
    assert_match "Sovereign fleet operations cockpit", shell_output("#{bin}/gullveig --help")
    assert_match "gullveig #{version}", shell_output("#{bin}/gullveig --version")
    assert_match "ps", shell_output("#{bin}/gullveig --help")
  end
end
