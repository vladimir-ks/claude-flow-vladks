# Test Scenarios for Upstream Sync Agent

Comprehensive testing plan to validate the upstream-sync agent handles all scenarios correctly.

---

## Test Environment Setup

### Prerequisites
```bash
# Clone test fork
git clone git@github.com:vladimir-ks/claude-flow-vladks.git test-sync
cd test-sync

# Verify remotes
git remote -v
# Should show:
# origin    git@github.com:vladimir-ks/claude-flow-vladks.git
# upstream  git@github.com:ruvnet/claude-flow.git

# Create test branch
git checkout -b test-upstream-sync
```

---

## Scenario 1: Clean Merge (No Conflicts)

### Setup
```bash
# Ensure fork is behind upstream but no file conflicts
git reset --hard origin/main~5
```

### Expected Behavior
1. ✅ Fetch upstream successfully
2. ✅ Merge completes without conflicts
3. ✅ Build passes
4. ✅ Tests pass
5. ✅ No rollback needed

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output:
# - "Merge completed cleanly (no conflicts)"
# - Build successful
# - Tests passed
# - Sync complete
```

### Validation
```bash
# Check merge commit exists
git log -1 --pretty=format:"%s"
# Should show: "Merge upstream/main YYYY-MM-DD"

# Verify files updated
git diff origin/main~5 HEAD --name-only

# Verify build works
npm run build
```

---

## Scenario 2: CLAUDE.md Conflict

### Setup
```bash
# Modify CLAUDE.md to create conflict
cat >> CLAUDE.md <<'EOF'

## Test Modification
This will conflict with upstream changes.
EOF

git add CLAUDE.md
git commit -m "test: modify CLAUDE.md"

# Now try to sync (upstream likely also modified CLAUDE.md)
```

### Expected Behavior
1. ✅ Detect CLAUDE.md conflict
2. ✅ Apply MANUAL_WITH_HINTS strategy
3. ✅ Preserve vladks fork section
4. ✅ Merge upstream updates
5. ✅ Remove duplicates
6. ✅ Commit resolved version

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output:
# - "Resolving: CLAUDE.md"
# - "Strategy: Intelligent merge with hints"
# - "✅ Resolved (intelligent)"
```

### Validation
```bash
# Check CLAUDE.md has both sections
grep "🔱 FORK INFORMATION" CLAUDE.md
grep "SPARC Commands" CLAUDE.md

# Verify no conflict markers
! grep "<<<<<<< HEAD" CLAUDE.md
! grep "=======" CLAUDE.md
! grep ">>>>>>>" CLAUDE.md
```

---

## Scenario 3: package.json Conflict

### Setup
```bash
# Add custom scripts to package.json
jq '.scripts["test:vladks"] = "jest vladks/"' package.json > tmp.json
mv tmp.json package.json

git add package.json
git commit -m "test: add custom scripts"

# Sync (upstream likely added different scripts)
```

### Expected Behavior
1. ✅ Detect package.json conflict
2. ✅ Apply AUTO_MERGE_BOTH strategy
3. ✅ Merge all scripts from both versions
4. ✅ Merge all dependencies
5. ✅ Regenerate package-lock.json
6. ✅ Run npm install

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output:
# - "Resolving: package.json"
# - "Strategy: Merge both versions"
# - "✅ Resolved (merged)"
# - "package.json changed, running npm install..."
```

### Validation
```bash
# Check vladks script exists
jq '.scripts["test:vladks"]' package.json

# Check upstream additions exist
jq '.scripts' package.json

# Verify package-lock.json regenerated
git diff HEAD~1 package-lock.json
```

---

## Scenario 4: Source Code Conflict

### Setup
```bash
# Add custom function to src/core/config.ts
cat >> src/core/config.ts <<'EOF'

  // vladks: Profile loading
  loadProfiles(): ProfileConfig[] {
    return [];
  }
EOF

git add src/core/config.ts
git commit -m "test: add loadProfiles function"

# Sync (upstream may have modified config.ts)
```

### Expected Behavior
1. ✅ Detect src/core/config.ts conflict
2. ✅ Apply MANUAL_WITH_HINTS strategy (if hints exist) or MANUAL_REQUIRED
3. ✅ Attempt to port vladks function to new structure
4. ✅ OR report to user if too complex

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output (if hints exist):
# - "Resolving: src/core/config.ts"
# - "Strategy: Intelligent merge with hints"
# - "✅ Resolved (intelligent)"

# OR (if no hints):
# - "Strategy: Manual resolution required"
# - "⚠️ This file requires your manual review"
```

### Validation
```bash
# Check function still exists
grep "loadProfiles" src/core/config.ts

# Verify TypeScript compiles
npm run typecheck
```

---

## Scenario 5: Build Failure After Merge

### Setup
```bash
# Modify file in a way that breaks build
echo "invalid typescript syntax" >> src/core/config.ts

git add src/core/config.ts
git commit -m "test: break build"

# Try to sync
```

### Expected Behavior
1. ✅ Merge completes
2. ✅ Conflicts resolved (if any)
3. ❌ Build fails
4. ✅ **Automatic rollback triggered**
5. ✅ Restore to pre-sync state
6. ✅ Clear error message

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output:
# - "🔨 Building project..."
# - "❌ Build failed!"
# - "Rolling back merge..."
# - "✅ Rolled back to pre-merge state"
```

### Validation
```bash
# Verify rollback worked
git log -1 --pretty=format:"%s"
# Should NOT show merge commit

# Verify backup tag was removed
! git tag | grep "pre-sync-"

# Verify original broken commit still there
git show HEAD:src/core/config.ts | grep "invalid typescript"
```

---

## Scenario 6: Test Failure After Merge

### Setup
```bash
# Modify test to fail
cat > src/core/__tests__/config.test.ts <<'EOF'
import { ConfigManager } from '../config';

describe('ConfigManager', () => {
  it('should fail', () => {
    expect(true).toBe(false); // Intentional failure
  });
});
EOF

git add src/core/__tests__/config.test.ts
git commit -m "test: add failing test"

# Try to sync
```

### Expected Behavior
1. ✅ Merge completes
2. ✅ Build passes
3. ❌ Tests fail
4. ❓ **Offer user choice: rollback or keep**
5. ✅ If user chooses rollback → Restore state
6. ✅ If user keeps → Warn to fix tests

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output:
# - "🧪 Running tests..."
# - "⚠️ Tests failed!"
# - "Options:"
# - "Rollback merge? (y/n):"

# Test both choices:

# Choice 1: Rollback
Input: y
# - "✅ Rolled back to pre-merge state"

# Choice 2: Keep
Input: n
# - "⚠️ Keeping merge with test failures"
# - "Please review and fix tests before pushing"
```

### Validation (if kept merge)
```bash
# Verify merge commit exists
git log -1 --grep "Merge upstream"

# Verify tests actually fail
npm test
# Should exit with error
```

---

## Scenario 7: Multiple Conflicts

### Setup
```bash
# Modify multiple files to create conflicts
echo "vladks change" >> CLAUDE.md
echo "vladks change" >> README.md
jq '.scripts["custom"] = "echo test"' package.json > tmp.json
mv tmp.json package.json

git add CLAUDE.md README.md package.json
git commit -m "test: modify multiple files"

# Sync
```

### Expected Behavior
1. ✅ Detect multiple conflicts
2. ✅ Process each file with appropriate strategy
3. ✅ Auto-resolve what's possible
4. ✅ Report manual conflicts (if any)
5. ✅ Batch resolution

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output:
# - "📝 Conflicted Files:"
# - "  CLAUDE.md"
# - "  README.md"
# - "  package.json"
# - Each file resolved individually
# - "✅ All conflicts resolved and committed"
```

### Validation
```bash
# Check all files resolved
! git diff --name-only --diff-filter=U

# Verify merge commit
git log -1 --pretty=format:"%s"
```

---

## Scenario 8: Lock File Conflict

### Setup
```bash
# Modify package-lock.json directly (simulates local install)
npm install chalk@5.0.0

git add package-lock.json
git commit -m "test: update lock file"

# Sync (upstream likely has different lock file)
```

### Expected Behavior
1. ✅ Detect package-lock.json conflict
2. ✅ Apply REGENERATE strategy
3. ✅ Delete lock file
4. ✅ Run npm install
5. ✅ Generate new lock file from package.json

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output:
# - "Resolving: package-lock.json"
# - "Strategy: Regenerate file"
# - "✅ Removed (will regenerate)"
# - "Running npm install..."
```

### Validation
```bash
# Verify lock file regenerated
git diff HEAD~1 package-lock.json

# Verify dependencies installed
npm list | grep chalk
```

---

## Scenario 9: Fork-Only Directory (No Conflict)

### Setup
```bash
# Add content to vladks/ directory
mkdir -p vladks/test
echo "test" > vladks/test/file.md

git add vladks/
git commit -m "test: add vladks content"

# Sync (upstream doesn't have vladks/)
```

### Expected Behavior
1. ✅ vladks/ directory never conflicts
2. ✅ Merge completes cleanly
3. ✅ vladks/ content preserved

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output:
# - "✅ vladks/"
# - "  Strategy: AUTO_OURS (fork-only directory)"
# - "  Action: Kept (no conflict possible)"
```

### Validation
```bash
# Verify vladks/ content intact
cat vladks/test/file.md
# Should show: "test"
```

---

## Scenario 10: Unmodified File (Auto-Accept Upstream)

### Setup
```bash
# Don't modify any upstream files
# Let upstream update files

# Sync
```

### Expected Behavior
1. ✅ Detect files changed only by upstream
2. ✅ Apply AUTO_UPSTREAM strategy
3. ✅ Accept all upstream versions
4. ✅ No manual intervention

### Test Commands
```bash
# Invoke agent
Use upstream-sync agent

# Expected output:
# - "Merge completed cleanly (no conflicts)"
# OR
# - "Strategy: AUTO_UPSTREAM (unmodified file)"
# - "Action: Accepted"
```

---

## Comprehensive Test Suite

### Run All Scenarios
```bash
#!/bin/bash
# test-all-scenarios.sh

scenarios=(
  "scenario-1-clean"
  "scenario-2-claude-md"
  "scenario-3-package-json"
  "scenario-4-source-code"
  "scenario-5-build-failure"
  "scenario-6-test-failure"
  "scenario-7-multiple-conflicts"
  "scenario-8-lock-file"
  "scenario-9-fork-only"
  "scenario-10-unmodified"
)

for scenario in "${scenarios[@]}"; do
  echo "══════════════════════════════"
  echo "Testing: $scenario"
  echo "══════════════════════════════"

  # Create test branch
  git checkout -b "test-$scenario" main

  # Run scenario setup
  source "scenarios/$scenario-setup.sh"

  # Invoke agent
  echo "Invoking upstream-sync agent..."
  # (Use Claude Code to invoke agent)

  # Validate results
  source "scenarios/$scenario-validate.sh"

  # Clean up
  git checkout main
  git branch -D "test-$scenario"

  echo "✅ $scenario completed"
  echo ""
done

echo "══════════════════════════════"
echo "All scenarios tested!"
echo "══════════════════════════════"
```

---

## Success Criteria

### Must Pass
- [ ] Scenario 1: Clean merge works
- [ ] Scenario 2: CLAUDE.md conflict resolved
- [ ] Scenario 3: package.json conflict merged
- [ ] Scenario 5: Build failure triggers rollback
- [ ] Scenario 8: Lock files regenerate
- [ ] Scenario 9: Fork directories never conflict

### Should Pass
- [ ] Scenario 4: Source code conflicts handled
- [ ] Scenario 6: Test failures offer choice
- [ ] Scenario 7: Multiple conflicts resolved
- [ ] Scenario 10: Unmodified files auto-accept

### Performance
- [ ] Merge completes in < 60 seconds
- [ ] Build completes in < 5 minutes
- [ ] Tests complete in < 10 minutes
- [ ] Overall sync < 15 minutes

---

## Test Report Template

```markdown
# Upstream Sync Agent Test Report

**Date**: YYYY-MM-DD
**Tester**: [Name]
**Fork**: vladimir-ks/claude-flow-vladks
**Upstream Commit**: [commit hash]

## Results Summary

| Scenario | Status | Notes |
|----------|--------|-------|
| 1. Clean Merge | ✅ Pass | |
| 2. CLAUDE.md Conflict | ✅ Pass | |
| 3. package.json Conflict | ✅ Pass | |
| 4. Source Code Conflict | ✅ Pass | |
| 5. Build Failure | ✅ Pass | Rollback worked |
| 6. Test Failure | ✅ Pass | User choice offered |
| 7. Multiple Conflicts | ✅ Pass | |
| 8. Lock File Conflict | ✅ Pass | |
| 9. Fork-Only Directory | ✅ Pass | |
| 10. Unmodified File | ✅ Pass | |

## Issues Found
- None

## Recommendations
- Agent ready for production use

## Next Steps
- Move agent-spec.md to vladks/agents/
- Document agent in vladks/README.md
```

---

**Created**: 2025-10-08
**Last Updated**: 2025-10-08
