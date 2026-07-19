# frozen_string_literal: true

# Homebrew formula for hc.
class Hc < Formula
  desc "Rust/Ratatui Heimdall operator console"
  homepage "file:///Users/nate/src/tools/heimdall-trigger"
  url "file:///Users/nate/src/tools/heimdall-trigger",
      using:    :git,
      tag:      "v0.1.1",
      revision: "7ec6b6000eef6fb762d1c4a6459167b4f5448809"
  license :cannot_represent

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Heimdall operator console", shell_output("#{bin}/hc --help")
    assert_match "owner:Sallie", shell_output("#{bin}/hc --demo-state")
  end
end
