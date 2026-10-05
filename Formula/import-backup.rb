# frozen_string_literal: true

# Homebrew formula for import-backup.
class ImportBackup < Formula
  desc "iOS backup ingest with provenance"
  homepage "http://hrafngud.ravenmask.net:3300/nate/import-backup"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/import-backup.git",
      tag:      "v0.2.0",
      revision: "40c4a070b2b654482a499019bc740bdcc76c3eae"
  license :cannot_represent

  depends_on "rust" => :build

  # Cargo's own SSH fetch of this private git dependency fails inside the Homebrew
  # sandbox (no known_hosts for the tailnet host). Vendor the published v0.1.0 tag
  # and build against the local path, as yager.rb does. Cargo.lock pins ccecdd97
  # (v0.1.0 minus the no-stderr-mirror fix); the dependency tree is identical, so
  # dropping that lock entry's git source keeps `cargo install --locked` locked.
  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.0",
        revision: "7e0e0c9348b28cb745cfee572faba610f5a51054"
  end

  def install
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"
    git_source = "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/ravenhelm-observability-rs.git"
    inreplace "Cargo.toml",
              "ravenhelm-observability = { git = \"#{git_source}\", branch = \"main\" }",
              "ravenhelm-observability = { path = \"vendor/ravenhelm-observability\" }"
    inreplace "Cargo.lock",
              "source = \"git+#{git_source}?branch=main#ccecdd97873817dbb2eb3921f7a089fe1e861884\"\n",
              ""
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "import-backup 0.2.0", shell_output("#{bin}/import-backup --version")
    assert_match "iOS backup ingest with provenance", shell_output("#{bin}/import-backup --help")
  end
end
