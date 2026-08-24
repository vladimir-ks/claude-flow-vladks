# Conflict Patterns & Resolution Strategies

## Common Conflict Types

### 1. Documentation Conflicts
**Files**: README.md, docs/, *.md

**Pattern**:
```
<<<<<<< HEAD (vladks)
Your changes
=======
Upstream changes
>>>>>>> upstream/main
```

**Resolution Strategy**:
- If vladks never modified: Accept upstream (AUTO)
- If vladks customized: Manual review required
- Check vladks-enhancements.md for guidance

### 2. Source Code Conflicts
**Files**: src/**/*.js, src/**/*.ts

**Pattern**: Both modified same function

**Resolution Strategy**:
- Always MANUAL (code logic requires human review)
- Mark in vladks-enhancements.md if vladks patched
- Consider: Can vladks changes be moved to separate file?

### 3. Configuration Conflicts
**Files**: package.json, tsconfig.json, .eslintrc

**Pattern**: Both added different dependencies/settings

**Resolution Strategy**:
- package.json: MANUAL (dependencies need review)
- Other configs: Check if vladks customized
- Prefer: Merge both changes if non-conflicting

### 4. Build System Conflicts
**Files**: webpack.config.js, rollup.config.js, build scripts

**Resolution Strategy**:
- MANUAL (build changes can break everything)
- Document in vladks-enhancements.md
- Test build after resolution

### 5. Lock File Conflicts
**Files**: package-lock.json, yarn.lock, pnpm-lock.yaml

**Pattern**: Dependency version conflicts

**Resolution Strategy**:
- Delete lock file
- Run `npm install` to regenerate
- AUTO (safe because regenerated)

---

## Auto-Resolvable Patterns

### Pattern 1: Upstream Added, vladks Unchanged
```bash
# Upstream added new file
# vladks never touched it
# Resolution: Accept upstream version (AUTO)
git checkout --theirs path/to/file
```

### Pattern 2: vladks Added, Upstream Unchanged
```bash
# vladks added custom file
# Upstream doesn't have it
# Resolution: Keep vladks version (AUTO)
git checkout --ours path/to/file
```

### Pattern 3: Both Modified Different Sections
```bash
# Upstream modified lines 1-10
# vladks modified lines 50-60
# No overlap
# Resolution: Auto-merge (git handles this)
```

### Pattern 4: Whitespace-Only Conflicts
```bash
# Only formatting differences
# Resolution: Accept either (AUTO)
# Or run prettier/formatter after merge
```

---

## Manual Resolution Required

### Pattern 1: Overlapping Logic Changes
```javascript
// Upstream:
function process(data) {
  return data.map(x => x * 2); // Changed algorithm
}

// vladks:
function process(data) {
  return data.filter(x => x > 0).map(x => x * 2); // Added filter
}

// Resolution: MANUAL (merge both changes carefully)
```

### Pattern 2: Conflicting API Changes
```javascript
// Upstream: Changed function signature
function fetch(url, options) { ... }

// vladks: Uses old signature
function fetch(url) { ... }

// Resolution: MANUAL (adapt vladks code to new API)
```

### Pattern 3: Dependency Version Conflicts
```json
// Upstream: "react": "^19.0.0"
// vladks: "react": "^18.0.0"

// Resolution: MANUAL (test compatibility, may break vladks features)
```

---

## vladks-enhancements.md Integration

### File Status Markers
```markdown
## Modified Files Registry

### src/core/config.ts
- **Status**: PATCHED
- **vladks Changes**: Added custom profile loading
- **Merge Strategy**: MANUAL
- **Conflict Hint**: Preserve `loadProfiles()` function
- **Test After Merge**: Profile system tests

### docs/README.md
- **Status**: CUSTOMIZED
- **vladks Changes**: Added fork information
- **Merge Strategy**: MANUAL
- **Conflict Hint**: Keep vladks sections, merge upstream updates

### .gitignore
- **Status**: EXTENDED
- **vladks Changes**: Added vladks-drafts/, workspace/
- **Merge Strategy**: AUTO (merge both)
- **Conflict Hint**: Combine both versions
```

### Auto-Resolve Rules
```markdown
## Auto-Resolve Rules

### Rule 1: Documentation
- If file not in Modified Files Registry → Accept upstream (AUTO)
- If file in registry → Manual review (MANUAL)

### Rule 2: Source Code
- Always MANUAL (except lock files)

### Rule 3: vladks-Only Directories
- vladks/, vladks-drafts/, workspace/ → Never conflict (SAFE)

### Rule 4: Lock Files
- package-lock.json, etc. → Regenerate (AUTO)
```

---

## Conflict Resolution Workflow

### Step 1: Detect Conflicts
```bash
# After merge attempt
git status

# List conflicted files
git diff --name-only --diff-filter=U
```

### Step 2: Categorize Files
```bash
# For each conflicted file:
# - Check vladks-enhancements.md
# - Determine: AUTO or MANUAL
```

### Step 3: Auto-Resolve Safe Files
```bash
# Accept upstream for safe files
git checkout --theirs path/to/safe/file
git add path/to/safe/file

# Or keep vladks for vladks-only files
git checkout --ours path/to/vladks/file
git add path/to/vladks/file
```

### Step 4: Report Manual Files
```bash
# List files requiring manual resolution
echo "Manual resolution needed:"
git diff --name-only --diff-filter=U
```

### Step 5: Validate After Resolution
```bash
# Check all conflicts resolved
git status

# No unmerged paths? Good to proceed
# Still have conflicts? Continue resolving
```

---

## Examples from claude-flow

### Example 1: CLAUDE.md Conflict

**Scenario**: Both vladks and upstream modified CLAUDE.md

**vladks Changes**: Added fork information section
**Upstream Changes**: Updated SPARC commands

**Resolution Strategy**: MANUAL
1. Keep vladks fork information section
2. Merge upstream SPARC updates
3. Remove any duplicates
4. Test that both changes work together

**In vladks-enhancements.md**:
```markdown
### CLAUDE.md
- **Status**: CUSTOMIZED
- **vladks Changes**: Added fork info (lines 1-35)
- **Merge Strategy**: MANUAL
- **Conflict Hint**: Preserve fork section, merge rest
```

### Example 2: package.json Conflict

**Scenario**: Both added different scripts

**vladks Changes**: Added `build:vladks` script
**Upstream Changes**: Added `build:wasm` script

**Resolution Strategy**: AUTO (non-overlapping)
1. Merge both scripts
2. Test both work

**In vladks-enhancements.md**:
```markdown
### package.json
- **Status**: EXTENDED
- **vladks Changes**: Added vladks-specific scripts
- **Merge Strategy**: AUTO (merge both)
- **Conflict Hint**: Combine scripts sections
```

### Example 3: src/core/config.ts Conflict

**Scenario**: Both modified same function

**vladks Changes**: Added profile loading
**Upstream Changes**: Refactored config structure

**Resolution Strategy**: MANUAL
1. Analyze both changes
2. Integrate profile loading into new structure
3. Test configuration system

**In vladks-enhancements.md**:
```markdown
### src/core/config.ts
- **Status**: PATCHED
- **vladks Changes**: Added loadProfiles() function (line 150)
- **Merge Strategy**: MANUAL
- **Conflict Hint**: Port loadProfiles() to new structure
- **Test**: Profile switching tests
```

---

## Tools & Commands Reference

### Check Conflict Status
```bash
git status
git diff --name-only --diff-filter=U
```

### Accept Theirs (Upstream)
```bash
git checkout --theirs path/to/file
git add path/to/file
```

### Accept Ours (vladks)
```bash
git checkout --ours path/to/file
git add path/to/file
```

### Manual Edit
```bash
# Edit file to resolve conflicts
vim path/to/file

# Mark as resolved
git add path/to/file
```

### Abort Merge
```bash
git merge --abort
```

### Continue After Resolution
```bash
git commit -m "Merge upstream/main"
```

---

**Last Updated**: 2025-10-08
