# frozen_string_literal: true

# Homebrew formula for reclaim-space.
class ReclaimSpace < Formula
  desc "Ratatui disk cleanup cockpit for Nate's macOS workstation"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/reclaim-space"
  url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/reclaim-space.git",
      tag:      "v0.1.1",
      revision: "872072e2e0c73e1305a7a8ee20687d8815523a70"
  license "MIT"

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Ratatui disk cleanup cockpit", shell_output("#{bin}/reclaim-space --help")
  end
end
