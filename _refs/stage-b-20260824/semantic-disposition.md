# Semantic disposition: preserved standalone state to canonical lineage

Source comparison: `ac793c12985c4bb6804c0586c92b11332bae75b0..befec60bb61d61c9dc88ad20f2021fbdffbb454d`.
Canonical product target: `e353165203931863d46d470eb93d9435f06c3080`.

`git diff --name-status` contains 1,237 paths: 184 additions, 1,044 deletions, and 9 modifications.
The rules below are mutually exclusive and account for all 1,237 paths with zero unknowns.

| Priority | Exact path rule | Paths | Disposition | Canonical treatment |
|---:|---|---:|---|---|
| 1 | `vladks/README.md`; `vladks/features/02-mcp-profile-system/bin/switch-profile.sh` | 2 | `INTEGRATED_REPAIRED` | Promoted, then repaired for accurate inventory, repository-root resolution, and jq variable handling |
| 2 | `CLAUDE.md`; `claude-flow`; `vladks-enhancements.md`; remaining `vladks/**` | 24 | `INTEGRATED_EXACT` | Blob-equivalent promotion into the canonical lineage |
| 3 | `vladks-drafts/**` | 159 | `PRESERVE_DRAFT` | Retained in pushed preservation ref and complete local bundle; omitted from curated product main |
| 4 | `.claude-flow/metrics/**`; `memory/**` | 6 | `PRESERVE_RUNTIME` | Retained in preservation; mutable runtime evidence omitted from product main |
| 5 | `.claude/settings.json` | 1 | `PRESERVE_LOCAL_SETTINGS` | Retained in preservation; machine/user settings omitted from product main |
| 6 | `.metadata_never_index` | 1 | `PRESERVE_MARKER` | Marker bytes retained; physical marker remains present and locally ignored in canonical checkout |
| 7 | `dist-cjs/**` | 1,044 | `REJECT_GENERATED` | Standalone deletions not promoted; canonical tracked generated baseline remains intact |

Verification:

- `CLAUDE.md`, `claude-flow`, and `vladks-enhancements.md` are identical between `befec60b` and
  curated commit `e353165`.
- `git diff befec60b..e353165 -- vladks` reports only the two deliberately repaired paths.
- The exact index snapshot remains `2b8e0f01e5b8dd473c3343181bfb06832997d87b`, tree
  `eedb697f65634d9505534f2be989851e04f856c1`.
- The shareable snapshot remains `befec60bb61d61c9dc88ad20f2021fbdffbb454d`, tree
  `6e5f70cfd8138922d216f32aa69d4cd889ced19f`.
- The complete ignored-state snapshot remains local-only at `b0dfde78`, tree `b0926d5f`, and in the
  verified bundle indexed by this evidence package.

Rollback is object-exact: restore the relevant preservation ref or fetch the verified bundle. No
semantic class depends on a deleted object, stash, force push, or moving worktree.
