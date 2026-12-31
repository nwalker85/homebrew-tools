# frozen_string_literal: true

# Homebrew formula for yager.
class Yager < Formula
  desc "Rust/Ratatui terminal agent harness for chatting with local lab models"
  homepage "http://hrafngud.ravenmask.net:3300/nate/yager"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/yager.git",
      tag:      "v0.1.36",
      revision: "f34130eed3995ffd59140194a31c738a09dd3bc9"
  license :cannot_represent

  depends_on "rust" => :build
  depends_on "nate/tools/rhleaf"
  depends_on "ripgrep"

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.0",
        revision: "7e0e0c9348b28cb745cfee572faba610f5a51054"
  end

  resource "ratatoskr" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ratatoskr.git",
        tag:      "v0.1.3",
        revision: "76bfc27bcc2b73abb73a31a68aa44ccf3c639544"
  end

  def install
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"
    resource("ratatoskr").stage buildpath/"vendor/ratatoskr"
    # Cargo.toml at v0.1.35+ declares ravenhelm-observability as a private git
    # dependency (http://172.17.0.1:3300/...), which is unreachable from the
    # Homebrew build environment. Point it at the vendored copy instead.
    # Match either the old Docker-host-gateway URL or the canonical Forgejo
    # host so the formula keeps working across version bumps.
    inreplace "Cargo.toml",
      %r{ravenhelm-observability = \{ git = "http://[^"]+/nate/ravenhelm-observability-rs\.git", branch = "main" \}},
      'ravenhelm-observability = { path = "vendor/ravenhelm-observability" }'
    inreplace "Cargo.toml",
      %r{ratatoskr-core = \{ git = "http://[^"]+/nate/ratatoskr\.git", branch = "main" \}},
      'ratatoskr-core = { path = "vendor/ratatoskr/crates/ratatoskr-core" }'
    inreplace "Cargo.toml",
      %r{ratatoskr-transport-shm = \{ git = "http://[^"]+/nate/ratatoskr\.git", branch = "main", package = "ratatoskr-transport-shm", optional = true \}},
      'ratatoskr-transport-shm = { path = "vendor/ratatoskr/crates/ratatoskr-transport-shm", optional = true }'
    inreplace "Cargo.toml",
      %r{ratatoskr-transport-iroh = \{ git = "http://[^"]+/nate/ratatoskr\.git", branch = "main", package = "ratatoskr-transport-iroh", optional = true \}},
      'ratatoskr-transport-iroh = { path = "vendor/ratatoskr/crates/ratatoskr-transport-iroh", optional = true }'
    # RP-07: inject the release version into Cargo.toml inside the build
    # sandbox so the binary reports the released version without committing an
    # artificial version bump to git history.
    inreplace "Cargo.toml", /^version = ".*"/, "version = \"#{version}\""
    system "cargo", "install", "--path", ".", "--root", prefix
  end

  test do
    assert_match "agent harness", shell_output("#{bin}/yager --help")
    assert_match "ullr 0.1.36", shell_output("#{bin}/yager --version")
    assert_match "--task-id", shell_output("#{bin}/yager run --help")
  end
end
