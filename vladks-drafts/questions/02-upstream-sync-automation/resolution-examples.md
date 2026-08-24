# Conflict Resolution Examples

This document provides practical examples of how the upstream-sync agent resolves different types of conflicts.

---

## Example 1: CLAUDE.md Conflict

### Scenario
- **vladks**: Added fork information section (lines 3-34)
- **Upstream**: Updated SPARC commands section

### Conflict Preview
```diff
<<<<<<< HEAD (vladks)
## 🔱 FORK INFORMATION

**This is a FORK of claude-flow**:
- **Upstream**: [ruvnet/claude-flow](https://github.com/ruvnet/claude-flow)
- **Fork**: [vladimir-ks/claude-flow-vladks](https://github.com/vladimir-ks/claude-flow-vladks)
...
(vladks fork section)
...
=======
# Claude Code Configuration - SPARC Development Environment

## SPARC Commands

### Core Commands
- `npx claude-flow sparc modes` - List available modes
...
(upstream updates)
...
>>>>>>> upstream/main
```

### Resolution Strategy
**MANUAL_WITH_HINTS** (Intelligent Merge)

### Agent Actions
1. Extract vladks fork section (lines 3-34)
2. Accept upstream version as base
3. Re-inject vladks fork section at top
4. Remove any duplicate sections
5. Verify both sections don't contradict

### Result
```markdown
# Claude Code Configuration - SPARC Development Environment

## 🔱 FORK INFORMATION

**This is a FORK of claude-flow**:
- **Upstream**: [ruvnet/claude-flow](https://github.com/ruvnet/claude-flow)
- **Fork**: [vladimir-ks/claude-flow-vladks](https://github.com/vladimir-ks/claude-flow-vladks)
...
(vladks fork section preserved)
...

## SPARC Commands

### Core Commands
- `npx claude-flow sparc modes` - List available modes
...
(upstream updates included)
...
```

### vladks-enhancements.md Entry
```yaml
### CLAUDE.md
status: CUSTOMIZED
vladks_changes:
  - lines: 3-34
    description: Fork information and workflow
merge_strategy: MANUAL_WITH_HINTS
conflict_resolution: |
  1. Extract vladks fork section (lines 3-34)
  2. Accept upstream version
  3. Re-inject fork section at line 3
  4. Remove duplicates
  5. Verify no conflicts
test_after_merge: "Verify CLAUDE.md loads in Claude Code"
```

---

## Example 2: package.json Conflict

### Scenario
- **vladks**: Added `build:vladks` and `test:vladks` scripts
- **Upstream**: Added `build:wasm` and new dependency `@anthropic-ai/wasm`

### Conflict Preview
```diff
{
  "scripts": {
<<<<<<< HEAD (vladks)
    "build": "npm run build:ts",
    "build:vladks": "npm run build && node scripts/inject-vladks.js",
    "test:vladks": "jest vladks/",
=======
    "build": "npm run build:ts && npm run build:wasm",
    "build:wasm": "node scripts/compile-wasm.js",
>>>>>>> upstream/main
  },
  "dependencies": {
<<<<<<< HEAD (vladks)
    "chalk": "^4.1.2",
=======
    "chalk": "^4.1.2",
    "@anthropic-ai/wasm": "^1.0.0",
>>>>>>> upstream/main
  }
}
```

### Resolution Strategy
**AUTO_MERGE_BOTH** (Combine Non-Overlapping)

### Agent Actions
1. Parse JSON from both versions
2. Merge `scripts` object: Keep all scripts from both
3. Merge `dependencies` object: Combine all dependencies
4. Handle version conflicts: If same package different versions → Ask user
5. Regenerate package-lock.json

### Result
```json
{
  "scripts": {
    "build": "npm run build:ts && npm run build:wasm",
    "build:vladks": "npm run build && node scripts/inject-vladks.js",
    "build:wasm": "node scripts/compile-wasm.js",
    "test:vladks": "jest vladks/"
  },
  "dependencies": {
    "chalk": "^4.1.2",
    "@anthropic-ai/wasm": "^1.0.0"
  }
}
```

### Post-Resolution Actions
```bash
# Regenerate lock file
rm package-lock.json
npm install

# Verify build still works
npm run build
```

### vladks-enhancements.md Entry
```yaml
### package.json
status: EXTENDED
vladks_changes:
  - scripts.build:vladks
  - scripts.test:vladks
merge_strategy: AUTO_MERGE_BOTH
conflict_resolution: |
  Combine scripts and dependencies from both versions
  If same package has different versions, ask user
test_after_merge: "npm install && npm run build"
```

---

## Example 3: Source Code Conflict (Patch Style)

### Scenario
- **vladks**: Added `loadProfiles()` function in `src/core/config.ts`
- **Upstream**: Refactored config loading to use async/await

### Conflict Preview
```typescript
// src/core/config.ts

export class ConfigManager {
<<<<<<< HEAD (vladks)
  // vladks addition: Profile system
  loadProfiles(): ProfileConfig[] {
    const profilesDir = path.join(process.cwd(), 'vladks/profiles');
    if (!fs.existsSync(profilesDir)) {
      return [];
    }
    const files = fs.readdirSync(profilesDir);
    return files
      .filter(f => f.endsWith('.json'))
      .map(f => JSON.parse(fs.readFileSync(path.join(profilesDir, f), 'utf-8')));
  }

  loadConfig() {
    const config = this.loadDefaultConfig();
=======
  // Upstream refactor: Use async/await
  async loadConfig() {
    const config = await this.loadDefaultConfigAsync();
>>>>>>> upstream/main
    return config;
  }
}
```

### Resolution Strategy
**MANUAL_WITH_HINTS** (Port vladks Changes)

### Agent Actions
1. Detect that vladks added isolated function `loadProfiles()`
2. Detect that upstream refactored `loadConfig()` to async
3. Apply intelligent merge:
   - Keep vladks `loadProfiles()` function (isolated addition)
   - Accept upstream `loadConfig()` refactor (architectural change)
   - Make `loadProfiles()` async if needed
4. Test compilation

### Result
```typescript
// src/core/config.ts

export class ConfigManager {
  // vladks addition: Profile system (ported to async)
  async loadProfiles(): Promise<ProfileConfig[]> {
    const profilesDir = path.join(process.cwd(), 'vladks/profiles');
    if (!fs.existsSync(profilesDir)) {
      return [];
    }
    const files = await fs.promises.readdir(profilesDir);
    return Promise.all(
      files
        .filter(f => f.endsWith('.json'))
        .map(async f => JSON.parse(
          await fs.promises.readFile(path.join(profilesDir, f), 'utf-8')
        ))
    );
  }

  // Upstream refactor: Use async/await
  async loadConfig() {
    const config = await this.loadDefaultConfigAsync();
    return config;
  }
}
```

### Post-Resolution Actions
```bash
# Verify TypeScript compilation
npm run typecheck

# Run tests
npm test
```

### vladks-enhancements.md Entry
```yaml
### src/core/config.ts
status: PATCHED
vladks_changes:
  - function: loadProfiles()
    lines: 45-60
    description: Profile system integration
merge_strategy: MANUAL_WITH_HINTS
conflict_resolution: |
  1. Check if upstream refactored config loading
  2. Keep loadProfiles() function (isolated addition)
  3. Port to new architecture (e.g., async/await)
  4. Test compilation and profile system
dependencies:
  - vladks/features/profile-system/
test_after_merge: "npm run typecheck && npm run test:profiles"
```

---

## Example 4: .gitignore Conflict

### Scenario
- **vladks**: Added `vladks-drafts/` and `workspace/`
- **Upstream**: Added `.claude-flow-cache/` and `*.log`

### Conflict Preview
```diff
node_modules/
dist/
<<<<<<< HEAD (vladks)
vladks-drafts/
workspace/
=======
.claude-flow-cache/
*.log
>>>>>>> upstream/main
```

### Resolution Strategy
**AUTO_MERGE_BOTH** (Combine Both)

### Agent Actions
1. Detect both versions added new entries
2. Combine all entries
3. Remove duplicates
4. Sort for readability

### Result
```
node_modules/
dist/
.claude-flow-cache/
*.log
vladks-drafts/
workspace/
```

### vladks-enhancements.md Entry
```yaml
### .gitignore
status: EXTENDED
vladks_changes:
  - vladks-drafts/
  - workspace/
merge_strategy: AUTO_MERGE_BOTH
conflict_resolution: "Combine all exclusion patterns"
```

---

## Example 5: New Upstream File (No Conflict)

### Scenario
- **Upstream**: Added new file `src/features/neural-network.ts`
- **vladks**: Never touched this file

### Resolution Strategy
**AUTO_UPSTREAM** (Accept Upstream)

### Agent Actions
1. Detect file exists only in upstream
2. Accept upstream version automatically
3. No manual intervention needed

### Result
```bash
# File accepted from upstream
src/features/neural-network.ts
```

### Agent Output
```
✅ src/features/neural-network.ts
   Strategy: AUTO_UPSTREAM (new upstream file)
   Action: Accepted
```

---

## Example 6: package-lock.json Conflict

### Scenario
- **vladks**: Installed different package versions locally
- **Upstream**: Updated dependencies

### Resolution Strategy
**REGENERATE** (Delete and Regenerate)

### Agent Actions
1. Detect lock file conflict
2. Delete lock file
3. Run `npm install` to regenerate
4. Use package.json (already merged) as source of truth

### Result
```bash
# Lock file regenerated
package-lock.json (new version)
```

### Agent Output
```
✅ package-lock.json
   Strategy: REGENERATE
   Action: Deleted, running npm install...
   Result: Regenerated successfully
```

---

## Example 7: Fork-Only Directory (No Conflict)

### Scenario
- **vladks**: Has `vladks/` and `vladks-drafts/` directories
- **Upstream**: Doesn't have these directories

### Resolution Strategy
**AUTO_OURS** (Keep Fork Version)

### Agent Actions
1. Detect directories are fork-specific
2. Keep as-is (upstream will never touch them)
3. No conflict possible

### Result
```bash
# Directories remain unchanged
vladks/
vladks-drafts/
```

### Agent Output
```
✅ vladks/
   Strategy: AUTO_OURS (fork-only directory)
   Action: Kept (no conflict possible)

✅ vladks-drafts/
   Strategy: AUTO_OURS (fork-only directory)
   Action: Kept (no conflict possible)
```

---

## Example 8: Build Failure Rollback

### Scenario
- Merge completed successfully
- Conflicts resolved automatically
- **Build fails** after merge

### Agent Actions
1. Detect build failure: `npm run build` exits with error
2. Trigger automatic rollback
3. Restore to pre-sync backup tag
4. Report failure details

### Output
```bash
🔨 Building project...
❌ Build failed!

Error:
  TypeError: Cannot read property 'config' of undefined
  at src/core/config.ts:45

Rolling back merge...
✅ Rolled back to pre-merge state (tag: pre-sync-20251008-143022)

The upstream changes broke the build.
Review the merge carefully before attempting sync again.

Possible causes:
1. Upstream introduced breaking changes
2. Conflict resolution was incorrect
3. vladks patches incompatible with upstream changes

Next steps:
1. Review upstream changes: git log HEAD..upstream/main
2. Check vladks modifications: review vladks-enhancements.md
3. Test merge in separate branch: git checkout -b test-merge
```

---

## Example 9: Test Failure (User Choice)

### Scenario
- Merge completed successfully
- Build passed
- **Some tests fail** after merge

### Agent Actions
1. Detect test failure: `npm test` exits with error
2. Analyze failure (upstream vs fork)
3. Offer user choice: rollback or keep

### Output
```bash
🧪 Running tests...
⚠️  Tests failed!

Failed tests:
  - src/core/config.test.ts: ConfigManager.loadProfiles
  - src/features/profile-system.test.ts: Profile switching

This could be due to:
  1. Upstream test failures (not related to fork)
  2. Fork modifications broke tests
  3. Merge conflicts in test files

Options:
  1. Rollback merge (git reset --hard pre-sync-TAG)
  2. Keep merge and fix tests
  3. Review specific test failures

Rollback merge? (y/n): n

⚠️  Keeping merge with test failures
Please review and fix tests before pushing

Debugging commands:
  - npm test -- src/core/config.test.ts (run specific test)
  - git diff HEAD~1 (review merge changes)
  - git show HEAD~1:src/core/config.ts (see pre-merge version)
```

---

## Example 10: Complete Success Scenario

### Scenario
- Merge has conflicts
- Conflicts resolved intelligently (70% auto, 30% with hints)
- Build passes
- Tests pass
- Fork features validated

### Output
```bash
══════════════════════════════════════════════════════════
🔀 UPSTREAM SYNC STARTED
══════════════════════════════════════════════════════════

✅ Working tree is clean
✅ Backup tag created: pre-sync-20251008-143022
✅ Upstream fetched successfully

📊 Upstream Changes Preview:
─────────────────────────────
New Commits:
  591e8d6 Update README.md
  8e57344 Merge pull request #783
  4110c29 feat: Add agentic-payments MCP
  ...

Files Changed:
  CLAUDE.md           | 25 ++++++++++++++---
  package.json        |  3 +++
  src/core/config.ts  | 45 +++++++++++++++++-------------
  ...

Continue with merge? (y/n): y

🔀 Merging upstream/main...
⚠️  Conflicts detected. Starting intelligent resolution...

📝 Conflicted Files:
  CLAUDE.md
  package.json
  src/core/config.ts

──────────────────────────────
Resolving: CLAUDE.md
  Strategy: Intelligent merge with hints
  Hints: Preserve fork section, merge upstream updates
  ✅ Resolved (intelligent)

Resolving: package.json
  Strategy: Merge both versions
  ✅ Resolved (merged)

Resolving: src/core/config.ts
  Strategy: Intelligent merge with hints
  Hints: Port loadProfiles() to new structure
  ✅ Resolved (intelligent)

✅ All conflicts resolved and committed

📦 Checking for dependency changes...
  package.json changed, running npm install...
  ✅ Dependencies installed

🔨 Building project...
  ✅ Build successful

🔍 Type checking...
  ✅ Type checking passed

🧪 Running tests...
  ✅ Tests passed

✨ Validating fork-specific features...
  ✅ vladks/ directory intact
  ✅ vladks-drafts/ directory intact
  ✅ Manifest file intact

══════════════════════════════════════════════════════════
✅ UPSTREAM SYNC SUCCESSFUL!
══════════════════════════════════════════════════════════

Summary:
  - Merged upstream/main
  - Resolved 3 conflicts intelligently
  - Build: ✅ Passed
  - Tests: ✅ Passed
  - Fork features: ✅ Validated

Backup tag (can be deleted): pre-sync-20251008-143022
  To remove: git tag -d pre-sync-20251008-143022

Next steps:
  1. Review the merge commit: git show HEAD
  2. Test your fork-specific features manually
  3. Push to origin: git push origin main

Remove backup tag? (y/n): y
✅ Backup tag removed

Sync complete! 🎉
```

---

## Summary of Resolution Strategies

| Strategy | File Types | Auto | Description |
|----------|------------|------|-------------|
| **AUTO_UPSTREAM** | Unmodified files, new upstream files | ✅ | Accept upstream version |
| **AUTO_OURS** | Fork-only directories (vladks/, workspace/) | ✅ | Keep fork version |
| **AUTO_MERGE_BOTH** | package.json, .gitignore, non-overlapping changes | ✅ | Combine both versions |
| **MANUAL_WITH_HINTS** | CLAUDE.md, patched source files | ✅ | Intelligent merge using hints |
| **MANUAL_REQUIRED** | Complex conflicts, overlapping logic | ❌ | User must resolve |
| **REGENERATE** | package-lock.json, lock files | ✅ | Delete and regenerate |

**Auto-Resolution Rate**: ~70% of conflicts resolved automatically

---

**Created**: 2025-10-08
**Last Updated**: 2025-10-08
