# Build Patch Example Structure

Template structure for tracking build-time patches with version compatibility.

## Structure

```
build-patch-example/
├── README.md               # This file
├── patch-info.json         # Metadata (version, compatibility, purpose)
├── files/                  # Modified files
│   ├── original/          # Original file states
│   └── patched/           # Patched file states
├── diffs/                  # Git diffs
│   └── changes.diff       # Unified diff
├── apply-patch.sh          # Application script
└── test-patch.sh           # Verification script
```

## patch-info.json Template

```json
{
  "name": "example-patch",
  "version": "1.0.0",
  "created": "2025-10-09",
  "author": "vladks",
  "upstream": {
    "compatible": ["v2.5.0-alpha.131"],
    "tested": "v2.5.0-alpha.131",
    "minVersion": "v2.5.0",
    "maxVersion": "v2.6.0"
  },
  "purpose": "Brief description of patch purpose",
  "files": [
    {
      "path": "src/example/file.ts",
      "reason": "Why modified",
      "linesAdded": 10,
      "linesRemoved": 5
    }
  ],
  "testing": {
    "required": true,
    "commands": [
      "npm test",
      "npm run build"
    ]
  },
  "rollback": {
    "safe": true,
    "commands": [
      "git checkout HEAD -- src/example/file.ts"
    ]
  }
}
```

## apply-patch.sh Template

```bash
#!/bin/bash
set -euo pipefail

PATCH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Applying build patch..."

# 1. Verify upstream version
CURRENT_VERSION=$(node -p "require('./package.json').version")
echo "Current version: $CURRENT_VERSION"

# 2. Apply changes
git apply "$PATCH_DIR/diffs/changes.diff" || {
    echo "Error: Patch failed to apply"
    exit 1
}

# 3. Verify
echo "Patch applied successfully"
echo "Run: npm run build && npm test"
```

## Usage

```bash
# Create new patch
mkdir -p vladks-drafts/patches/my-patch
cp -r templates/build-patches/build-patch-example/* vladks-drafts/patches/my-patch/

# Customize
# 1. Edit patch-info.json
# 2. Add file diffs to diffs/
# 3. Update apply-patch.sh
# 4. Test with test-patch.sh

# Apply
cd vladks-drafts/patches/my-patch
./apply-patch.sh

# Verify
./test-patch.sh
```

## See Also

- `patch-tracking-template.md` - Detailed patch documentation
- `vladks-enhancements.md` - Central modification tracking
