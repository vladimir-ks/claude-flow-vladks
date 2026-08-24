# Repo Finish terminal retirement receipt

Stamp: 2026-08-24. Scope: `vladimir-ks/claude-flow-vladks` repository family only.

Disposition: `PROVEN / STANDALONE-RETIRED / ENCRYPTED-EXTERNAL-RECOVERY`.

## Recovery proof

- Primary recovery surface: `vladks-crypt:`, an existing encrypted private remote backed by the
  operator-owned Google OAuth client.
- Primary remote object:
  `vladks-crypt:repo-recovery/claude-flow-vladks/20260824/standalone-complete.bundle`
- Redundant legacy remote object:
  `r2-crypt:repo-recovery/claude-flow-vladks/20260824/standalone-complete.bundle`
- Legacy remote object ID: `1O1GtISswYwq0oqBCPHRULZs6RkNhZ1Hd`.
- Source and remote plaintext size: 329,199,763 bytes.
- Source SHA-256: `160921c081d4bb3fe41203cd30e6cd441aa1bcd2f22986f6ec42b1f5cab94533`.
- Complete independent downloads through both crypt layers matched the same size and SHA-256.
- `git bundle verify` on each downloaded object passed and recorded complete history.
- Downloaded refs:
  - `2b8e0f01e5b8dd473c3343181bfb06832997d87b` — standalone index.
  - `befec60bb61d61c9dc88ad20f2021fbdffbb454d` — shareable state.
  - `b0dfde78a4866db6f5eab0680fc508c99fe7265e` — complete local-only state.
  - `ac793c12985c4bb6804c0586c92b11332bae75b0` — original standalone main.
- The verification download was task-owned and removed after verification.

No new storage service, bucket, subscription, infrastructure or credential was created. Both copies
use existing encrypted remotes with more than 1 TB free. The primary copy removes reliance on rclone's
shared Google OAuth client, which the provider reports will stop working during 2026. Local-only
settings/runtime bytes were never pushed to GitHub or emitted in evidence.

## Pre-retirement gates

- Standalone status: clean at `b0dfde78`, tree `b0926d5f0f8c056a8250622fa5760c6c5e4e64a3`.
- Standalone worktrees/stashes: 1 / 0; it was an independent repository, not a linked worktree.
- Live processes referencing the exact source: zero.
- Open files below the exact source: zero.
- Exact-path runtime/config consumers: zero.
- Exact-path symlinks and command resolution: zero.
- The only text matches were the two historical repository-owned receipts updated by this commit.
- Canonical main and four GitHub preservation refs were remotely reachable before retirement.

## Reversible retirement

1. Moved the clean independent checkout byte-for-byte from
   `/Users/vmks/_IT_Projects/_dev_tools/claude-flow-vladks/claude-flow` to the exact recoverable path
   `/Users/vmks/.Trash/claude-flow-vladks-standalone-retired-20260824-1543`.
2. Re-verified HEAD `b0dfde78`, clean status and identical 770,320 KiB allocation after the move.
3. Re-verified the encrypted external object immediately before deletion.
4. Removed only that exact quarantined checkout; then removed its empty parent directory.
5. Source-hidden proof: `/Users/vmks/_IT_Projects/_dev_tools/claude-flow-vladks` is absent.

Allocated repository data removed: 770,320 KiB = 788,807,680 bytes. Filesystem available-space delta
during the exact deletion: +784,004 KiB = +802,820,096 bytes; the difference is reported rather than
misattributed because filesystem accounting and concurrent host activity differ from directory blocks.

## Restoration

Restore without history rewriting:

1. Copy the encrypted object through `vladks-crypt:` to a new approved local path. Use `r2-crypt:`
   only as the redundant legacy source while its shared OAuth client remains available.
2. Verify size, SHA-256 and `git bundle verify` against this receipt.
3. Clone or fetch the required bundle ref; select `b0dfde78` for the byte-complete local state or
   `befec60b` for the shareable state.
4. Restore the recorded GitHub origin and verify canonical/preservation refs before activation.

The canonical hub submodule is the sole active placement. Historical native-check accepted baselines
remain documented in `native-checks.md`; no dependency install or broad matrix was rerun during this
retirement-only pass.
