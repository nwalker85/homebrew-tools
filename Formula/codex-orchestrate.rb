# frozen_string_literal: true

# Homebrew formula for codex-orchestrate.
class CodexOrchestrate < Formula
  include Language::Python::Virtualenv

  desc "Task-file driven Codex worker orchestration CLI"
  homepage "http://hrafngud.taild7ad1f.ts.net:3300/nate/codex-orchestrate"
  url "ssh://git@hrafngud.ravenmask.net:2222/nate/codex-orchestrate.git",
      tag:      "v0.4.0",
      revision: "952cd040a883b9f47514259c9af1a5916df56abf"
  license :cannot_represent

  depends_on "libyaml"
  depends_on "python@3.12"

  on_macos do
    on_arm do
      resource "openai-codex-cli-bin" do
        url "https://files.pythonhosted.org/packages/65/eb/64c180514a2cc3e2500e486813f5a8d7f7e349342e9bebd78d99ddd9791a/" \
            "openai_codex_cli_bin-0.144.4-py3-none-macosx_11_0_arm64.whl"
        sha256 "05db505a9c7f020f58b70837a94e00d32a50086986c267bcc44ea97b573d4a05"
      end

      resource "pydantic-core" do
        url "https://files.pythonhosted.org/packages/19/95/6195171e385007300f0f5574592e467c568becce2d937a0b6804f218bc49/" \
            "pydantic_core-2.46.4-cp312-cp312-macosx_11_0_arm64.whl"
        sha256 "962ccbab7b642487b1d8b7df90ef677e03134cf1fd8880bf698649b22a69371f"
      end

      resource "pyyaml" do
        url "https://files.pythonhosted.org/packages/89/a0/6cf41a19a1f2f3feab0e9c0b74134aa2ce6849093d5517a0c550fe37a648/" \
            "pyyaml-6.0.3-cp312-cp312-macosx_11_0_arm64.whl"
        sha256 "fc09d0aa354569bc501d4e787133afc08552722d3ab34836a80547331bb5d4a0"
      end
    end

    on_intel do
      resource "openai-codex-cli-bin" do
        url "https://files.pythonhosted.org/packages/79/30/7e457c007a32aa7333a78438a9f532504c3b77a1ea57e7808855712c2c0f/" \
            "openai_codex_cli_bin-0.144.4-py3-none-macosx_10_9_x86_64.whl"
        sha256 "4d587d152d5f0aa25f21ded4d08aac5150da48639b29fc3e57b2a8b413d06903"
      end

      resource "pydantic-core" do
        url "https://files.pythonhosted.org/packages/ce/8c/af022f0af448d7747c5154288d46b5f2bc5f17366eaa0e23e9aa04d59f3b/" \
            "pydantic_core-2.46.4-cp312-cp312-macosx_10_12_x86_64.whl"
        sha256 "3245406455a5d98187ec35530fd772b1d799b26667980872c8d4614991e2c4a2"
      end

      resource "pyyaml" do
        url "https://files.pythonhosted.org/packages/d1/33/422b98d2195232ca1826284a76852ad5a86fe23e31b009c9886b2d0fb8b2/" \
            "pyyaml-6.0.3-cp312-cp312-macosx_10_13_x86_64.whl"
        sha256 "7f047e29dcae44602496db43be01ad42fc6f1cc0d8cd6c83d342306c32270196"
      end
    end
  end

  on_linux do
    on_arm do
      resource "openai-codex-cli-bin" do
        url "https://files.pythonhosted.org/packages/85/34/921ab692c7ed140941a91e39b84c6deafddb45072793f3a5f6dcbf86f59a/" \
            "openai_codex_cli_bin-0.144.4-py3-none-manylinux_2_17_aarch64.whl"
        sha256 "cd4bb31b8a477a3adba22139c8c493693fa5292ba21e86eef08ace3e96c41294"
      end

      resource "pydantic-core" do
        url "https://files.pythonhosted.org/packages/8e/bc/f47d1ff9cbb1620e1b5b697eef06010035735f07820180e74178226b27b3/" \
            "pydantic_core-2.46.4-cp312-cp312-manylinux_2_17_aarch64.manylinux2014_aarch64.whl"
        sha256 "8233f2947cf85404441fd7e0085f53b10c93e0ee78611099b5c7237e36aacbf7"
      end

      resource "pyyaml" do
        url "https://files.pythonhosted.org/packages/ed/23/7a778b6bd0b9a8039df8b1b1d80e2e2ad78aa04171592c8a5c43a56a6af4/" \
            "pyyaml-6.0.3-cp312-cp312-manylinux2014_aarch64.manylinux_2_17_aarch64.manylinux_2_28_aarch64.whl"
        sha256 "9149cad251584d5fb4981be1ecde53a1ca46c891a79788c0df828d2f166bda28"
      end
    end

    on_intel do
      resource "openai-codex-cli-bin" do
        url "https://files.pythonhosted.org/packages/25/62/39e630cf8b7b2e2444a5a6669235a6cd88004869a25bb7f3f629ed35638c/" \
            "openai_codex_cli_bin-0.144.4-py3-none-manylinux_2_17_x86_64.whl"
        sha256 "4106229c38f37245c3eea8d904426afd45b8bf19831765715647f5402f757c06"
      end

      resource "pydantic-core" do
        url "https://files.pythonhosted.org/packages/5f/97/2aab507d3d00ca626e8e57c1eac6a79e4e5fbcc63eb99733ff55d1717f65/" \
            "pydantic_core-2.46.4-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl"
        sha256 "926c9541b14b12b1681dca8a0b75feb510b06c6341b70a8e500c2fdcff837cce"
      end

      resource "pyyaml" do
        url "https://files.pythonhosted.org/packages/8b/9d/b3589d3877982d4f2329302ef98a8026e7f4443c765c46cfecc8858c6b4b/" \
            "pyyaml-6.0.3-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl"
        sha256 "ba1cc08a7ccde2d2ec775841541641e4548226580ab850948cbfda66a1befcdc"
      end
    end
  end

  resource "ravenhelm-observability" do
    url "ssh://git@hrafngud.ravenmask.net:2222/nate/ravenhelm-observability-py.git",
        tag:      "v0.2.1",
        revision: "dbfcda24a000e70cf06c2747f9a69a7fb0da0264"
  end

  resource "annotated-types" do
    url "https://files.pythonhosted.org/packages/78/b6/6307fbef88d9b5ee7421e68d78a9f162e0da4900bc5f5793f6d3d0e34fb8/" \
        "annotated_types-0.7.0-py3-none-any.whl"
    sha256 "1f02e8b43a8fbbc3f3e0d4f0f4bfc8131bcb4eebe8849b8e5c773f3a1c582a53"
  end

  resource "openai-codex" do
    url "https://files.pythonhosted.org/packages/17/35/5d2a13e38d91278019f18757ac10426d2649b7ec6f031818c792f64559e9/" \
        "openai_codex-0.144.4-py3-none-any.whl"
    sha256 "de1513a6e94b9a8d7728a3b74298bc1469428ade10ba0ef2d5db47dd1cb606f5"
  end

  resource "pydantic" do
    url "https://files.pythonhosted.org/packages/fd/7b/122376b1fd3c62c1ed9dc80c931ace4844b3c55407b6fb2d199377c9736f/" \
        "pydantic-2.13.4-py3-none-any.whl"
    sha256 "45a282cde31d808236fd7ea9d919b128653c8b38b393d1c4ab335c62924d9aba"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/49/d3/b8441a820a491ddfc024b0b0cf0393375b75ea13866d9c66727e54c2fc80/" \
        "typing_extensions-4.16.0-py3-none-any.whl"
    sha256 "481caa481374e813c1b176ada14e97f1f67a4539ce9cfeb3f350d78d6370c2e8"
  end

  resource "typing-inspection" do
    url "https://files.pythonhosted.org/packages/dc/9b/47798a6c91d8bdb567fe2698fe81e0c6b7cb7ef4d13da4114b41d239f65d/" \
        "typing_inspection-0.4.2-py3-none-any.whl"
    sha256 "4ed1cacbdc298c220f1bd249ed5287caa16f34d44ef4e9c3d0cbad5b521545e7"
  end

  def install
    venv = virtualenv_create(libexec, "python3.12")
    resources.select { |resource| resource.url.end_with?(".whl") }.each do |resource|
      resource.stage do
        venv.pip_install Pathname.pwd/resource.downloader.basename
      end
    end
    resource("ravenhelm-observability").stage do
      venv.site_packages.install "src/ravenhelm_observability"
    end
    venv.site_packages.install "src/codex_orchestrate"
    entrypoint = "from codex_orchestrate.cli import main; raise SystemExit(main())"
    (bin/"codex-orchestrate").write_env_script libexec/"bin/python",
                                                "-c '#{entrypoint}'",
                                                {}
  end

  test do
    assert_match "codex-orchestrate 0.4.0", shell_output("#{bin}/codex-orchestrate --version")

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
