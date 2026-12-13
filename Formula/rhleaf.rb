# frozen_string_literal: true

# Homebrew formula for rhleaf (renamed to avoid Homebrew-core leaf collision).
class Rhleaf < Formula
  desc "Shared harness-neutral leaf adapter"
  homepage "http://hrafngud.ravenmask.net:3300/nate/leaf"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/leaf.git",
      tag:      "v0.1.1",
      revision: "05c13acbd7c4bce3fa5d37416c04ed4e437e3d4d"
  license :cannot_represent

  depends_on "rust" => :build

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.0",
        revision: "7e0e0c9348b28cb745cfee572faba610f5a51054"
  end

  def install
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"
    dep = 'ravenhelm-observability = { git = "ssh://git@hrafngud.taild7ad1f.ts.net:2222/' \
          'nate/ravenhelm-observability-rs.git", tag = "v0.1.0" }'
    inreplace "Cargo.toml",
              dep,
              'ravenhelm-observability = { path = "vendor/ravenhelm-observability" }'
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Shared harness-neutral leaf adapter", shell_output("#{bin}/rhleaf --help")
    assert_match "rhleaf 0.1.1", shell_output("#{bin}/rhleaf --version")
    assert_match "leaf", shell_output("#{bin}/rhleaf --once")
  end
end
