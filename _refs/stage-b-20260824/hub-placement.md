# Historical Stage B hub placement receipt

Status: `VOID AS CURRENT / SUPERSEDED BY repo-finish-terminal.md`.

This file records the accepted Stage B product frontier at `e353165`. The standalone checkout was
subsequently retired after encrypted external recovery, and the hub gitlink was advanced by the Repo
Finish goal. Use `repo-finish-terminal.md` plus the live hub gitlink for current placement evidence.

Canonical checkout:
`/Users/vmks/_IT_Projects/_dev_tools/vladks-brand-developments/claude-flow`

Historical placement disposition: `PLACED / HUB-REGISTERED / CLEAN / REMOTE-REACHABLE`.

## Registration and reachability

- Hub `.gitmodules` declares path `claude-flow` and URL
  `git@github.com:vladimir-ks/claude-flow-vladks.git`.
- Hub `CLAUDE.md` identifies `claude-flow/` as the `vladimir-ks/claude-flow-vladks` orchestration fork.
- Canonical checkout origin is the same SSH GitHub repository.
- Canonical `main` is remotely reachable at `e353165203931863d46d470eb93d9435f06c3080`.
- Pushed preservation refs are remotely reachable at `d7d2f0d1`, `ac793c12`, `2b8e0f01`, and
  `befec60b`; all pushes were non-force new-ref or fast-forward operations.
- Hub commit `e88f90d` advances only the `claude-flow` gitlink from `591e8d64` to `e3531652` and was
  pushed to GitHub `main`.
- Concurrent hub commits were not rewritten. Live hub commit `4dcc94c` includes `e88f90d` as an
  ancestor and preserves the gitlink at `e3531652`; a later local concurrent commit may remain ahead
  of GitHub without changing that gitlink.
- The hub's secondary Gitea `main` was observed behind at `8923c88`; Stage B did not push or reconcile
  unrelated concurrent hub history to that remote.

## Consumer proof

A bounded exact-string scan covered `_claude-configs/{bin,scripts,shell-config,config}` for both the
standalone and canonical absolute paths and returned zero matches. Within the repository family, the
only authoritative consumer/registration is the hub gitlink plus `.gitmodules` and hub documentation.
No compatibility alias is required because no physical move occurred and the canonical registered
path stayed stable.

## Cleanliness and worktrees

- Canonical checkout: clean `main`, zero stashes, one registered checkout.
- Standalone recovery checkout: clean local preservation branch, zero stashes, one registered checkout.
- Hub gitlink: exact `e3531652`; unrelated concurrent hub dirt is preserved and is not attributed to
  this repository family.
- No extra worktree was created, moved, or removed.

Physical relocation is `VOID`, not incomplete: the handoff required reuse of the exact existing
checkout and prohibited moving or deleting either checkout. Final placement is therefore the stable,
registered hub path above. Standalone retirement is governed by `standalone-retention.md`.
