# frozen_string_literal: true

# Homebrew formula for runestack.
class Runestack < Formula
  desc "Sovereign AI runtime daemon and kernel for the Yggdrasil grammar"
  homepage "http://hrafngud.ravenmask.net:3300/nate/runestack"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/runestack.git",
      tag:      "v0.1.0",
      revision: "9f51a39e40f2490a26801208a3f9a19b1de85d67"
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
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Sovereign AI Runtime Daemon", shell_output("#{bin}/runestack --help")
    assert_match "runestack #{version}", shell_output("#{bin}/runestack --version")
    assert_match "--port", shell_output("#{bin}/runestack serve --help")
  end
end
