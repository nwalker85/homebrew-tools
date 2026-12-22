# frozen_string_literal: true

# Homebrew formula for yager.
class Yager < Formula
  desc "Rust/Ratatui terminal agent harness for chatting with local lab models"
  homepage "http://hrafngud.ravenmask.net:3300/nate/yager"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/yager.git",
      tag:      "v0.1.34",
      revision: "9a84b42cadb2c0e66209afe32be3d548e8605cb3"
  license :cannot_represent

  depends_on "rust" => :build
  depends_on "nate/tools/rhleaf"
  depends_on "ripgrep"

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.0",
        revision: "7e0e0c9348b28cb745cfee572faba610f5a51054"
  end

  def install
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"
    # Cargo.toml at v0.1.34+ declares ravenhelm-observability as a private git
    # dependency (http://172.17.0.1:3300/...), which is unreachable from the
    # Homebrew build environment. Point it at the vendored copy instead.
    inreplace "Cargo.toml",
      'ravenhelm-observability = { git = "http://172.17.0.1:3300/nate/ravenhelm-observability-rs.git", branch = "main" }',
      'ravenhelm-observability = { path = "vendor/ravenhelm-observability" }'
    system "cargo", "install", "--path", ".", "--root", prefix
  end

  test do
    assert_match "agent harness", shell_output("#{bin}/yager --help")
    assert_match "ullr 0.1.34", shell_output("#{bin}/yager --version")
    assert_match "--task-id", shell_output("#{bin}/yager run --help")
  end
end
