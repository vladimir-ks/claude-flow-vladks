# Repo Finish disk-floor HOLD receipt

Stamp: 2026-08-24. Scope: `vladimir-ks/claude-flow-vladks` repository family only.

Historical disposition: `VOID / SUPERSEDED BY repo-finish-terminal.md`.

The advisory disk-floor HOLD was cleared when an existing encrypted external recovery surface was
discovered and proven. This file remains as the exact pre-retirement snapshot; it is not current state.

## Exact current state

- Canonical checkout: `/Users/vmks/_IT_Projects/_dev_tools/vladks-brand-developments/claude-flow`
- Canonical branch/HEAD: `main` at `73f259b9f12c5d3a43d92288bece42faba92ed8a`
- Canonical status: clean and equal to private `origin/main`
- Canonical worktrees/stashes: 1 / 0
- Standalone checkout: `/Users/vmks/_IT_Projects/_dev_tools/claude-flow-vladks/claude-flow`
- Standalone branch/HEAD: `preserved/20260824-stage-b/complete-local` at
  `b0dfde78a4866db6f5eab0680fc508c99fe7265e`
- Standalone status: clean
- Standalone worktrees/stashes: 1 / 0
- Standalone allocated size: 770,320 KiB = 788,807,680 bytes
- Standalone `.git` allocated size: 659,208 KiB = 674,004,992 bytes
- Verified preservation bundle size: 329,199,763 bytes
- Bundle SHA-256: `160921c081d4bb3fe41203cd30e6cd441aa1bcd2f22986f6ec42b1f5cab94533`
- Live processes referencing the standalone absolute path: zero in the bounded process scan
- Exact-path consumers in `_claude-configs/{bin,scripts,shell-config,config}`: zero

The canonical and standalone paths have different Git common directories. Each is the sole checkout
of an independent repository. The standalone is therefore not a secondary worktree eligible for
`git worktree remove`; pretending otherwise would violate the native non-force retirement rule.

## Disk cleanup receipt

- Filesystem available at the final pre-receipt sample: 33,513,324 KiB = 34,317,643,776 bytes.
- Required 40 GiB floor: 42,949,672,960 bytes.
- Shortfall: 8,632,029,184 bytes.
- Task-owned dependency tree previously moved to
  `/Users/vmks/.Trash/claude-flow-node_modules-stage-b-20260824-1348`: already absent at resume.
- Canonical `node_modules`: absent.
- Standalone `node_modules`: absent.
- Task-owned `/tmp/claude-flow-profile-test.*`, profile output, and Stage B temporary-index paths:
  absent at resume.
- Bytes reclaimed by this resumed cleanup turn: **0**. No unrelated filesystem change is attributed
  to this task.

No dependency, build, cache, unknown, secret, runtime, marker, or recovery data was deleted. The
standalone's entire allocated size is less than 10% of the current disk-floor shortfall, so even an
unauthorized full deletion could not restore the 40 GiB floor.

## Remote recovery

Private GitHub refs verified live:

- `main` -> `73f259b9f12c5d3a43d92288bece42faba92ed8a`
- `preservation/20260824-stage-b/hub-tip` -> `d7d2f0d16b171aa0d5a2eb57af8e8ddf80348f3f`
- `preservation/20260824-stage-b/standalone-tip` -> `ac793c12985c4bb6804c0586c92b11332bae75b0`
- `preservation/20260824-stage-b/standalone-index` -> `2b8e0f01e5b8dd473c3343181bfb06832997d87b`
- `preservation/20260824-stage-b/standalone-shareable` -> `befec60bb61d61c9dc88ad20f2021fbdffbb454d`

The local-only complete commit/bundle is intentionally not pushed because it contains ignored
settings/runtime bytes governed by secret policy.

## Remaining clearing condition

`HOLD` clears only when an approved local/encrypted recovery destination exists outside the
standalone checkout, the existing bundle is copied there and re-verifies byte-for-byte, all four
bundle refs including local-only `b0dfde78` verify, explicit authority is granted to retire this
independent checkout, and the liveness/consumer/marker/settings gates are re-run green. Retirement
must then use the owning repository/runtime procedure or a recoverable move; `git worktree remove`
is inapplicable because this is not a linked secondary worktree.

The global 40 GiB disk floor requires at least 8,632,029,184 bytes of cleanup outside this repository
family at the recorded sample. That broader cleanup is not authorized by this task.
