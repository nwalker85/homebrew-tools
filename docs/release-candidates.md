# Release candidates and promoted formulae

The initial 2026-07-29 inventory contained no tags for `ioslogs`, `labmon`, or
`import-backup`, so the first candidate records were intentionally
non-installable. On 2026-07-30, live Forgejo verification found annotated
`v0.1.0` tags for all three tools, and each tag peeled to the exact revision
recorded in its candidate file.

Locked source installation and non-destructive version/help smoke checks then
succeeded from isolated copies of those tagged revisions. The matching formulae
are therefore promoted with `formula.installable: true`.

Candidate records remain the evidence handoff for both blocked and promoted
formulae. A formula file alone is not evidence that a release exists.

## Required promotion evidence

Each candidate stays `blocked-no-immutable-tag` with
`formula.installable: false` until all of the following are recorded. Once
complete, set `release.status: tagged-and-verified`, add the formula, and
promote `formula.installable` in the same reviewed change:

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

## `import-backup` operational boundary

The `import-backup` formula installs the Rust binary. Its version/help smoke
proves only that the pinned source built and the command starts.

A real import also needs an ioslogs loader checkout via `IOSLOGS_DIR` or
`--ioslogs`; that checkout must contain `tools/ingest/sources.json` and the
Python loaders. Operational runs should use the upstream `bin/import-backup`
bootstrap wrapper, or an equivalent injected environment providing the
ClickHouse credentials, dashboard regeneration token, and media virtual
environment. Homebrew smoke does not access a backup or claim an import works.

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
