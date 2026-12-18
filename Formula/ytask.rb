# frozen_string_literal: true

# Homebrew formula for ytask.
class Ytask < Formula
  desc "Sovereign task graph CLI and interactive Kanban flight deck"
  homepage "http://hrafngud.ravenmask.net:3300/nate/runestack"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/runestack.git",
      tag:      "v0.2.5",
      revision: "d43e223aacb0ee0614a5be96c75ba4c8dfdb68eb"
  license :cannot_represent

  depends_on "rust" => :build

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.0",
        revision: "7e0e0c9348b28cb745cfee572faba610f5a51054"
  end

  resource "ratatoskr" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ratatoskr.git",
        tag:      "v0.1.1",
        revision: "5392257501653365fe255359fe8b8181f5b3132f"
  end

  def install
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"
    ratatoskr_dir = Pathname.new(Dir.mktmpdir("ratatoskr"))
    resource("ratatoskr").stage ratatoskr_dir

    dependency = "ravenhelm-observability = { " \
                 "git = \"ssh://git@hrafngud.taild7ad1f.ts.net:2222/" \
                 "nate/ravenhelm-observability-rs.git\", tag = \"v0.1.0\" }"
    local_dependency = "ravenhelm-observability = { " \
                       "path = \"vendor/ravenhelm-observability\" }"
    inreplace "Cargo.toml", dependency, local_dependency

    Dir.glob("crates/*/Cargo.toml").each do |cargo_file|
      inreplace(cargo_file, "../../../../ratatoskrd/crates/", "#{ratatoskr_dir}/crates/", audit_result: false)
    end

    # Add SSH host key for hrafngud.ravenmask.net:2222 so cargo can fetch git deps
    ssh_dir = Pathname.new(ENV["HOME"]).join(".ssh")
    ssh_dir.mkpath
    known_hosts = ssh_dir.join("known_hosts")
    existing = known_hosts.exist? ? File.read(known_hosts) : ""
    key = `ssh-keyscan -p 2222 hrafngud.ravenmask.net 2>/dev/null`.strip
    unless key.empty?
      host_key = key.sub(/^(\S+)\s/, '[\\1]:2222 ')
      File.write(known_hosts, "#{existing}#{host_key}\n") unless existing.include?(host_key)
    end

    system "cargo", "install", "--locked", "--bin", "ytask", "--path", "crates/yggdrasil-task", "--root", prefix
  ensure
    rm_r(ratatoskr_dir) if ratatoskr_dir&.exist?
  end

  test do
    assert_match "Sovereign RLOM Task & Work Graph Operating System", shell_output("#{bin}/ytask --help")
  end
end
