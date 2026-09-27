# frozen_string_literal: true

# Homebrew formula for labmon.
class Labmon < Formula
  desc "Lab health and coding-agent presence dashboard"
  homepage "http://hrafngud.ravenmask.net:3300/nate/labmon"
  # RAV-2060: v0.1.1 tags nate/labmon#21's squash-merge commit on `main`.
  # Verified: `git ls-remote ssh://git@hrafngud.ravenmask.net:2222/nate/labmon.git
  # 'refs/tags/v0.1.1^{}'` peels to this exact revision, whose Cargo.toml
  # reads version = "0.1.1".
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/labmon.git",
      tag:      "v0.1.1",
      revision: "cfbe2b130fd71ee20d20dfee5ad5ec0ef9c11a40"
  license :cannot_represent

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
    # RAV-2060: labmon resolves its packaged Ansible catalog/playbooks at
    # runtime relative to its own executable (<prefix>/share/labmon/ansible),
    # never from a compile-time build-directory path. Ship that tree so a
    # packaged install actually has it.
    (pkgshare/"ansible").install "ansible/catalog.json", "ansible/playbooks", "ansible/requirements.yml"
  end

  test do
    assert_match "labmon 0.1.1", shell_output("#{bin}/labmon --version")
    assert_match "Runestack Pitch Black dashboard", shell_output("#{bin}/labmon --help")
    assert_path_exists pkgshare/"ansible/catalog.json"
    assert_predicate pkgshare/"ansible/playbooks", :directory?
    assert_match "\"schema_version\"", shell_output("#{bin}/labmon mjolnir capabilities --json")
  end
end
