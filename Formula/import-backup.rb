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

  def install
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "import-backup 0.2.0", shell_output("#{bin}/import-backup --version")
    assert_match "iOS backup ingest with provenance", shell_output("#{bin}/import-backup --help")
  end
end
