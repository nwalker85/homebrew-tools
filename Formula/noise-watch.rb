class NoiseWatch < Formula
  desc "Show which macOS apps are producing audio or notifications"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/noise-watch"
  url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/noise-watch.git",
      tag:      "v0.1.0",
      revision: "506fcb853dc021995e1fcafcdf2509636446cc2c"
  license :cannot_represent

  depends_on xcode: :build

  def install
    system "swift", "build", "-c", "release", "--disable-sandbox"
    bin.install ".build/release/noise-watch"
  end

  test do
    assert_match "noise-watch", shell_output("#{bin}/noise-watch --once")
  end
end
