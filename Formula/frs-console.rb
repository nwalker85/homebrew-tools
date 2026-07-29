# frozen_string_literal: true

# Homebrew formula for frs-console.
class FrsConsole < Formula
  desc "Rust/Ratatui operator console for the Forgejo runner scheduler"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/forgejo-runner-scheduler"
  url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/forgejo-runner-scheduler.git",
      tag:      "frs-console-v0.1.4",
      revision: "97d356db07d87b2e3079612fdf433f07b7a70399"
  license "MIT"

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--locked", "--path", "tools/frs-console", "--root", prefix
  end

  test do
    assert_match "Rust/Ratatui operator console", shell_output("#{bin}/frs-console --help")
  end
end
