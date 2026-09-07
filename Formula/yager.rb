# frozen_string_literal: true

# Homebrew formula for yager.
class Yager < Formula
  desc "Rust/Ratatui terminal agent harness for chatting with local lab models"
  homepage "http://hrafngud.ravenmask.net:3300/nate/yager"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/yager.git",
      tag:      "v0.1.8",
      revision: "8f6f5820488ba59984eb2266737d480f37316932"
  license :cannot_represent

  depends_on "rust" => :build
  depends_on "ripgrep"
  depends_on "nate/tools/rhleaf"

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
    assert_match "yager 0.1.8", shell_output("#{bin}/yager --version")
    assert_match "--task-id", shell_output("#{bin}/yager run --help")
  end
end
