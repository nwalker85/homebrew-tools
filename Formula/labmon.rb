# frozen_string_literal: true

# Homebrew formula for labmon.
class Labmon < Formula
  desc "Lab health and coding-agent presence dashboard"
  homepage "http://hrafngud.ravenmask.net:3300/nate/labmon"
  # RAV-2175: v0.1.3 names the labmon main build b87 (Forgejo run 87, push to
  # main @ 35e14de58d6c) published as
  # harbor.ravenhelm.dev/ravenmaskos/labmon:b87 @
  # sha256:a01b9f906ddae1a56d5537f7b1c8951cc6f72738857b90088ae9a6db5cef04e6
  # (ADR 0007: builds are the unit, releases are names; the tag message records
  # the same digest). It carries nate/labmon#24 (the Norns control-plane LAN VIP
  # roles, playbooks and catalog entries) and #25 (docs). It supersedes the
  # never-shipped v0.1.2 formula (release/rav-2139-labmon-v012, PR #99). Its
  # Cargo.toml still reads 0.1.1;
  # the release doctrine stamps the version at build time (inreplace below),
  # never in app source.
  # Verified: `git ls-remote ssh://git@hrafngud.ravenmask.net:2222/nate/labmon.git
  # 'refs/tags/v0.1.3^{}'` peels to this exact revision.
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/labmon.git",
      tag:      "v0.1.3",
      revision: "35e14de58d6cc62514aafbda9e82079d73f88b7c"
  license :cannot_represent

  depends_on "rust" => :build

  def install
    inreplace "Cargo.toml", /^version = .*/, "version = \"#{version}\""
    inreplace "Cargo.lock", /name = "labmon"\nversion = "[0-9.]+"/, "name = \"labmon\"\nversion = \"#{version}\""
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
    # RAV-2060: labmon resolves its packaged Ansible catalog/playbooks at
    # runtime relative to its own executable (<prefix>/share/labmon/ansible),
    # never from a compile-time build-directory path. Ship that tree so a
    # packaged install actually has it.
    # RAV-2175: the Norns playbooks load their roles by path
    # (`{{ playbook_dir }}/../roles/<name>`), so roles/ ships beside playbooks/.
    # The control tree (~/.config/labmon/ansible: ansible.cfg + inventory) is
    # host configuration and stays out of the keg.
    (pkgshare/"ansible").install "ansible/catalog.json", "ansible/playbooks", "ansible/roles",
                                 "ansible/requirements.yml"
  end

  test do
    assert_match "labmon #{version}", shell_output("#{bin}/labmon --version")
    assert_match "Runestack Pitch Black dashboard", shell_output("#{bin}/labmon --help")
    assert_path_exists pkgshare/"ansible/catalog.json"
    assert_predicate pkgshare/"ansible/playbooks", :directory?
    assert_predicate pkgshare/"ansible/roles/k3s_server_config", :directory?
    assert_predicate pkgshare/"ansible/roles/norns_control_plane_vip", :directory?
    capabilities = shell_output("#{bin}/labmon mjolnir capabilities --json")
    assert_match "\"schema_version\"", capabilities
    %w[norns_control_plane_vip norns_k3s_server_config norns_k3s_rolling_restart].each do |action|
      assert_match "\"#{action}\"", capabilities
    end
  end
end
