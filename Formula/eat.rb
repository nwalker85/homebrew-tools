# frozen_string_literal: true

# Homebrew formula for eat.
class Eat < Formula
  desc "Entity-Attribute-Tag (EAT) substrate, ingest engine & knowledge graph CLI"
  homepage "http://hrafngud.ravenmask.net:3300/nate/eat"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/eat.git",
      tag:      "v0.1.0",
      revision: "04354083a745a81634aaf51512e352db26585f13"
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
    assert_match "Entity-Attribute-Tag (EAT) Substrate", shell_output("#{bin}/eat --help")
  end
end
