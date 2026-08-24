# Patch: [Short Description]

**Status**: ✅ Active | ⚠️ Needs Update | ❌ Obsolete
**Created**: YYYY-MM-DD
**Author**: vladks
**Upstream Version**: v2.5.0-alpha.131
**Compatibility**: Compatible with v2.5.x

---

## 📋 Overview

Brief description of what this patch does and why it's needed.

### Purpose
- Main purpose
- Problem solved
- Feature enabled

### Impact
- Files modified: N files
- Lines changed: +XX/-YY
- Build impact: None | Minor | Significant

---

## 📁 Modified Files

### File 1: `src/example/file.ts`
**Reason**: Why this file needs modification
**Changes**:
- Change 1: Description
- Change 2: Description

**Original Code** (lines XX-YY):
```typescript
// Original implementation
```

**Patched Code**:
```typescript
// Modified implementation
```

### File 2: `path/to/another/file.ts`
[Repeat structure for each modified file]

---

## 🔧 Application Instructions

### Prerequisites
- [ ] Clean working directory (`git status`)
- [ ] Upstream version matches
- [ ] Backup created (if desired)

### Apply Patch

#### Method 1: Manual Application
```bash
# 1. Open files
# 2. Apply changes per "Modified Files" section
# 3. Save and build
```

#### Method 2: Git Patch (if .diff provided)
```bash
# Apply patch file
git apply vladks-drafts/templates/build-patches/example.patch

# Or with conflict resolution
git apply --3way vladks-drafts/templates/build-patches/example.patch
```

#### Method 3: Automated Script (if provided)
```bash
./apply-patch.sh
```

### Verification

```bash
# 1. Build project
npm run build

# 2. Run tests
npm test

# 3. Verify functionality
# [Specific verification steps]

# 4. Confirm modification
git diff src/example/file.ts
```

---

## 🔄 Merge Strategy

### On Upstream Update

**If file unchanged**:
```bash
# Safe - accept upstream
git checkout --theirs src/example/file.ts
# Then reapply patch
```

**If file modified**:
```bash
# Manual resolution required
# 1. Read upstream changes
git diff upstream/main src/example/file.ts

# 2. Assess impact on patch
# 3. Merge changes manually
# 4. Retest thoroughly
```

### Conflict Resolution

1. **Read Changes**: Understand what upstream modified
2. **Assess Impact**: Does it conflict with patch logic?
3. **Merge Manually**: Combine both sets of changes
4. **Test Extensively**: Verify both functionalities work
5. **Update This File**: Document any changes to patch

---

## 🧪 Testing

### Unit Tests
```bash
npm test -- src/example/file.test.ts
```

### Integration Tests
```bash
npm run test:integration
```

### Manual Testing
1. Test scenario 1: [Description and expected result]
2. Test scenario 2: [Description and expected result]
3. Test scenario 3: [Description and expected result]

### Regression Tests
- [ ] Existing feature A still works
- [ ] Existing feature B still works
- [ ] No unexpected side effects

---

## 🔙 Rollback Procedure

### If Patch Causes Issues

```bash
# 1. Revert file changes
git checkout HEAD -- src/example/file.ts

# 2. Rebuild
npm run clean && npm run build

# 3. Test original functionality
npm test

# 4. Document issues
# Add to this file under "Known Issues"
```

---

## 📊 Metrics

### Code Changes
- Files: N
- Lines added: +XX
- Lines removed: -YY
- Net change: ±ZZ

### Build Impact
- Build time increase: X seconds
- Bundle size change: Y KB

### Maintenance Cost
- Merge conflicts (historical): N occurrences
- Update frequency: Once per X releases

---

## 🐛 Known Issues

### Issue 1: [Description]
**Problem**: Description of problem
**Workaround**: How to work around it
**Status**: Open | Investigating | Fixed in vX.Y.Z

[Add more issues as discovered]

---

## 📚 Related Documentation

- Investigation: `vladks-drafts/questions/XX-topic/`
- Research: `vladks-drafts/research/topic-analysis.md`
- Implementation: `vladks/features/XX-feature/`

---

## 🗂️ Change History

### YYYY-MM-DD - v1.0
- Initial patch creation
- Implemented feature X

### YYYY-MM-DD - v1.1
- Updated for upstream v2.5.1
- Fixed compatibility issue Y

---

## ✅ Validation Checklist

Before marking patch as "Active":

- [ ] Patch applied successfully
- [ ] All tests pass
- [ ] Manual testing complete
- [ ] Documentation updated
- [ ] Tracked in vladks-enhancements.md
- [ ] Merge strategy defined
- [ ] Rollback tested

---

**Maintainer Notes**: [Any additional notes for future maintenance]
