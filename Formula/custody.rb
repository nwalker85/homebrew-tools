# frozen_string_literal: true

# Homebrew formula for custody.
class Custody < Formula
  desc "Checkout Custody Standard companion CLI"
  homepage "http://hrafngud.ravenmask.net:3300/nate/custody"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/custody.git",
      tag:      "v0.2.0",
      revision: "aae2b7351093a223dcd6e3a84a08c553615e93d9"
  license "MIT"

  depends_on "go" => :build

  def install
    system "go", "build", "-trimpath", "-o", bin/"custody", "./cmd/custody"
  end

  test do
    assert_match "custody 0.2.0", shell_output("#{bin}/custody --version")
    assert_match "custody refs", shell_output("#{bin}/custody --help")
    assert_match "Checkout Custody Standard", shell_output("#{bin}/custody --help")
    assert_match "project-factory",
                 shell_output("#{bin}/custody where https://forgejo.ravenhelm.dev/nate/project-factory")
  end
end
