# Formula release governance

This tap is Forgejo-canonical. GitHub is a passive mirror and is not a release,
review, or CI control surface for this repository.

## Automated validation

`scripts/ci-validate` is the single CI entry point. The Forgejo workflow runs it
for pushes and pull requests. It:

1. runs every repo-local `test/*_test.rb`;
2. runs `scripts/validate-formulae`, which invokes `ruby -c` for every
   `Formula/*.rb`;
3. enforces the offline source and local-URL debt policy;
4. parses workflow, policy, and release-candidate YAML with Ruby's safe YAML
   loader; and
5. runs `brew audit --formula --strict` when Homebrew is available.

The audit is deliberately offline: CI disables Homebrew auto-update and API
installation and does not request `brew audit --online`.

The workflow uses the substantiated `docker` runner label. Every checked local
Ravenhelm Forgejo workflow uses that label, while no macOS runner label could
be verified. `macos-latest` is therefore treated as unschedulable rather than
used speculatively.

Homebrew is outside the Docker runner contract. When it is unavailable, the CI
driver prints explicit release-only skips for both `brew audit` and
`brew test`; ordinary Forgejo CI does not claim either check ran. This keeps CI
independent of unavailable private-source credentials and macOS-only
dependencies.

On a trusted macOS release host with authorized Forgejo access,
`scripts/ci-validate` runs strict offline `brew audit` when Homebrew is
available. Source installation and `brew test` follow as separate release-gate
commands. Runner scheduling and the hosted Docker job result must still be
verified in Forgejo after a future PR is opened; local contract tests are not
hosted execution proof.

## Immutable source contract

### Forgejo git sources

A private git formula source must use the confirmed canonical Forgejo SSH form:

```text
ssh://git@<confirmed-forgejo-host>:<confirmed-port>/<owner>/<repo>.git
```

Do not infer the host, port, repository name, or path. Confirm them from the
upstream repository before editing a formula.

The source stanza must include both:

- a real SemVer tag, either `vMAJOR.MINOR.PATCH` or a component-prefixed form
  such as `component-vMAJOR.MINOR.PATCH`; and
- the full lowercase 40-character commit revision resolved from that exact tag.

The same rule applies to nested `resource` and `patch` fetches. URL, tag,
revision, checksum, homepage, and mirror values must be static Ruby strings;
dynamic expressions cannot serve as immutable release evidence.

After the upstream change merges and a real tag exists, verify the tag without
guessing:

```sh
git ls-remote --tags "$SOURCE_URL" \
  "refs/tags/$TAG" \
  "refs/tags/$TAG^{}"
```

For an annotated tag, use the peeled `^{}` commit. For a lightweight tag, use
the direct tag revision. Record the exact result in the formula. Never move an
existing tag to repair a release; create a new patch release.

The offline validator proves syntax and the presence of a full commit pin. It
cannot prove that a remote tag currently exists or still resolves to the
recorded commit. That live check belongs in the release evidence.

### Archive sources

An archive source must use the immutable URL confirmed from the real release
and must include a lowercase 64-character SHA-256. Calculate it from the exact
downloaded bytes:

```sh
shasum -a 256 "$ARCHIVE"
```

Record the URL, byte count, and digest in the release evidence. A checksum from
release notes or a different download is not proof. Git sources pinned by both
tag and revision do not use an archive checksum; do not invent one.

## Source-built formula contract

Formulae remain source-built unless a reviewed bottle pipeline exists. The
formula build command must come from a clean checkout of the tagged revision,
not from an unmerged branch or a developer's working tree.

Before creating a formula, record:

- the exact build command, including locked/frozen dependency flags;
- the runtime and build dependencies Homebrew must declare;
- the exact artifact installed into `bin`, `libexec`, or another prefix path;
- a non-destructive smoke command; and
- a literal success result that distinguishes a working CLI from a process that
  merely exits zero.

Do not infer these values for `ioslogs`, `labmon`, or `import-backup`. Their
release-candidate files intentionally leave them null until the merged, tagged
source can be inspected.

## Release flow

1. Merge the upstream implementation PR through its own Forgejo review process.
2. Create a real immutable SemVer tag in the upstream repository.
3. Confirm the upstream repository's canonical source URL.
4. Resolve the tag to its full commit revision with `git ls-remote`.
5. From a clean checkout of that revision, prove the exact locked source build
   and non-destructive smoke command.
6. If using an archive, download the exact immutable artifact and calculate its
   SHA-256.
7. Complete the matching file in `release-candidates/`. No required value may
   remain null and `formula.installable` may change to `true` only in the same
   reviewed change that adds the formula.
8. Add or update `Formula/<name>.rb`.
9. Run the offline repository gate:

   ```sh
   ruby test/tap_validator_test.rb
   scripts/validate-formulae
   scripts/ci-validate
   ```

10. On a trusted macOS release host with authorized private-source access, run:

    ```sh
    brew audit --formula --strict --display-filename Formula/<name>.rb
    brew install --build-from-source Formula/<name>.rb
    brew test <name>
    ```

11. Open a Forgejo PR. Treat a green local run, green Forgejo CI, successful
    install, successful formula test, and merged state as separate evidence.

## Rollback

Before merging a formula update, record the current known-good source URL, tag,
revision, formula commit, install proof, and smoke proof.

- Before merge: fix or abandon the formula branch. No tap rollback is needed.
- After merge: do not move or delete the bad upstream tag. Open a new Forgejo PR
  that either restores the previous known-good source tuple or advances to a
  newly tagged patch release.
- Re-run the complete offline, audit, build, and smoke gates on the rollback or
  forward-fix PR.
- Remove or deprecate a formula only through a separate reviewed PR. A local
  uninstall is not repository rollback proof.

## Existing `file://` debt

`policy/formula-file-url-debt.yml` contains the only permitted local URLs. Each
entry includes an exact formula path, directive, URL, reason, owner, and
remediation reference.

The validator rejects:

- a local URL in any other file or directive;
- an additional occurrence, even in a grandfathered formula;
- missing accountability metadata; and
- an allowance left behind after the matching URL is removed.

The manifest is a bounded record of current debt, not approval for future local
sources.
