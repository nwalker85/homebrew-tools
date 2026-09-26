# Open formula PR drift

## Evidence boundary

The supervisor supplied authenticated read-only Forgejo state for 2026-07-29:
all four PRs below are open and unmerged. This task did not query Forgejo.
Version and formula-shape comparisons below come only from the supplied branch
names/state and safe inspection of local git refs in this worktree.

No PR was opened, closed, merged, superseded, rebased, or edited.

## Current comparison

| PR | Branch | Proposed change | Current `origin/main` | Documented drift |
| --- | --- | --- | --- | --- |
| #5 | `codex/frs-console-v0.1.2` | `frs-console-v0.1.2` | `frs-console-v0.1.4` | Older than both main and open PR #8. No close or supersede action was taken. |
| #8 | `frs-console-0.1.6` | `frs-console-v0.1.6` | `frs-console-v0.1.4` | Newer open formula update. No merge or supersede action was taken. |
| #10 | `codex/hc-v0.1.4` | `hc` `v0.1.4` plus an added help smoke assertion | `hc` `v0.1.3` | Both branch and main retain the same local `file://` homepage and source. The PR does not remediate `HC-DEBT-001`. No PR action was taken. |
| #18 | `formula/codex-orchestrate-v0.3.1` | `codex-orchestrate` `v0.3.1` and matching version smoke assertion | `codex-orchestrate` `v0.3.0` | Newer open formula update. No merge or supersede action was taken. |

The two `frs-console` PRs overlap, but documenting that relationship is not
authorization to close or supersede either PR.

## `hc` local-source debt (`HC-DEBT-001`)

`Formula/hc.rb` on current `origin/main` contains exactly two committed local
URLs:

- the `homepage` directive; and
- the top-level `url` directive.

`policy/formula-file-url-debt.yml` records those exact uses. The baseline allows
neither a third use nor a changed path/directive/URL tuple.

Remediation requires a separate reviewed formula change after the upstream
source has a real immutable tag:

1. confirm the canonical Forgejo homepage and SSH source URL;
2. record the real SemVer tag and its full resolved commit revision;
3. replace both local URLs;
4. remove the matching debt-manifest entry in the same change; and
5. pass the full audit, source-build, and formula-test release gate.

PR #10 changes the version but retains both local URLs, so it is not the
remediation for `HC-DEBT-001`.

**Remediated 2026-09-25 (RAV-1985, project P-RAV-112).** `Formula/hc.rb` `url` now
points at `ssh://git@hrafngud.ravenmask.net:2222/nate/heimdall-trigger.git` with the
same pin as before (`tag: v0.1.3`, `revision: c4844e5e…`); the forge resolves
`refs/tags/v0.1.3^{}` to that exact commit. The `homepage` was already the forge
URL. The debt-manifest entry is removed in the same change (`debts: []`). Step 5,
the release-host gate (`brew audit --strict nate/tools/hc`, source build, formula
test), runs after the tap updates on a trusted macOS host; `brew audit` refuses
file paths, so it cannot run against a PR worktree. Root cause class: a
persisted checkout path, see `custody refs`.
