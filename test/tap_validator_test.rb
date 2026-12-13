# frozen_string_literal: true

require "fileutils"
require "minitest/autorun"
require "open3"
require "rbconfig"
require "tmpdir"
require "yaml"

class TapValidatorTest < Minitest::Test
  CI_VALIDATOR = File.expand_path("../scripts/ci-validate", __dir__)
  VALIDATOR = File.expand_path("../scripts/validate-formulae", __dir__)
  WORKFLOW = File.expand_path("../.forgejo/workflows/tap-validation.yml", __dir__)

  def setup
    @root = Dir.mktmpdir("tap-validator-test")
    FileUtils.mkdir_p(File.join(@root, "Formula"))
    FileUtils.mkdir_p(File.join(@root, "policy"))
    File.write(File.join(@root, "policy/formula-file-url-debt.yml"), <<~YAML)
      version: 1
      debts: []
    YAML
  end

  def teardown
    FileUtils.remove_entry(@root)
  end

  def test_rejects_an_unapproved_file_url
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "file:///tmp/sample"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "unapproved file:// URL"
  end

  def test_rejects_a_file_url_split_across_ruby_string_literals
    write_formula("sample.rb", <<~'RUBY')
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "file://" \
            "/tmp/sample"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "unapproved file:// URL file:///tmp/sample"
  end

  def test_rejects_a_file_homepage_split_across_ruby_string_literals
    write_formula("sample.rb", <<~'RUBY')
      class Sample < Formula
        desc "Test formula"
        homepage "file://" \
            "/tmp/sample"
        url "https://example.invalid/sample-v1.2.3.tar.gz"
        sha256 "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "unapproved file:// URL file:///tmp/sample (homepage)"
  end

  def test_rejects_a_file_mirror_split_across_ruby_string_literals
    write_formula("sample.rb", <<~'RUBY')
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "https://example.invalid/sample-v1.2.3.tar.gz"
        mirror "file://" \
            "/tmp/sample"
        sha256 "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "unapproved file:// URL file:///tmp/sample (mirror)"
  end

  def test_allows_exactly_declared_file_url_debt
    write_formula("legacy.rb", <<~RUBY)
      class Legacy < Formula
        desc "Legacy test formula"
        homepage "file:///tmp/legacy"
        url "file:///tmp/legacy"
        license "MIT"
      end
    RUBY
    write_manifest(<<~YAML)
      version: 1
      debts:
        - path: Formula/legacy.rb
          reason: Existing local-only source predates tap policy.
          owner: release-engineering
          remediation: docs/formula-drift.md#legacy-debt
          allowances:
            - directive: homepage
              url: file:///tmp/legacy
            - directive: url
              url: file:///tmp/legacy
    YAML

    stdout, stderr, status = run_validator

    assert status.success?, stdout + stderr
  end

  def test_rejects_expanded_file_url_debt_on_an_approved_path
    write_formula("legacy.rb", <<~RUBY)
      class Legacy < Formula
        desc "Legacy test formula"
        homepage "file:///tmp/legacy"
        url "file:///tmp/legacy"
        mirror "file:///tmp/new-source"
        license "MIT"
      end
    RUBY
    write_manifest(legacy_manifest)

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "unapproved file:// URL file:///tmp/new-source"
  end

  def test_rejects_a_stale_file_url_debt_allowance
    write_formula("legacy.rb", <<~RUBY)
      class Legacy < Formula
        desc "Legacy test formula"
        homepage "https://example.invalid/legacy"
        url "https://example.invalid/legacy-1.0.0.tar.gz"
        sha256 "#{"a" * 64}"
        license "MIT"
      end
    RUBY
    write_manifest(legacy_manifest)

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "stale file:// debt allowance"
  end

  def test_rejects_debt_without_required_accountability_metadata
    write_formula("legacy.rb", <<~RUBY)
      class Legacy < Formula
        desc "Legacy test formula"
        homepage "file:///tmp/legacy"
        url "file:///tmp/legacy"
        license "MIT"
      end
    RUBY
    write_manifest(<<~YAML)
      version: 1
      debts:
        - path: Formula/legacy.rb
          reason: Existing local-only source predates tap policy.
          remediation: docs/formula-drift.md#legacy-debt
          allowances:
            - directive: homepage
              url: file:///tmp/legacy
            - directive: url
              url: file:///tmp/legacy
    YAML

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "missing required owner"
  end

  def test_rejects_a_formula_with_invalid_ruby_syntax
    write_formula("broken.rb", <<~RUBY)
      class Broken < Formula
        desc "Broken formula"
        homepage "https://example.invalid/broken"
        url "https://example.invalid/broken-1.0.0.tar.gz"
        sha256 "#{"a" * 64}"
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "Ruby syntax check failed"
  end

  def test_rejects_a_tap_with_no_formulae
    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "no Formula/*.rb files found"
  end

  def test_rejects_a_forgejo_source_without_a_full_revision
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag: "v1.2.3"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "revision must be a full lowercase 40-character commit"
  end

  def test_rejects_a_non_semver_forgejo_tag
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "latest",
            revision: "#{"a" * 40}"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "tag must be SemVer"
  end

  def test_ignores_commented_source_attributes
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            # tag: "v1.2.3", revision: "#{"a" * 40}"
            tag:      "latest",
            revision: "#{"b" * 40}"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "tag must be SemVer"
  end

  def test_rejects_a_dynamic_tag_expression_with_a_valid_fallback_literal
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      ENV.fetch("v1.2.3", "latest"),
            revision: "#{"a" * 40}"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "tag must be SemVer"
  end

  def test_rejects_a_numeric_semver_prerelease_with_a_leading_zero
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "v1.2.3-01",
            revision: "#{"a" * 40}"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "tag must be SemVer"
  end

  def test_accepts_semver_prerelease_zero_and_build_metadata
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "sample-v1.2.3-0.alpha+build.01",
            revision: "#{"a" * 40}"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    assert status.success?, stdout + stderr
  end

  def test_rejects_a_noncanonical_git_source_url
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "git@hrafngud.ravenmask.net:nate/sample.git",
            tag:      "v1.2.3",
            revision: "#{"a" * 40}"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "git source must use canonical Forgejo SSH syntax"
  end

  def test_rejects_the_retired_tailnet_hostname_even_with_otherwise_valid_syntax
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.taild7ad1f.ts.net:2222/nate/sample.git",
            tag:      "v1.2.3",
            revision: "#{"a" * 40}"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "git source must use canonical Forgejo SSH syntax"
  end

  def test_rejects_an_archive_source_without_a_sha256
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "https://example.invalid/sample-v1.2.3.tar.gz"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "archive source must have a lowercase 64-character sha256"
  end

  def test_accepts_a_pinned_forgejo_component_tag
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "sample-cli-v1.2.3",
            revision: "#{"a" * 40}"
        license "MIT"
      end
    RUBY

    stdout, stderr, status = run_validator

    assert status.success?, stdout + stderr
  end

  def test_rejects_an_unpinned_nested_forgejo_resource
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "v1.2.3",
            revision: "#{"a" * 40}"
        license "MIT"

        resource "nested" do
          url "ssh://git@hrafngud.ravenmask.net:2222/nate/nested.git",
              tag: "v0.4.0"
        end
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "resource nested revision must be a full lowercase 40-character commit"
  end

  def test_rejects_a_parenthesized_single_quoted_nested_branch_source
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "v1.2.3",
            revision: "#{"a" * 40}"
        license "MIT"

        resource "nested" do
          url('ssh://git@hrafngud.ravenmask.net:2222/nate/nested.git', branch: 'main')
        end
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "resource nested Forgejo tag must be SemVer"
  end

  def test_rejects_a_nested_archive_without_a_sha256
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "v1.2.3",
            revision: "#{"a" * 40}"
        license "MIT"

        resource "nested" do
          url "https://example.invalid/nested-0.4.0.tar.gz"
        end
      end
    RUBY

    stdout, stderr, status = run_validator

    refute status.success?
    assert_includes stdout + stderr, "resource nested archive must have a lowercase 64-character sha256"
  end

  def test_accepts_pinned_nested_git_and_archive_resources
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "v1.2.3",
            revision: "#{"a" * 40}"
        license "MIT"

        resource "nested-git" do
          url "ssh://git@hrafngud.ravenmask.net:2222/nate/nested.git",
              tag:      "nested-v0.4.0",
              revision: "#{"b" * 40}"
        end

        resource "nested-archive" do
          url "https://example.invalid/nested-0.4.0.tar.gz"
          sha256 "#{"c" * 64}"
        end
      end
    RUBY

    stdout, stderr, status = run_validator

    assert status.success?, stdout + stderr
  end

  def test_ci_driver_runs_offline_gates_and_reports_release_only_brew_checks_without_brew
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "v1.2.3",
            revision: "#{"a" * 40}"
        license "MIT"
      end
    RUBY
    write_workflow("tap-validation.yml", <<~YAML)
      name: Test validation
      "on":
        pull_request:
      jobs:
        validate:
          runs-on: docker
          steps:
            - run: scripts/ci-validate
    YAML

    stdout, stderr, status = run_ci_without_brew

    assert status.success?, stdout + stderr
    assert_includes stdout, "PASS formula syntax and policy gate"
    assert_includes stdout, "PASS YAML syntax gate"
    assert_includes stdout, "SKIP brew audit: release-only"
    assert_includes stdout, "SKIP brew test: release-only"
  end

  def test_ci_driver_rejects_invalid_yaml_without_homebrew
    write_formula("sample.rb", <<~RUBY)
      class Sample < Formula
        desc "Test formula"
        homepage "https://example.invalid/sample"
        url "ssh://git@hrafngud.ravenmask.net:2222/nate/sample.git",
            tag:      "v1.2.3",
            revision: "#{"a" * 40}"
        license "MIT"
      end
    RUBY
    write_workflow("broken.yml", <<~YAML)
      name: Broken validation
      jobs:
        validate:
          steps: [
    YAML

    stdout, stderr, status = run_ci_without_brew

    refute status.success?
    assert_includes stdout + stderr, "YAML syntax check failed"
  end

  def test_forgejo_workflow_routes_pushes_and_pull_requests_to_the_ci_driver
    assert File.exist?(WORKFLOW), "Forgejo validation workflow is missing"

    workflow = YAML.safe_load_file(WORKFLOW, permitted_classes: [], aliases: false)
    events = workflow["on"] || workflow[true]
    assert events.key?("push")
    assert events.key?("pull_request")

    steps = workflow.fetch("jobs").fetch("validate").fetch("steps")
    assert steps.any? { |step| step["uses"] == "https://code.forgejo.org/actions/checkout@v4" }
    assert steps.any? { |step| step["run"] == "scripts/ci-validate" }
  end

  def test_forgejo_workflow_uses_the_substantiated_docker_runner_label
    workflow = YAML.safe_load_file(WORKFLOW, permitted_classes: [], aliases: false)
    runner_label = workflow.fetch("jobs").fetch("validate").fetch("runs-on")

    assert_equal "docker", runner_label
  end

  def test_forgejo_workflow_installs_ruby_before_running_validation
    workflow = YAML.safe_load_file(WORKFLOW, permitted_classes: [], aliases: false)
    steps = workflow.fetch("jobs").fetch("validate").fetch("steps")
    bootstrap_index = steps.index do |step|
      commands = step["run"].to_s.lines.map(&:strip).reject(&:empty?)
      commands == [
        "apt-get update",
        "apt-get install -y --no-install-recommends ruby-full"
      ]
    end
    validation_index = steps.index { |step| step["run"] == "scripts/ci-validate" }

    refute_nil bootstrap_index, "workflow must install ruby-full with apt before validation"
    assert_operator bootstrap_index, :<, validation_index if bootstrap_index
  end

  def test_tagged_ios_tool_candidates_are_promoted_with_exact_release_evidence
    {
      "ioslogs" => {
        "repository" => "nate/ioslogs",
        "revision" => "a03cfdf4fbcab9368703a1042056caafbc0a4f5e",
        "build" => 'cd cli && cargo install --locked --path . --root "$PREFIX"',
        "artifact" => "bin/ioslogs",
        "smoke" => "ioslogs --version && ioslogs --help",
        "expected" => "version stdout: ioslogs 0.1.0; help contains: ioslogs — umbrella CLI for ioslogs workflows",
        "runtime_dependencies" => %w[nate/tools/import-backup nate/tools/labmon]
      },
      "labmon" => {
        "repository" => "nate/labmon",
        # RAV-2060: bumped past the shared 2026-07-30/v0.1.0 baseline below —
        # v0.1.1 packages the Mjolnir Ansible tree into share/labmon/ansible
        # and fixes runtime path resolution. Live-verified 2026-09-27:
        # `git ls-remote ssh://git@hrafngud.ravenmask.net:2222/nate/labmon.git
        # 'refs/tags/v0.1.1^{}'` peels to this revision.
        "observed_at" => "2026-09-27",
        "tag" => "v0.1.1",
        "revision" => "cfbe2b130fd71ee20d20dfee5ad5ec0ef9c11a40",
        "build" => 'cargo install --locked --path . --root "$PREFIX"',
        "artifact" => "bin/labmon",
        "smoke" => "labmon --version && labmon --help",
        "expected" => "version stdout: labmon 0.1.1; help contains: Runestack Pitch Black dashboard",
        "runtime_dependencies" => []
      },
      "import-backup" => {
        "repository" => "nate/import-backup",
        "revision" => "f46945a109d7c5560aab5aed9ae6230509efbac3",
        "build" => 'cargo install --locked --path . --root "$PREFIX"',
        "artifact" => "bin/import-backup",
        "smoke" => "import-backup --version && import-backup --help",
        "expected" => "version stdout: import-backup 0.1.0; help contains: iOS backup ingest with provenance",
        "runtime_dependencies" => []
      }
    }.each do |tool, expected|
      path = File.expand_path("../release-candidates/#{tool}.yml", __dir__)
      assert File.exist?(path), "missing release candidate metadata for #{tool}"

      candidate = YAML.safe_load_file(path, permitted_classes: [], aliases: false)
      expected_tag = expected["tag"] || "v0.1.0"
      expected_observed_at = expected["observed_at"] || "2026-07-30"
      assert_equal 1, candidate["schema_version"]
      assert_equal tool, candidate["tool"]
      assert_equal expected["repository"], candidate.dig("upstream", "repository")
      assert_equal expected_observed_at, candidate.dig("evidence", "observed_at")
      assert_equal "live-forgejo-tag-and-isolated-source-build", candidate.dig("evidence", "source")
      assert_equal [expected_tag], candidate.dig("evidence", "tags")
      assert_equal "tagged-and-verified", candidate.dig("release", "status")
      assert_equal expected_tag, candidate.dig("release", "tag")
      assert_equal expected["revision"], candidate.dig("release", "revision")
      assert_equal(
        "ssh://git@hrafngud.ravenmask.net:2222/#{expected['repository']}.git",
        candidate.dig("release", "source_url")
      )
      assert_nil candidate.dig("release", "archive_sha256")
      assert_equal true, candidate.dig("formula", "installable")
      assert_equal "Formula/#{tool}.rb", candidate.dig("formula", "path")
      assert_equal expected["build"], candidate.dig("build", "command")
      assert_equal "succeeded", candidate.dig("build", "result")
      assert_equal expected["artifact"], candidate.dig("build", "artifact")
      assert_equal expected["smoke"], candidate.dig("smoke", "command")
      assert_equal expected["expected"], candidate.dig("smoke", "expected")
      assert_equal "succeeded", candidate.dig("smoke", "result")
      assert_equal expected["runtime_dependencies"], candidate.dig("formula", "runtime_dependencies")
      assert File.exist?(File.expand_path("../Formula/#{tool}.rb", __dir__))
    end

    ioslogs_formula = File.read(File.expand_path("../Formula/ioslogs.rb", __dir__))
    assert_includes ioslogs_formula, 'depends_on "nate/tools/import-backup"'
    assert_includes ioslogs_formula, 'depends_on "nate/tools/labmon"'

    import_candidate = YAML.safe_load_file(
      File.expand_path("../release-candidates/import-backup.yml", __dir__),
      permitted_classes: [],
      aliases: false
    )
    assert_equal(
      "Packaging-only; version/help do not exercise a real backup import.",
      import_candidate.dig("operational", "smoke_scope")
    )
    assert_includes(
      import_candidate.dig("operational", "requirements"),
      "Set IOSLOGS_DIR or pass --ioslogs to a checkout containing tools/ingest/sources.json and Python loaders."
    )
    assert_includes(
      import_candidate.dig("operational", "requirements"),
      "Use bin/import-backup or equivalent injected ClickHouse, regen-token, and media-venv bootstrap for real imports."
    )
  end

  private

  def run_ci_without_brew
    isolated_path = File.join(@root, "bin")
    FileUtils.mkdir_p(isolated_path)
    FileUtils.ln_s(RbConfig.ruby, File.join(isolated_path, "ruby"))

    Open3.capture3(
      { "PATH" => isolated_path, "RUBY" => RbConfig.ruby },
      "/bin/bash", CI_VALIDATOR, "--root", @root
    )
  end

  def run_validator
    Open3.capture3(RbConfig.ruby, VALIDATOR, "--root", @root)
  end

  def write_formula(name, content)
    File.write(File.join(@root, "Formula", name), content)
  end

  def write_workflow(name, content)
    workflow_dir = File.join(@root, ".forgejo/workflows")
    FileUtils.mkdir_p(workflow_dir)
    File.write(File.join(workflow_dir, name), content)
  end

  def write_manifest(content)
    File.write(File.join(@root, "policy/formula-file-url-debt.yml"), content)
  end

  def legacy_manifest
    <<~YAML
      version: 1
      debts:
        - path: Formula/legacy.rb
          reason: Existing local-only source predates tap policy.
          owner: release-engineering
          remediation: docs/formula-drift.md#legacy-debt
          allowances:
            - directive: homepage
              url: file:///tmp/legacy
            - directive: url
              url: file:///tmp/legacy
    YAML
  end
end
