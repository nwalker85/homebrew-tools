# frozen_string_literal: true

# Homebrew formula for ioslogs.
class Ioslogs < Formula
  desc "Umbrella CLI for ioslogs backup and sysdiagnose workflows"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/ioslogs"
  url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/ioslogs.git",
      tag:      "v0.1.0",
      revision: "a03cfdf4fbcab9368703a1042056caafbc0a4f5e"
  license :cannot_represent

  depends_on "nate/tools/import-backup"
  depends_on "nate/tools/labmon"
  depends_on "rust" => :build

  def install
    cd "cli" do
      system "cargo", "install", "--locked", "--path", ".", "--root", prefix
    end
  end

  test do
    assert_match "ioslogs 0.1.0", shell_output("#{bin}/ioslogs --version")
    assert_match "umbrella CLI for ioslogs workflows", shell_output("#{bin}/ioslogs --help")
  end
end
