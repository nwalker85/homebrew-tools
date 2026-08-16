# frozen_string_literal: true

# Homebrew formula for hc.
class Hc < Formula
  desc "Rust/Ratatui Heimdall operator console"
  homepage "http://hrafngud.ravenmask.net:3300/nate/heimdall-trigger"
  url "file:///Users/nate/src/tools/heimdall-trigger",
      using:    :git,
      tag:      "v0.1.3",
      revision: "c4844e5e03194f2c638d082051e99605b19280e8"
  license :cannot_represent

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Heimdall operator console and CLI", shell_output("#{bin}/hc --help")
    assert_match "owner:Sallie", shell_output("#{bin}/hc --demo-state")
    assert_match "heimdall", shell_output("#{bin}/hc config")
  end
end
