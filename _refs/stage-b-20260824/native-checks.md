# Native checks and accepted-baseline exceptions

Stamp: 2026-08-24. Host: macOS, Node `v26.5.0`, npm `12.0.1`, pnpm `11.22.0`.

## Passing Stage B checks

| Check | Population | Result |
|---|---:|---|
| `bash -n ./claude-flow` | fork wrapper | PASS, exit 0 |
| `bash -n vladks/features/02-mcp-profile-system/bin/switch-profile.sh` | profile executable | PASS, exit 0 |
| `jq -e '.name and (.enabledMcpjsonServers | type == "array")'` | 5 profile JSON files | PASS, 5/5 |
| profile switcher `list` and `current` | canonical checkout | PASS, exit 0 |
| isolated profile switcher `core` application | copied settings plus all 5 profiles | PASS; selected `claude-flow` and created exactly one backup |
| `git diff --check` | promoted Stage B changes | PASS |
| Gitleaks | two curated commits, approximately 231 KB | PASS; no leaks |
| `git fsck --connectivity-only --no-dangling` | both original checkouts | PASS |
| `git bundle verify` | complete standalone bundle, 4 refs | PASS; complete history |

The isolated profile test used a temporary `/tmp/claude-flow-profile-test.*` hierarchy and did not
write canonical settings. The dependency tree used for native probes was removed from the checkout
afterward and moved recoverably to the operator Trash; no dependency or build output remains in the
canonical checkout.

## Accepted baseline: `CF-BL-LOCK-001`

Disposition: `ACCEPTED_BASELINE / UPSTREAM-OWNED / NOT INTRODUCED BY STAGE B`.

- `npm ci --ignore-scripts --no-audit --no-fund` fails dependency resolution because
  `typescript@5.9.x` conflicts with `typescript-eslint@8.38.0`'s `<5.9.0` peer range.
- npm legacy-peer mode then reports `package.json` and `package-lock.json` are not synchronized
  (`worker_threads` missing from the lock).
- `pnpm install --frozen-lockfile --ignore-scripts` reports its lock is stale: seven added
  dependencies, one removed dependency, and mismatched Express and TypeScript specifiers.
- A bounded `pnpm --no-frozen-lockfile --lockfile=false --ignore-scripts` probe supplied dependencies
  without modifying either lockfile.
- Exact proof of non-introduction: the Stage B range
  `d7d2f0d16b171aa0d5a2eb57af8e8ddf80348f3f..e353165203931863d46d470eb93d9435f06c3080`
  changes zero paths under `src`, `package.json`, both lockfiles, `tsconfig.json`, ESLint config, or
  Jest config.

Clearing condition: an upstream-authorized dependency/lock reconciliation commit followed by a
frozen install. Stage B may not repair this baseline because repository instructions make upstream
source and package configuration read-only for fork-enhancement work.

## Accepted baseline: `CF-BL-TYPECHECK-001`

Disposition: `ACCEPTED_BASELINE / UPSTREAM-OWNED / NOT INTRODUCED BY STAGE B`.

- Without dependencies, `tsc --noEmit` correctly reports missing Jest and Node type definitions.
- With the bounded dependency probe, `pnpm typecheck` invokes TypeScript `5.9.3` and exits 1 with an
  internal compiler `Debug Failure: No error for 3 or fewer overload signatures`.
- A separate TypeScript `5.8.3` invocation reproduces the same compiler failure and exit 1.
- The protected TypeScript source/configuration population is unchanged across the Stage B range.

Clearing condition: the upstream dependency baseline is made reproducible and the upstream source
or compiler combination is repaired until `tsc --noEmit` exits 0.

## Accepted baseline: `CF-BL-LINT-001`

Disposition: `ACCEPTED_BASELINE / UPSTREAM-OWNED / NOT INTRODUCED BY STAGE B`.

`pnpm lint` completed its scan and exited 1 with 7,950 existing findings: 1,159 errors and 6,791
warnings. Findings are in protected upstream `src/**`; representative classes are TSConfig exclusion
errors, unused variables, `no-case-declarations`, and pre-existing warning-policy violations. Stage B
changed zero protected lint population/configuration paths.

Clearing condition: an upstream-owned lint-baseline campaign reduces the native command to exit 0.

## Accepted baseline: `CF-BL-TEST-001`

Disposition: `ACCEPTED_BASELINE / REPLACED_BY_BOUNDED_BEHAVIORAL_GATE FOR THIS CHANGE`.

The promoted production delta contains documentation, JSON profiles, one Bash profile switcher, and
the existing Bash wrapper; it changes no Jest source, Jest configuration, TypeScript source, or
package manifest. There is no native Jest test targeting `vladks/**`, and the repository-wide suite
cannot be dependency-admitted reproducibly while `CF-BL-LOCK-001` remains open. The focused shell,
JSON, read-only command, and isolated apply/backup checks above are therefore the accepted Stage B
behavioral gate.

Clearing condition: add upstream-authorized native tests for `vladks/**` after the dependency locks
are reproducible. This exception does not waive future regressions in the passing focused checks.
