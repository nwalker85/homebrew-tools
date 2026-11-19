# frozen_string_literal: true

# Homebrew formula for ytask.
class Ytask < Formula
  desc "Sovereign task graph CLI and interactive Kanban flight deck"
  homepage "http://hrafngud.ravenmask.net:3300/nate/runestack"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/runestack.git",
      tag:      "v0.2.0",
      revision: "3106c162471c7652b08e30f07b7f8461ae82f13a"
  license :cannot_represent

  depends_on "rust" => :build

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.0",
        revision: "7e0e0c9348b28cb745cfee572faba610f5a51054"
  end

  def install
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"
    dependency = "ravenhelm-observability = { " \
                 "git = \"ssh://git@hrafngud.taild7ad1f.ts.net:2222/" \
                 "nate/ravenhelm-observability-rs.git\", tag = \"v0.1.0\" }"
    local_dependency = "ravenhelm-observability = { " \
                       "path = \"vendor/ravenhelm-observability\" }"
    inreplace "Cargo.toml", dependency, local_dependency
    system "cargo", "install", "--locked", "--bin", "ytask", "--path", "crates/yggdrasil-task", "--root", prefix
  end

  test do
    assert_match "Sovereign Task Graph Engine", shell_output("#{bin}/ytask --help")
  end
end
