# frozen_string_literal: true

# Homebrew formula for doom.
class Doom < Formula
  desc "Latveria thought-container engine and RedZone command deck"
  homepage "http://hrafngud.ravenmask.net:3300/nate/doomstadt"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/doomstadt.git",
      tag:      "v0.1.32",
      revision: "4e7e0a207f4b858a4d2e60e6b779fc5da45871ac"
  license :cannot_represent

  depends_on "rust" => :build
  depends_on "python@3.12"
  depends_on "tmux"

  resource "nats-py" do
    url "https://files.pythonhosted.org/packages/02/f0/fc5e93f2b0dd14a202590ad9d30eda1955ea872039b5204357348d0f4b1e/nats_py-2.15.0.tar.gz"
    sha256 "6622c547d9a7d2313d9c147d46c386188f4ec2c7b5c9f9a0438a4d1b55f54a93"
  end

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-py.git",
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

    resource("nats-py").stage do
      cp_r "src/nats", site_packages
    end

    (libexec/"bin").mkpath
    (libexec/"bin/doom").write <<~EOS
      #!/bin/bash
      export PYTHONPATH="#{site_packages}${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{python}" -m doom "$@"
    EOS
    chmod 0755, libexec/"bin/doom"
    bin.install_symlink libexec/"bin/doom"

    (libexec/"bin/doom-launch-broker").write <<~EOS
      #!/bin/bash
      export PYTHONPATH="#{site_packages}${PYTHONPATH:+:$PYTHONPATH}"
      exec "#{python}" -m doom.launch_broker.cli "$@"
    EOS
    chmod 0755, libexec/"bin/doom-launch-broker"
    bin.install_symlink libexec/"bin/doom-launch-broker"

    cd "engine" do
      system "cargo", "install", "--locked", "--path", "crates/doom-tui", "--root", prefix
    end
  end

  test do
    assert_match "doom #{version}", shell_output("#{bin}/doom --version")
    assert_match "--blocked-on", shell_output("#{bin}/doom set --help")

    ENV["DOOM_HOME"] = testpath/"latveria"
    assert_match "doom hub ready", shell_output("#{bin}/doom hub")
    assert_match '"mode": "status"', shell_output("#{bin}/doom hub --status --json")
    assert_match(/doom wire|DOOMSTADT — WIRE/, shell_output("#{bin}/doom ui --wire --once"))
    assert_match(/redzone director|DOOMSTADT — REDZONE/, shell_output("#{bin}/doom ui --redzone --once"))
  end
end
