# frozen_string_literal: true

# Homebrew formula for yager.
class Yager < Formula
  desc "Rust/Ratatui terminal agent harness for chatting with local lab models"
  homepage "http://hrafngud.ravenmask.net:3300/nate/yager"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/yager.git",
      tag:      "v0.1.33",
      revision: "4fb576725bfb143c949ec0f2f1dfe5a0bbc5ae57"
  license :cannot_represent

  depends_on "rust" => :build
  depends_on "nate/tools/rhleaf"
  depends_on "ripgrep"

  on_linux do
    depends_on "pkg-config" => :build
    depends_on "alsa-lib"
  end

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.33",
        revision: "4fb576725bfb143c949ec0f2f1dfe5a0bbc5ae57"
  end

  def install
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"
    dependency = "ravenhelm-observability = { " \
                 "git = \"ssh://git@hrafngud.ravenmask.net:2222/" \
                 "nate/ravenhelm-observability-rs.git\", tag = \"v0.1.0\" }"
    local_dependency = "ravenhelm-observability = { " \
                       "path = \"vendor/ravenhelm-observability\" }"
    inreplace "Cargo.toml", dependency, local_dependency
    inreplace "Cargo.toml", /^version = .*/, "version = \"#{version}\""
    inreplace "Cargo.lock", /name = "yager"\nversion = "[0-9.]+"/, "name = \"yager\"\nversion = \"#{version}\""
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "agent harness", shell_output("#{bin}/yager --help")
    assert_match "yager #{version}", shell_output("#{bin}/yager --version")
    assert_match "--task-id", shell_output("#{bin}/yager run --help")
  end
end
