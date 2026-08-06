# frozen_string_literal: true

# Homebrew formula for ioslogs.
class Ioslogs < Formula
  desc "Umbrella CLI for ioslogs backup and sysdiagnose workflows"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/ioslogs"
  url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/ioslogs.git",
      tag:      "v0.1.3",
      revision: "f5e3da5ec045a59776acb5254e0e42adcafe0dbf"
  license :cannot_represent

  depends_on "nate/tools/import-backup"
  depends_on "nate/tools/labmon"
  depends_on "rust" => :build

  def install
    cd "cli" do
      system "cargo", "install", "--locked", "--path", ".", "--root", prefix
    end
    man1.install "cli/docs/ioslogs.1"
  end

  test do
    # Assert against `version` rather than a literal: a hardcoded string here is
    # what let the tap ship 0.1.0/0.1.1 while the fix sat unreleased on main.
    assert_match "ioslogs #{version}", shell_output("#{bin}/ioslogs --version")
    assert_match "umbrella CLI for ioslogs workflows", shell_output("#{bin}/ioslogs --help")
    assert_path_exists man1/"ioslogs.1"
  end
end
