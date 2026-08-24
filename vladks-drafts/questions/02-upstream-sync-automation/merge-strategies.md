# Merge Strategies & Best Practices

## Strategy Overview

### Strategy 1: Standard Merge (RECOMMENDED)
```bash
git fetch upstream
git merge upstream/main
```

**Pros**:
- Preserves complete history
- Shows when upstream changes were integrated
- Safe for collaborative work
- Easy to understand

**Cons**:
- Creates merge commits (extra commits in history)
- Can create "diamond" patterns in history

**Best For**: This fork (vladks-claude-flow)

### Strategy 2: Rebase
```bash
git fetch upstream
git rebase upstream/main
```

**Pros**:
- Clean linear history
- No merge commits
- Looks like sequential development

**Cons**:
- Rewrites history (dangerous if pushed)
- Harder to recover from mistakes
- Conflicts can be confusing

**Best For**: Solo work, never used for this fork

### Strategy 3: Squash Merge
```bash
git fetch upstream
git merge --squash upstream/main
git commit -m "Merge upstream changes"
```

**Pros**:
- Single commit for all upstream changes
- Clean history

**Cons**:
- Loses individual commit history
- Harder to track specific changes
- Not recommended for upstream syncs

**Best For**: Not this use case

---

## Recommended Workflow for vladks Fork

### Step-by-Step Process

#### 1. Pre-Merge Preparation
```bash
# Ensure working directory is clean
git status

# Commit or stash any uncommitted changes
git add .
git commit -m "WIP: save before upstream sync"
# OR
git stash

# Create backup tag
git tag pre-sync-$(date +%Y%m%d-%H%M%S)
```

#### 2. Fetch Latest Upstream
```bash
# Fetch without merging
git fetch upstream

# See what's coming
git log HEAD..upstream/main --oneline
```

#### 3. Review Changes
```bash
# See file changes
git diff HEAD..upstream/main --stat

# Review specific files
git diff HEAD..upstream/main -- path/to/file

# Check for breaking changes
git log upstream/main --grep="BREAKING"
```

#### 4. Perform Merge
```bash
# Merge upstream into current branch
git merge upstream/main -m "Merge upstream/main $(date +%Y-%m-%d)"

# If conflicts occur:
# - Resolve conflicts
# - git add <resolved-files>
# - git commit
```

#### 5. Post-Merge Validation
```bash
# Rebuild
npm run build

# Run tests
npm test

# Verify vladks features
npm run test:vladks  # If exists

# Check key functionality
npx claude-flow@alpha --version
```

#### 6. Finalize
```bash
# Push to fork
git push origin main

# Remove backup tag if successful
git tag -d pre-sync-YYYYMMDD-HHMMSS
```

---

## Safe vs Manual Files Classification

### Automatically Safe Files

#### Never Modified by vladks
```bash
# Documentation (if not customized)
docs/upstream-features.md
docs/api-reference.md

# Example files
examples/**/*

# Test files (if not customized)
tests/**/*

# Assets
images/**/*
assets/**/*
```

#### vladks-Only Directories (Never Conflict)
```bash
vladks/
vladks-drafts/
workspace/
.local/
```

#### Regeneratable Files
```bash
package-lock.json
yarn.lock
pnpm-lock.yaml
node_modules/  # Not committed but relevant
```

### Always Manual Files

#### Core Source Code
```bash
src/**/*.js
src/**/*.ts
```

#### Configuration Files
```bash
package.json        # Dependencies may conflict
tsconfig.json       # If vladks customized
webpack.config.js   # If vladks customized
CLAUDE.md           # vladks customized
```

#### Modified Upstream Files
```bash
# Any file listed in vladks-enhancements.md
# under "Modified Upstream Files" section
```

---

## Conflict Resolution Patterns

### Pattern 1: Accept All Upstream (Safe File)
```bash
# When vladks never touched the file
git checkout --theirs path/to/file
git add path/to/file
```

### Pattern 2: Keep All vladks (vladks-Only File)
```bash
# When file is vladks-specific
git checkout --ours path/to/file
git add path/to/file
```

### Pattern 3: Merge Both (Non-Overlapping)
```bash
# When changes don't overlap
# Git usually handles this automatically
# If marked as conflict, manually combine:

# 1. Open file
vim path/to/file

# 2. Find conflict markers
<<<<<<< HEAD
vladks changes
=======
upstream changes
>>>>>>> upstream/main

# 3. Combine both (remove markers)
vladks changes
upstream changes

# 4. Save and mark resolved
git add path/to/file
```

### Pattern 4: Prioritize Upstream, Adapt vladks
```bash
# When upstream refactored something vladks uses

# 1. Accept upstream version
git checkout --theirs path/to/file

# 2. Re-apply vladks changes to new structure
# (Manual editing required)

# 3. Test thoroughly
npm run build
npm test

# 4. Mark resolved
git add path/to/file
```

---

## Special Cases

### Case 1: package.json Conflicts

**Scenario**: Both added dependencies

**Resolution**:
```bash
# Don't use --theirs or --ours
# Manually merge dependencies section

# 1. Open package.json
vim package.json

# 2. Combine dependencies
{
  "dependencies": {
    ...vladks dependencies,
    ...upstream dependencies
  }
}

# 3. Remove conflict markers
# 4. Reinstall
npm install

# 5. Test
npm run build
```

### Case 2: CLAUDE.md Conflicts

**Scenario**: Both customized CLAUDE.md

**Resolution**:
```bash
# Keep vladks-specific sections
# Merge upstream improvements

# 1. Identify sections:
# - vladks: Fork information, vladks workflow
# - upstream: SPARC methodology, agent coordination

# 2. Combine both
# 3. Remove duplicates
# 4. Test that instructions don't conflict
```

### Case 3: Binary File Conflicts

**Scenario**: Images, compiled files

**Resolution**:
```bash
# Usually accept upstream (if not vladks-customized)
git checkout --theirs path/to/binary

# Or keep vladks version
git checkout --ours path/to/binary
```

---

## Rollback Strategies

### Rollback Before Commit

**If merge hasn't been committed yet**:
```bash
# Abort the merge
git merge --abort

# Returns to pre-merge state
```

### Rollback After Commit (Not Pushed)

**If merge committed but not pushed**:
```bash
# Reset to before merge
git reset --hard HEAD~1

# Or reset to specific tag
git reset --hard pre-sync-YYYYMMDD-HHMMSS
```

### Rollback After Push

**If merge pushed to origin**:
```bash
# Create revert commit
git revert -m 1 HEAD

# Or force reset (dangerous if others pulled)
git reset --hard HEAD~1
git push origin main --force
```

---

## Validation Checklist

### After Every Merge
- [ ] No unresolved conflicts (`git status` clean)
- [ ] Build succeeds (`npm run build`)
- [ ] Tests pass (`npm test`)
- [ ] vladks features work (manual testing)
- [ ] Package.json dependencies installed
- [ ] Lock files regenerated
- [ ] No breaking changes in vladks code

### Before Push
- [ ] Review commit history (`git log`)
- [ ] Verify all changes intentional
- [ ] Test in fresh clone (optional)
- [ ] Create backup tag
- [ ] Document merge in changelog

---

## Integration with vladks-enhancements.md

### How Merge Strategy Uses Manifest

**During Conflict Resolution**:
```bash
# Agent reads vladks-enhancements.md
# For each conflicted file:
#   1. Check if file is in "Modified Files" section
#   2. Read "Merge Strategy" field
#   3. Apply appropriate resolution:
#      - AUTO: Use git checkout --theirs/--ours
#      - MANUAL: Report to user with hints
```

**Example Logic**:
```javascript
// Pseudocode for agent
for (let file of conflictedFiles) {
  const entry = findInManifest(file);

  if (!entry) {
    // Not in manifest = vladks never touched it
    autoResolve(file, 'upstream');
  } else if (entry.mergeStrategy === 'AUTO') {
    autoResolve(file, entry.conflictHint);
  } else {
    reportManualConflict(file, entry.conflictHint);
  }
}
```

---

## Tools & Utilities

### Git Aliases (Optional)
```bash
# Add to ~/.gitconfig
[alias]
  sync = !git fetch upstream && git merge upstream/main
  conflicts = diff --name-only --diff-filter=U
  theirs = checkout --theirs
  ours = checkout --ours
```

### Usage
```bash
git sync         # Fetch and merge upstream
git conflicts    # List conflicted files
git theirs file  # Accept upstream version
git ours file    # Keep vladks version
```

---

**Last Updated**: 2025-10-08
