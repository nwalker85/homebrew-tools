# frozen_string_literal: true

# Homebrew formula for yager.
class Yager < Formula
  desc "Rust/Ratatui terminal agent harness for chatting with local lab models"
  homepage "http://hrafngud.ravenmask.net:3300/nate/yager"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/yager.git",
      tag:      "v0.1.0",
      revision: "ad975735ebecc1af9d2c97d0aeb1ccb9a6b0acd0"
  license :cannot_represent

  depends_on "rust" => :build
  depends_on "ripgrep"

  def install
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Terminal agent harness", shell_output("#{bin}/yager --help")
    assert_match "yager 0.1.0", shell_output("#{bin}/yager --version")
  end
end
