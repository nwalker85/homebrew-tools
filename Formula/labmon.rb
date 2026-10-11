# frozen_string_literal: true

# Homebrew formula for labmon.
class Labmon < Formula
  desc "Lab health and coding-agent presence dashboard"
  homepage "http://hrafngud.ravenmask.net:3300/nate/labmon"
  # RAV-2188: v0.1.4 names the labmon main build b113 (Forgejo run 113, task
  # 15997, push to main @ feffb30ce4eb) published as
  # harbor.ravenhelm.dev/ravenmaskos/labmon:b113 @
  # sha256:9377e444e986f4fc447cb01f093c7a9efc5c14ccd60b9d644f8cf48473b306bf
  # (ADR 0007: builds are the unit, releases are names; the tag message records
  # the same digest; b113, sha-feffb30ce4eb and uat resolved to it). It adds
  # nate/labmon#26 (the opnsense_unbound_host_override catalog action and the
  # Norns LAN hosts) and #27 (build lane pin) to v0.1.3 (RAV-2175, b87). Its
  # Cargo.toml still reads 0.1.1; the release doctrine stamps the version at
  # build time (inreplace below), never in app source. A git-url formula has no
  # tarball sha256: `revision` is the pin, and the tag must peel to it.
  # Verified: `git ls-remote ssh://git@hrafngud.ravenmask.net:2222/nate/labmon.git
  # 'refs/tags/v0.1.4^{}'` peels to this exact revision.
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/labmon.git",
      tag:      "v0.1.4",
      revision: "feffb30ce4eb07600c474ee4fc52cd4e87a85784"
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
    %w[norns_control_plane_vip norns_k3s_server_config norns_k3s_rolling_restart
       opnsense_unbound_host_override].each do |action|
      assert_match "\"#{action}\"", capabilities
    end
  end
end
