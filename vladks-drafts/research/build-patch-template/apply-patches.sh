#!/bin/bash
# Apply all vladks patches

set -e  # Exit on error (disabled for patch application)

echo "🔱 vladks: Applying patches..."

# Check if patches directory exists
if [ ! -d "vladks/patches" ]; then
  echo "❌ vladks/patches/ directory not found!"
  echo "   Generate patches first: bash scripts/vladks/generate-patches.sh"
  exit 1
fi

# Count patches
PATCH_COUNT=$(ls vladks/patches/*.patch 2>/dev/null | wc -l)

if [ "$PATCH_COUNT" -eq 0 ]; then
  echo "⏭️  No patches found in vladks/patches/"
  echo "   Generate patches first: bash scripts/vladks/generate-patches.sh"
  exit 0
fi

echo "📋 Found $PATCH_COUNT patches to apply"
echo ""

# Apply each patch
APPLIED_COUNT=0
FAILED_COUNT=0
SKIPPED_COUNT=0

for patch in vladks/patches/*.patch; do
  PATCH_NAME=$(basename "$patch")

  echo "📄 Processing $PATCH_NAME..."

  # Check if patch would apply cleanly
  if git apply --check "$patch" 2>/dev/null; then
    # Apply patch
    if git apply "$patch" 2>/dev/null; then
      echo "  ✅ Applied successfully"
      APPLIED_COUNT=$((APPLIED_COUNT + 1))
    else
      echo "  ❌ Failed to apply (unexpected error)"
      FAILED_COUNT=$((FAILED_COUNT + 1))
    fi
  else
    # Check if patch is already applied
    if git apply --check --reverse "$patch" 2>/dev/null; then
      echo "  ⏭️  Already applied (skipping)"
      SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
    else
      echo "  ❌ Cannot apply cleanly (conflicts detected)"
      echo ""
      echo "  Conflict details:"
      git apply --check "$patch" 2>&1 | sed 's/^/    /'
      echo ""
      echo "  Resolution options:"
      echo "    1. Apply with reject files: git apply --reject $patch"
      echo "    2. Manually merge: vim $(git apply --check "$patch" 2>&1 | grep "error:" | head -1 | awk '{print $2}')"
      echo "    3. Skip this patch and continue"
      echo ""

      # Prompt user
      read -p "  Choose [1=reject, 2=skip, 3=abort]: " choice

      case $choice in
        1)
          echo "  📝 Applying with reject files..."
          if git apply --reject "$patch" 2>&1; then
            echo "  ⚠️  Applied with conflicts (.rej files created)"
            echo "     Manually resolve .rej files, then:"
            echo "     - Edit conflicted files"
            echo "     - Run: bash scripts/vladks/generate-patches.sh"
            FAILED_COUNT=$((FAILED_COUNT + 1))
          else
            echo "  ❌ Failed even with --reject"
            FAILED_COUNT=$((FAILED_COUNT + 1))
          fi
          ;;
        2)
          echo "  ⏭️  Skipped $PATCH_NAME"
          SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
          ;;
        3|*)
          echo "  🛑 Aborting patch application"
          exit 1
          ;;
      esac
    fi
  fi
done

echo ""
echo "🔱 vladks: Patch application complete!"
echo "   ✅ Applied: $APPLIED_COUNT"
echo "   ⏭️  Skipped: $SKIPPED_COUNT"
echo "   ❌ Failed: $FAILED_COUNT"

if [ "$FAILED_COUNT" -gt 0 ]; then
  echo ""
  echo "⚠️  Some patches failed to apply!"
  echo ""
  echo "Next steps:"
  echo "  1. Find reject files: find . -name '*.rej'"
  echo "  2. Manually resolve conflicts in each .rej file"
  echo "  3. Regenerate patches: bash scripts/vladks/generate-patches.sh"
  echo "  4. Test build: npm run build"
  exit 1
fi

if [ "$APPLIED_COUNT" -gt 0 ]; then
  echo ""
  echo "✅ All patches applied successfully!"
  echo ""
  echo "Next steps:"
  echo "  1. Test build: npm run build"
  echo "  2. Verify changes: git status"
  echo "  3. Commit if needed: git add . && git commit -m 'chore: apply vladks patches'"
fi

# Check if there are any .rej files left
REJ_COUNT=$(find . -name "*.rej" 2>/dev/null | wc -l)
if [ "$REJ_COUNT" -gt 0 ]; then
  echo ""
  echo "⚠️  Warning: Found $REJ_COUNT .rej files"
  echo "   These are from previous patch failures."
  echo "   Review and remove: find . -name '*.rej' -delete"
fi
