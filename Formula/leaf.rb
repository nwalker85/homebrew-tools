# frozen_string_literal: true

# Homebrew formula for leaf.
class Leaf < Formula
  desc "Shared harness-neutral leaf adapter"
  homepage "http://hrafngud.ravenmask.net:3300/nate/leaf"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/leaf.git",
      tag:      "v0.1.0",
      revision: "e5afdb70f75771ea2b15d36b2cae4999b08c711c"
  license :cannot_represent

  depends_on "rust" => :build

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.0",
        revision: "7e0e0c9348b28cb745cfee572faba610f5a51054"
  end

  def install
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"
    inreplace "Cargo.toml",
              'ravenhelm-observability = { git = "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/ravenhelm-observability-rs.git", tag = "v0.1.0" }',
              'ravenhelm-observability = { path = "vendor/ravenhelm-observability" }'
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Shared harness-neutral leaf adapter", shell_output("#{bin}/leaf --help")
    assert_match "leaf 0.1.0", shell_output("#{bin}/leaf --version")
    assert_match "leaf", shell_output("#{bin}/leaf --once")
  end
end
