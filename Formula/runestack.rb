# frozen_string_literal: true

# Homebrew formula for runestack.
class Runestack < Formula
  desc "Sovereign AI runtime daemon and kernel for the Yggdrasil grammar"
  homepage "http://hrafngud.ravenmask.net:3300/nate/runestack"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/runestack.git",
      tag:      "v0.2.2",
      revision: "be2b4ef422c164a594225e6e586a663bbaf28e94"
  license :cannot_represent

  depends_on "rust" => :build

  resource "ratatoskr" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ratatoskr.git",
        tag:      "v0.1.1",
        revision: "071d9471ae4c38f25ef7c7bb591fc7885a4893da"
  end

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-rs.git",
        tag:      "v0.1.0",
        revision: "7e0e0c9348b28cb745cfee572faba610f5a51054"
  end

  def install
    # yggdrasil-replication depends on a sibling checkout of ratatoskr, and ratatoskr's
    # crates inherit from its own [workspace.package]. Staging it *inside* this
    # workspace makes cargo resolve that inheritance against this root and fail, so it
    # is staged beside buildpath and referenced absolutely.
    ratatoskr = buildpath.parent/"ratatoskr-vendor"
    resource("ratatoskr").stage ratatoskr
    resource("ravenhelm-observability").stage buildpath/"vendor/ravenhelm-observability"

    # Six crates point at ../../../../ratatoskrd; repoint every one of them.
    Dir.glob("crates/*/Cargo.toml").each do |manifest|
      next unless File.read(manifest).include?("ratatoskrd/crates/")

      inreplace manifest,
                'path = "../../../../ratatoskrd/crates/',
                "path = \"#{ratatoskr}/crates/"
    end

    dependency = "ravenhelm-observability = { " \
                 "git = \"ssh://git@hrafngud.taild7ad1f.ts.net:2222/" \
                 "nate/ravenhelm-observability-rs.git\", tag = \"v0.1.0\" }"
    local_dependency = "ravenhelm-observability = { " \
                       "path = \"vendor/ravenhelm-observability\" }"
    inreplace "Cargo.toml", dependency, local_dependency
    # Both surfaces from one source tree: the daemon and the yflow pipeline CLI.
    system "cargo", "install", *std_cargo_args(path: ".")
    system "cargo", "install", *std_cargo_args(path: "crates/yggdrasil-flow")
  end

  def caveats
    <<~EOS
      yflow is stateless. Scaffold and verify a first flow with:
        yflow init my_workflow --template webhook
        yflow check my_workflow.yaml
        yflow run my_workflow.yaml --step-timeout-ms 600000

      `yflow serve` is the webhook daemon (default port 8787) and reads flow
      YAML from --dir; YFLOW_STEP_TIMEOUT_MS sets its per-stage deadline.
      Durable run checkpoints go to --state-dir or YFLOW_STATE_DIR.
    EOS
  end

  test do
    assert_match "Sovereign AI Runtime Daemon", shell_output("#{bin}/runestack --help")
    assert_match(/runestack \d+\.\d+\.\d+/, shell_output("#{bin}/runestack --version"))
    assert_match "--port", shell_output("#{bin}/runestack serve --help")

    assert_match "Execute a workflow", shell_output("#{bin}/yflow --help")
    assert_match "step-timeout-ms", shell_output("#{bin}/yflow run --help")

    # First-run path: scaffold a template, then prove it is a sound net.
    system bin/"yflow", "init", "smoke_flow", "--template", "webhook"
    assert_path_exists testpath/"smoke_flow.yaml"
    system bin/"yflow", "check", "smoke_flow.yaml"
  end
end
