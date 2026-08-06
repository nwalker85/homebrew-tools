# frozen_string_literal: true

# Homebrew formula for doom.
class Doom < Formula
  desc "Latveria thought-container engine and RedZone command deck"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/doomstadt"
  url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/doomstadt.git",
      tag:      "v0.1.19",
      revision: "d3945aad9973ddf86484cf8bc5d05257590872e2"
  license :cannot_represent

  depends_on "rust" => :build
  depends_on "python@3.12"
  depends_on "tmux"

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/ravenhelm-observability-py.git",
        tag:      "v0.2.1",
        revision: "dbfcda24a000e70cf06c2747f9a69a7fb0da0264"
  end

  def install
    python = formula_opt_bin("python@3.12")/"python3.12"
    site_packages = libexec/"lib/python3.12/site-packages"

    site_packages.mkpath
    cp_r "engine/src/doom", site_packages

    resource("ravenhelm-observability").stage do
      cp_r "src/ravenhelm_observability", site_packages
    end

    (libexec/"bin").mkpath
    (libexec/"bin/doom").write <<~EOS
      #!/bin/bash
      export PYTHONPATH="#{site_packages}${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{python}" -m doom "$@"
    EOS
    chmod 0755, libexec/"bin/doom"
    bin.install_symlink libexec/"bin/doom"

    cd "engine" do
      system "cargo", "install", "--locked", "--path", "crates/doom-tui", "--root", prefix
    end
  end

  test do
    assert_match "doom 0.1.19", shell_output("#{bin}/doom --version")

    ENV["DOOM_HOME"] = testpath/"latveria"
    assert_match "doom hub ready", shell_output("#{bin}/doom hub")
    assert_match '"mode": "status"', shell_output("#{bin}/doom hub --status --json")
    assert_match "doom wire", shell_output("#{bin}/doom ui --wire --once")
    assert_match "redzone director", shell_output("#{bin}/doom ui --redzone --once")
  end
end
