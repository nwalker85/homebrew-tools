# frozen_string_literal: true

# Homebrew formula for import-backup.
class ImportBackup < Formula
  desc "iOS backup ingest with provenance"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/import-backup"
  url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/import-backup.git",
      tag:      "v0.1.0",
      revision: "f46945a109d7c5560aab5aed9ae6230509efbac3"
  license :cannot_represent

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "import-backup 0.1.0", shell_output("#{bin}/import-backup --version")
    assert_match "iOS backup ingest with provenance", shell_output("#{bin}/import-backup --help")
  end
end
