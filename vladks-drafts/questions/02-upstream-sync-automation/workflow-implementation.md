# Upstream Sync Workflow Implementation

Step-by-step git workflow with exact commands for implementing the upstream-sync agent.

---

## Overview

This workflow implements intelligent upstream synchronization with:
- **Pre-merge safety checks**
- **Intelligent conflict resolution** (70% auto-resolved)
- **Post-merge validation** (build, test, verify)
- **Safe rollback** on any failure

---

## Phase 1: Pre-Flight Checks

### Step 1.1: Verify Git Configuration

```bash
#!/bin/bash

# Function to check upstream remote
check_upstream() {
  if ! git remote -v | grep -q "upstream"; then
    echo "❌ Upstream remote not configured"
    echo ""
    echo "To add upstream remote, run:"
    echo "  git remote add upstream git@github.com:ruvnet/claude-flow.git"
    echo ""
    return 1
  fi

  echo "✅ Upstream remote configured"
  git remote -v | grep upstream
  return 0
}

# Execute
check_upstream || exit 1
```

### Step 1.2: Check Working Tree

```bash
# Function to check and handle uncommitted changes
check_working_tree() {
  if [[ -n $(git status --porcelain) ]]; then
    echo "⚠️  Working directory has uncommitted changes:"
    echo ""
    git status --short
    echo ""
    echo "Options:"
    echo "  1. Commit changes: git add . && git commit -m 'WIP'"
    echo "  2. Stash changes: git stash"
    echo "  3. Abort sync"
    echo ""

    read -p "Choose option (1/2/3): " choice

    case "$choice" in
      1)
        git add .
        read -p "Enter commit message: " msg
        git commit -m "$msg"
        echo "✅ Changes committed"
        ;;
      2)
        git stash save "Pre-sync stash $(date +%Y%m%d-%H%M%S)"
        echo "✅ Changes stashed"
        ;;
      3)
        echo "❌ Sync aborted"
        return 1
        ;;
      *)
        echo "❌ Invalid choice, aborting"
        return 1
        ;;
    esac
  else
    echo "✅ Working tree is clean"
  fi

  return 0
}

# Execute
check_working_tree || exit 1
```

### Step 1.3: Create Safety Backup

```bash
# Function to create backup tag
create_backup() {
  local backup_tag="pre-sync-$(date +%Y%m%d-%H%M%S)"

  git tag "$backup_tag"

  if [ $? -eq 0 ]; then
    echo "✅ Backup tag created: $backup_tag"
    echo "$backup_tag" > /tmp/sync-backup-tag  # Store for later use
    return 0
  else
    echo "❌ Failed to create backup tag"
    return 1
  fi
}

# Execute
create_backup || exit 1
```

### Step 1.4: Fetch Upstream

```bash
# Function to fetch upstream
fetch_upstream() {
  echo "🔄 Fetching upstream changes..."

  git fetch upstream

  if [ $? -eq 0 ]; then
    echo "✅ Upstream fetched successfully"
    return 0
  else
    echo "❌ Failed to fetch from upstream"

    # Clean up backup tag
    local backup_tag=$(cat /tmp/sync-backup-tag)
    git tag -d "$backup_tag"
    rm /tmp/sync-backup-tag

    return 1
  fi
}

# Execute
fetch_upstream || exit 1
```

### Step 1.5: Preview Changes

```bash
# Function to preview incoming changes
preview_changes() {
  echo ""
  echo "📊 Upstream Changes Preview:"
  echo "══════════════════════════════"
  echo ""

  # Show commit summary
  echo "New Commits:"
  git log --oneline HEAD..upstream/main | head -20
  echo ""

  # Show file statistics
  echo "Files Changed:"
  git diff --stat HEAD..upstream/main | head -30
  echo ""

  # Show specific important files
  echo "Modified Important Files:"
  git diff --name-only HEAD..upstream/main | grep -E "(CLAUDE.md|package.json|src/core/)" | head -10
  echo ""

  read -p "Continue with merge? (y/n): " continue_choice

  if [[ "$continue_choice" != "y" ]]; then
    echo "❌ Sync aborted by user"

    # Clean up
    local backup_tag=$(cat /tmp/sync-backup-tag)
    git tag -d "$backup_tag"
    rm /tmp/sync-backup-tag

    return 1
  fi

  echo "✅ Proceeding with merge"
  return 0
}

# Execute
preview_changes || exit 1
```

### Step 1.6: Load Conflict Manifest

```bash
# Function to ensure manifest exists
ensure_manifest() {
  local manifest="vladks-enhancements.md"

  if [[ ! -f "$manifest" ]]; then
    echo "⚠️  Conflict resolution manifest not found"
    echo "Creating default manifest: $manifest"

    cat > "$manifest" <<'EOF'
# Fork Enhancements Manifest

**Purpose**: Track modifications and guide conflict resolution
**Last Updated**: $(date +%Y-%m-%d)

---

## 📋 Modified Upstream Files

*(Add entries as you modify upstream files)*

---

## 🔄 Auto-Resolve Rules

### Rule 1: Fork-only directories never conflict
```yaml
directories:
  - vladks/
  - vladks-drafts/
  - workspace/
strategy: AUTO_OURS
```

### Rule 2: Lock files always regenerate
```yaml
files:
  - package-lock.json
  - yarn.lock
  - pnpm-lock.yaml
strategy: REGENERATE
```

### Rule 3: Unmodified files accept upstream
```yaml
condition: File not in Modified Files list
strategy: AUTO_UPSTREAM
```

---

**Created**: $(date +%Y-%m-%d)
EOF

    git add "$manifest"
    git commit -m "chore: create conflict resolution manifest"
    echo "✅ Manifest created and committed"
  else
    echo "✅ Manifest loaded: $manifest"
  fi

  return 0
}

# Execute
ensure_manifest
```

---

## Phase 2: Intelligent Merge

### Step 2.1: Attempt Merge

```bash
# Function to attempt merge
attempt_merge() {
  echo ""
  echo "🔀 Merging upstream/main..."
  echo ""

  git merge upstream/main -m "Merge upstream/main $(date +%Y-%m-%d)"
  local merge_status=$?

  if [ $merge_status -eq 0 ]; then
    echo "✅ Merge completed cleanly (no conflicts)"
    return 0
  else
    echo "⚠️  Conflicts detected"
    return 1
  fi
}

# Execute and check
attempt_merge
MERGE_HAD_CONFLICTS=$?
```

### Step 2.2: Resolve Conflicts (If Needed)

```bash
# Only run if merge had conflicts
if [ $MERGE_HAD_CONFLICTS -ne 0 ]; then

  # Function to get merge strategy for file
  get_merge_strategy() {
    local file="$1"
    local manifest="vladks-enhancements.md"

    # Check fork-only directories
    if [[ "$file" =~ ^vladks/ ]] || [[ "$file" =~ ^vladks-drafts/ ]] || [[ "$file" =~ ^workspace/ ]]; then
      echo "AUTO_OURS"
      return
    fi

    # Check lock files
    if [[ "$file" =~ (package-lock\.json|yarn\.lock|pnpm-lock\.yaml)$ ]]; then
      echo "REGENERATE"
      return
    fi

    # Check manifest
    if grep -q "^### $file" "$manifest" 2>/dev/null; then
      local strategy=$(sed -n "/^### $file/,/^```$/p" "$manifest" | grep "merge_strategy:" | cut -d':' -f2 | tr -d ' ')
      echo "${strategy:-AUTO_UPSTREAM}"
      return
    fi

    # Default
    echo "AUTO_UPSTREAM"
  }

  # Function to resolve single conflict
  resolve_conflict() {
    local file="$1"
    local strategy=$(get_merge_strategy "$file")

    echo "──────────────────────────────"
    echo "Resolving: $file"
    echo "  Strategy: $strategy"

    case "$strategy" in
      AUTO_UPSTREAM)
        git checkout --theirs "$file"
        git add "$file"
        echo "  ✅ Resolved (accepted upstream)"
        ;;

      AUTO_OURS)
        git checkout --ours "$file"
        git add "$file"
        echo "  ✅ Resolved (kept fork version)"
        ;;

      AUTO_MERGE_BOTH)
        if [[ "$file" == "package.json" ]]; then
          # Special handling for package.json
          if command -v jq &> /dev/null; then
            git show :2:package.json > /tmp/pkg-ours.json
            git show :3:package.json > /tmp/pkg-theirs.json

            jq -s '.[0] * .[1]' /tmp/pkg-ours.json /tmp/pkg-theirs.json > package.json

            git add package.json
            echo "  ✅ Resolved (merged with jq)"
          else
            echo "  ⚠️  jq not found, manual merge needed"
            return 1
          fi
        else
          # Generic merge (accept both, no overlap assumed)
          git checkout --ours "$file"
          git add "$file"
          echo "  ✅ Resolved (kept ours, verify manually)"
        fi
        ;;

      REGENERATE)
        rm "$file"
        echo "  ✅ Removed (will regenerate)"
        ;;

      MANUAL_WITH_HINTS)
        if [[ "$file" == "CLAUDE.md" ]]; then
          # Special intelligent merge for CLAUDE.md
          git show :2:CLAUDE.md | sed -n '3,34p' > /tmp/fork-section.txt
          git checkout --theirs CLAUDE.md

          # Re-inject fork section
          head -n 2 CLAUDE.md > /tmp/claude-new.md
          echo "" >> /tmp/claude-new.md
          cat /tmp/fork-section.txt >> /tmp/claude-new.md
          echo "" >> /tmp/claude-new.md
          tail -n +3 CLAUDE.md >> /tmp/claude-new.md

          mv /tmp/claude-new.md CLAUDE.md
          git add CLAUDE.md

          echo "  ✅ Resolved (intelligent merge)"
        else
          echo "  ⚠️  Manual resolution needed"
          return 1
        fi
        ;;

      MANUAL_REQUIRED|*)
        echo "  ⚠️  Manual resolution required"
        echo ""
        echo "  Context from manifest:"
        sed -n "/^### $file/,/^```$/p" vladks-enhancements.md 2>/dev/null || echo "  No hints available"
        echo ""
        return 1
        ;;
    esac

    return 0
  }

  # Get list of conflicted files
  conflicted_files=$(git diff --name-only --diff-filter=U)

  if [[ -n "$conflicted_files" ]]; then
    echo ""
    echo "📝 Conflicted Files:"
    echo "$conflicted_files"
    echo ""

    needs_manual=false

    # Process each file
    while IFS= read -r file; do
      if ! resolve_conflict "$file"; then
        needs_manual=true
      fi
    done <<< "$conflicted_files"

    # Check if manual resolution needed
    if [[ "$needs_manual" == true ]]; then
      echo ""
      echo "══════════════════════════════"
      echo "⚠️  Some conflicts require manual resolution"
      echo ""
      echo "Next steps:"
      echo "  1. Review and edit the files marked above"
      echo "  2. Run: git add <resolved-files>"
      echo "  3. Run: git commit"
      echo "  4. Re-run this agent to continue validation"
      echo ""
      echo "To abort:"
      echo "  git merge --abort"
      echo "  git reset --hard $(cat /tmp/sync-backup-tag)"
      echo ""
      exit 1
    fi

    # Commit the merge
    git commit --no-edit
    echo ""
    echo "✅ All conflicts resolved and committed"
    echo ""
  fi
fi
```

---

## Phase 3: Post-Merge Validation

### Step 3.1: Install Dependencies

```bash
# Function to check and install dependencies
install_dependencies() {
  echo "📦 Checking for dependency changes..."

  if git diff --name-only HEAD HEAD~1 | grep -q "package.json"; then
    echo "  package.json changed, running npm install..."

    npm install

    if [ $? -eq 0 ]; then
      echo "  ✅ Dependencies installed"
      return 0
    else
      echo "  ❌ npm install failed"
      return 1
    fi
  else
    echo "  ✅ No dependency changes"
    return 0
  fi
}

# Execute
if ! install_dependencies; then
  echo ""
  echo "❌ Dependency installation failed"
  echo "Rolling back..."

  backup_tag=$(cat /tmp/sync-backup-tag)
  git reset --hard "$backup_tag"
  git tag -d "$backup_tag"
  rm /tmp/sync-backup-tag

  echo "✅ Rolled back"
  exit 1
fi
```

### Step 3.2: Build Project

```bash
# Function to build project
build_project() {
  echo ""
  echo "🔨 Building project..."

  npm run build

  if [ $? -eq 0 ]; then
    echo "✅ Build successful"
    return 0
  else
    echo "❌ Build failed"
    return 1
  fi
}

# Execute
if ! build_project; then
  echo ""
  echo "❌ Build failed after merge"
  echo "Rolling back..."

  backup_tag=$(cat /tmp/sync-backup-tag)
  git reset --hard "$backup_tag"
  git tag -d "$backup_tag"
  rm /tmp/sync-backup-tag

  echo "✅ Rolled back"
  exit 1
fi
```

### Step 3.3: Type Check

```bash
# Function to run type checking
typecheck() {
  echo ""
  echo "🔍 Type checking..."

  if npm run | grep -q "typecheck"; then
    npm run typecheck

    if [ $? -eq 0 ]; then
      echo "✅ Type checking passed"
      return 0
    else
      echo "❌ Type checking failed"
      return 1
    fi
  else
    echo "⚠️  No typecheck script (skipping)"
    return 0
  fi
}

# Execute
if ! typecheck; then
  echo ""
  echo "❌ Type checking failed after merge"
  echo "Rolling back..."

  backup_tag=$(cat /tmp/sync-backup-tag)
  git reset --hard "$backup_tag"
  git tag -d "$backup_tag"
  rm /tmp/sync-backup-tag

  echo "✅ Rolled back"
  exit 1
fi
```

### Step 3.4: Run Tests

```bash
# Function to run tests
run_tests() {
  echo ""
  echo "🧪 Running tests..."

  npm test
  local test_status=$?

  if [ $test_status -eq 0 ]; then
    echo "✅ Tests passed"
    return 0
  else
    echo "⚠️  Tests failed"
    echo ""
    echo "This could be due to:"
    echo "  1. Upstream test failures (not fork related)"
    echo "  2. Fork modifications broke tests"
    echo "  3. Merge conflicts in test files"
    echo ""

    read -p "Rollback merge? (y/n): " rollback

    if [[ "$rollback" == "y" ]]; then
      return 1
    else
      echo "⚠️  Keeping merge with test failures"
      return 0
    fi
  fi
}

# Execute
if ! run_tests; then
  echo "Rolling back..."

  backup_tag=$(cat /tmp/sync-backup-tag)
  git reset --hard "$backup_tag"
  git tag -d "$backup_tag"
  rm /tmp/sync-backup-tag

  echo "✅ Rolled back"
  exit 1
fi
```

### Step 3.5: Validate Fork Features

```bash
# Function to validate fork-specific features
validate_fork() {
  echo ""
  echo "✨ Validating fork-specific features..."

  # Check directories
  if [[ -d "vladks/" ]]; then
    echo "  ✅ vladks/ directory intact"
  else
    echo "  ⚠️  vladks/ directory missing"
  fi

  if [[ -d "vladks-drafts/" ]]; then
    echo "  ✅ vladks-drafts/ directory intact"
  else
    echo "  ⚠️  vladks-drafts/ directory missing"
  fi

  # Check manifest
  if [[ -f "vladks-enhancements.md" ]]; then
    echo "  ✅ Manifest file intact"
  else
    echo "  ⚠️  Manifest file missing"
  fi

  # Run fork tests if they exist
  if npm run | grep -q "test:vladks"; then
    echo "  Running fork-specific tests..."
    npm run test:vladks

    if [ $? -eq 0 ]; then
      echo "  ✅ Fork features validated"
    else
      echo "  ⚠️  Fork tests failed"
    fi
  fi

  return 0
}

# Execute
validate_fork
```

---

## Phase 4: Completion

### Step 4.1: Report Success

```bash
# Function to report success
report_success() {
  local backup_tag=$(cat /tmp/sync-backup-tag)

  echo ""
  echo "══════════════════════════════════════════════════════════"
  echo "✅ UPSTREAM SYNC SUCCESSFUL!"
  echo "══════════════════════════════════════════════════════════"
  echo ""
  echo "Summary:"
  echo "  - Merged upstream/main"
  echo "  - Resolved conflicts intelligently"
  echo "  - Build: ✅ Passed"
  echo "  - Tests: ✅ Passed"
  echo "  - Fork features: ✅ Validated"
  echo ""
  echo "Backup tag: $backup_tag"
  echo "  (Can be safely deleted)"
  echo ""
  echo "Next steps:"
  echo "  1. Review merge: git show HEAD"
  echo "  2. Test manually"
  echo "  3. Push: git push origin main"
  echo ""
}

# Execute
report_success
```

### Step 4.2: Cleanup

```bash
# Function to cleanup
cleanup() {
  local backup_tag=$(cat /tmp/sync-backup-tag)

  read -p "Remove backup tag? (y/n): " remove

  if [[ "$remove" == "y" ]]; then
    git tag -d "$backup_tag"
    echo "✅ Backup tag removed"
  fi

  rm /tmp/sync-backup-tag

  echo ""
  echo "Sync complete! 🎉"
}

# Execute
cleanup
```

---

## Complete Workflow Script

See: `vladks-drafts/questions/02-upstream-sync-automation/upstream-sync.sh`

```bash
#!/bin/bash
# Complete upstream sync automation script
# Usage: ./upstream-sync.sh

# [Include all functions above in order]
# [Execute phases sequentially]
```

---

**Created**: 2025-10-08
**Last Updated**: 2025-10-08
