class NoiseWatch < Formula
  desc "Show which macOS apps are producing audio or notifications"
  homepage "https://github.com/nwalker85/noise-watch"
  url "https://github.com/nwalker85/noise-watch/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "1396dea96bed2bc8c3a577cb8049ef45302ebcc549bed195dbf3182059d90e27"
  license "MIT"

  depends_on xcode: ["15.0", :build]
  depends_on macos: :sonoma

  def install
    system "swift", "build", "-c", "release", "--disable-sandbox"
    bin.install ".build/release/noise-watch"
  end

  test do
    assert_match "0.3.0", shell_output("#{bin}/noise-watch --version")
    assert_match "Who just made noise", shell_output("#{bin}/noise-watch --help")
  end
end
