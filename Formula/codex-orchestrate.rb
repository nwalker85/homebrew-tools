# frozen_string_literal: true

# Homebrew formula for codex-orchestrate.
class CodexOrchestrate < Formula
  include Language::Python::Virtualenv

  desc "Task-file driven Codex worker orchestration CLI"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/codex-orchestrate"
  url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/codex-orchestrate.git",
      tag:      "v0.2.0",
      revision: "88ed59e81abc42d5da2ec0b48ff58a1fef67456e"
  license :cannot_represent

  depends_on "libyaml"
  depends_on "python@3.12"

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/05/8e/961c0007c59b8dd7729d542c61a4d537767a59645b82a0b521206e1e25c2/" \
        "pyyaml-6.0.3.tar.gz"
    sha256 "d76623373421df22fb4cf8817020cbb7ef15c725b9d5e45f17e189bfc384190f"
  end

  def install
    venv = virtualenv_create(libexec, "python3.12")
    venv.pip_install resource("pyyaml")
    venv.site_packages.install "src/codex_orchestrate"
    entrypoint = "from codex_orchestrate.cli import main; raise SystemExit(main())"
    (bin/"codex-orchestrate").write_env_script libexec/"bin/python",
                                                "-c '#{entrypoint}'",
                                                {}
  end

  test do
    assert_match "codex-orchestrate 0.2.0", shell_output("#{bin}/codex-orchestrate --version")

    (testpath/"workflow.yaml").write <<~YAML
      name: brew-smoke
      tasks:
        - id: worker
          prompt: say ok
      synthesis:
        enabled: true
        prompt: summarize
    YAML

    output = shell_output("#{bin}/codex-orchestrate run workflow.yaml --dry-run " \
                          "--output-root #{testpath}/runs --json")
    assert_match '"task_id": "worker"', output
    assert_match '"task_id": "synthesis"', output
  end
end
