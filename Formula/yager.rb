# frozen_string_literal: true

# Homebrew formula for yager.
class Yager < Formula
  desc "Rust/Ratatui terminal agent harness for chatting with local lab models"
  homepage "http://hrafngud.ravenmask.net:3300/nate/yager"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/yager.git",
      tag:      "v0.1.2",
      revision: "7ae27043b5c48fb65ab013ee56aa534cacc9bd9a"
  license :cannot_represent

  depends_on "rust" => :build
  depends_on "ripgrep"

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.0",
        revision: "7e0e0c9348b28cb745cfee572faba610f5a51054"
  end

  def install
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"
    inreplace "Cargo.toml",
              'ravenhelm-observability = { git = "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git", tag = "v0.1.0" }',
              'ravenhelm-observability = { path = "vendor/ravenhelm-observability" }'
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Terminal agent harness", shell_output("#{bin}/yager --help")
    assert_match "yager 0.1.2", shell_output("#{bin}/yager --version")
  end
end
