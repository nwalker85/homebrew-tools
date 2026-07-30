# Untagged release candidates

The authenticated read-only Forgejo inventory supplied for 2026-07-29 contained
no tags for:

- `nate/ioslogs`
- `nate/labmon`
- `nate/import-backup`

Accordingly, this repository contains no `ioslogs`, `labmon`, or
`import-backup` formula. The files in `release-candidates/` are non-installable
preparation records, not Homebrew formulae and not evidence that a release
exists.

## Required promotion evidence

Each candidate stays `blocked-no-immutable-tag` with
`formula.installable: false` until all of the following are recorded:

1. The upstream implementation PR is merged.
2. A real SemVer tag exists on the merged source.
3. The canonical Forgejo source URL is confirmed from the upstream repository.
4. The tag is resolved to a full lowercase 40-character commit revision.
5. The resolved revision is shown to be the intended merged source.
6. The exact locked source build command succeeds from a clean checkout of that
   revision.
7. The installed artifact and destination are known.
8. A non-destructive smoke command produces a literal expected result.
9. If an archive URL is chosen, the exact downloaded bytes have a recorded
   lowercase 64-character SHA-256.
10. The new formula passes syntax, policy, strict Homebrew audit, source build,
    and `brew test`.

A reviewer should reject promotion if a field was copied from an unmerged
branch, inferred from a local checkout, or populated with a placeholder.

## Candidate fields

| Field | Required value before formula creation |
| --- | --- |
| `release.tag` | Real SemVer tag from the merged upstream source |
| `release.revision` | Full commit peeled from that exact tag |
| `release.source_url` | Confirmed immutable formula source URL |
| `release.archive_sha256` | Exact archive digest, or null only for pinned git sources |
| `build.command` | Exact locked source-build command proven at the tag |
| `smoke.command` | Non-destructive installed-CLI command |
| `smoke.expected` | Literal output or state proving the smoke command worked |
| `formula.path` | `Formula/<tool>.rb` only when the formula is added |
| `formula.installable` | `true` only when all gates above are complete |

The detailed release and rollback flow is in
[`formula-release-governance.md`](formula-release-governance.md).
