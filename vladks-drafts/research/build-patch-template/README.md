# Build Patch Template

This directory contains templates for tracking and applying build modifications in the vladks fork.

## Contents

- `package.json.patch` - Example patch for package.json modifications
- `patch-manifest.json` - Metadata about patches
- `version-compatibility.json` - Upstream version compatibility matrix
- `testing-checklist.md` - Testing procedures for patches
- `apply-patches.sh` - Script to apply all patches
- `generate-patches.sh` - Script to generate patches from current state

## Usage

### 1. Generate Patches

After making modifications to upstream files:

```bash
# Generate patches from tracked files in vladks-enhancements.md
bash build-patch-template/generate-patches.sh

# This creates:
# - vladks/patches/*.patch
# - vladks/patches/manifest.json
```

### 2. Apply Patches

When syncing with upstream:

```bash
# Apply all vladks patches
bash build-patch-template/apply-patches.sh

# Or apply specific patch
git apply vladks/patches/package_json.patch
```

### 3. Test Patches

```bash
# Test that patches apply cleanly
git apply --check vladks/patches/*.patch

# Test full build after applying
npm run build
```

### 4. Update Compatibility Matrix

```bash
# After successful upstream sync
node build-patch-template/update-compatibility.js
```

## Patch Workflow

```
┌─────────────────────────────────────────────────────────┐
│ 1. Make Modifications                                    │
│    - Edit upstream files                                 │
│    - Track in vladks-enhancements.md                     │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 2. Generate Patches                                      │
│    bash generate-patches.sh                              │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 3. Test Patches                                          │
│    git apply --check vladks/patches/*.patch              │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 4. Commit Patches                                        │
│    git add vladks/patches/                               │
│    git commit -m "chore: update vladks patches"          │
└─────────────────────────────────────────────────────────┘

═══════════════════════════════════════════════════════════
UPSTREAM SYNC
═══════════════════════════════════════════════════════════

┌─────────────────────────────────────────────────────────┐
│ 1. Revert Patches (optional)                             │
│    git apply --reverse vladks/patches/*.patch            │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 2. Fetch Upstream                                        │
│    git fetch upstream                                    │
│    git merge upstream/main                               │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 3. Apply Patches                                         │
│    bash apply-patches.sh                                 │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 4. Resolve Conflicts (if any)                            │
│    git apply --reject vladks/patches/*.patch             │
│    # Manually resolve .rej files                         │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 5. Regenerate Patches                                    │
│    bash generate-patches.sh                              │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 6. Test Build                                            │
│    npm run build                                         │
│    npm test                                              │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 7. Update Compatibility Matrix                           │
│    node update-compatibility.js                          │
└─────────────────────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────────────────────┐
│ 8. Commit Merged Result                                  │
│    git add .                                             │
│    git commit -m "chore: sync with upstream vX.X.X"      │
└─────────────────────────────────────────────────────────┘
```

## Patch Files

Patches are stored in `vladks/patches/`:

- `package_json.patch` - Build script modifications
- `README_md.patch` - Fork documentation
- `CLAUDE_md.patch` - Fork instructions
- `...` (generated from vladks-enhancements.md)

## Compatibility Matrix

Tracks which vladks patches work with which upstream versions:

```json
{
  "patches": {
    "package_json.patch": {
      "compatible": ["2.5.0-alpha.131", "2.5.0-alpha.130"],
      "incompatible": ["2.4.0"],
      "lastTested": "2.5.0-alpha.131"
    }
  }
}
```

## Best Practices

1. **Always generate patches after modifications**
2. **Test patches on clean upstream before committing**
3. **Update compatibility matrix after upstream sync**
4. **Document why each patch exists**
5. **Keep patches small and focused**
6. **Use descriptive patch names**

## Troubleshooting

### Patch Fails to Apply

```bash
# Check what would happen
git apply --check --verbose vladks/patches/file.patch

# Apply with reject files
git apply --reject vladks/patches/file.patch

# Manually resolve file.rej
vim file.rej  # See what failed

# Fix the file
vim file

# Regenerate patch
bash generate-patches.sh
```

### Conflicts After Upstream Merge

```bash
# Option 1: Accept upstream changes
git checkout --theirs package.json

# Option 2: Keep vladks changes
git checkout --ours package.json

# Option 3: Manual merge
vim package.json  # Manually merge

# Regenerate patches after resolution
bash generate-patches.sh
```

### Patch Out of Date

```bash
# Regenerate all patches from current state
bash generate-patches.sh

# Test that build still works
npm run build

# Update compatibility matrix
node update-compatibility.js
```

## See Also

- `../build-system-complete.md` - Full build system analysis
- `../build-customization-patterns.md` - Customization patterns
- `../../vladks-enhancements.md` - Tracked modifications
