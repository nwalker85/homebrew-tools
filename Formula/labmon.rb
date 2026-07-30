# frozen_string_literal: true

# Homebrew formula for labmon.
class Labmon < Formula
  desc "Lab health and coding-agent presence dashboard"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/labmon"
  url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/labmon.git",
      tag:      "v0.1.0",
      revision: "7b69d9bdd38b61fecb8c34d834de81f53b902318"
  license :cannot_represent

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "labmon 0.1.0", shell_output("#{bin}/labmon --version")
    assert_match "Runestack Pitch Black dashboard", shell_output("#{bin}/labmon --help")
  end
end
