# Quick Setup Guide: Customized Fork Workflow

**Time Required:** 85 minutes
**Difficulty:** Beginner-friendly
**Goal:** Transform your fork into a fully customized workspace while maintaining easy upstream synchronization

---

## Table of Contents

- [Phase 1: Initial Setup (15 min)](#phase-1-initial-setup-15-min)
- [Phase 2: Local-Only Files Setup (10 min)](#phase-2-local-only-files-setup-10-min)
- [Phase 3: Branch Strategy (5 min)](#phase-3-branch-strategy-5-min)
- [Phase 4: Agent Customization (20 min)](#phase-4-agent-customization-20-min)
- [Phase 5: CLAUDE.md Customization (10 min)](#phase-5-claudemd-customization-10-min)
- [Phase 6: Testing (10 min)](#phase-6-testing-10-min)
- [Phase 7: Upstream Sync Workflow (15 min)](#phase-7-upstream-sync-workflow-15-min)
- [Quick Reference](#quick-reference-cheat-sheet)
- [Common Workflows](#common-workflows)
- [FAQ](#faq)
- [Troubleshooting](#troubleshooting)

---

## Phase 1: Initial Setup (15 min)

### Goal
Configure your fork with proper remotes and verify the installation works.

### Steps

**1. Clone your fork:**
```bash
# Replace YOUR_USERNAME with your GitHub username
git clone https://github.com/YOUR_USERNAME/claude-flow.git
cd claude-flow
```

**Expected output:**
```
Cloning into 'claude-flow'...
remote: Enumerating objects: 1234, done.
remote: Total 1234 (delta 0), reused 0 (delta 0)
Receiving objects: 100% (1234/1234), 2.50 MiB | 5.00 MiB/s, done.
```

**2. Add upstream remote:**
```bash
# Add the original repository as 'upstream'
git remote add upstream https://github.com/ruvnet/claude-flow.git

# Verify remotes
git remote -v
```

**Expected output:**
```
origin    https://github.com/YOUR_USERNAME/claude-flow.git (fetch)
origin    https://github.com/YOUR_USERNAME/claude-flow.git (push)
upstream  https://github.com/ruvnet/claude-flow.git (fetch)
upstream  https://github.com/ruvnet/claude-flow.git (push)
```

**3. Install dependencies:**
```bash
npm install
```

**Expected output:**
```
added 234 packages in 12s
```

**4. Build the project:**
```bash
npm run build
```

**Expected output:**
```
✓ Built successfully
```

**5. Test basic functionality:**
```bash
npx claude-flow sparc modes
```

**Expected output:**
```
Available SPARC Modes:
  spec-pseudocode    Analyze requirements and create pseudocode
  architect          Design system architecture
  ...
```

### ✅ Verification Checkpoint
- [ ] Repository cloned successfully
- [ ] Both origin and upstream remotes configured
- [ ] Dependencies installed without errors
- [ ] Build completed successfully
- [ ] SPARC modes command returns list of modes

---

## Phase 2: Local-Only Files Setup (10 min)

### Goal
Create a workspace structure that won't interfere with upstream merges.

### Steps

**1. Create workspace directories:**
```bash
# Create local workspace structure
mkdir -p workspace/{agents,profiles,experiments,docs}
mkdir -p .local/{agents,configs}
```

**What this creates:**
```
claude-flow/
├── workspace/          # Your working files (gitignored by default)
│   ├── agents/        # Custom agent experiments
│   ├── profiles/      # Project profiles
│   ├── experiments/   # Test scripts
│   └── docs/          # Personal notes
└── .local/            # Local overrides (never committed)
    ├── agents/        # Production custom agents
    └── configs/       # Local configurations
```

**2. Configure git to ignore workspace:**
```bash
# Add workspace to .git/info/exclude (local gitignore)
echo "workspace/" >> .git/info/exclude
echo ".local/" >> .git/info/exclude
echo "CLAUDE.local.md" >> .git/info/exclude
```

**Why .git/info/exclude?**
- Changes only affect your local repo
- Won't conflict with upstream .gitignore changes
- Keeps your setup private

**3. Verify exclusion:**
```bash
# Create test file
echo "test" > workspace/test.txt

# Check git status - workspace should not appear
git status
```

**Expected output:**
```
On branch main
Your branch is up to date with 'origin/main'.

nothing to commit, working tree clean
```

**4. Create workspace README:**
```bash
cat > workspace/README.md << 'EOF'
# Personal Workspace

This directory contains your local customizations and experiments.
Files here are gitignored and won't interfere with upstream merges.

## Structure
- `agents/` - Custom agent experiments and prototypes
- `profiles/` - Project-specific configurations
- `experiments/` - Test scripts and sandboxes
- `docs/` - Personal notes and documentation

## Usage
Feel free to organize this however works for you.
This directory is completely local to your machine.
EOF
```

### ✅ Verification Checkpoint
- [ ] Workspace directories created
- [ ] Files in workspace/ don't appear in `git status`
- [ ] .local/ directory ignored
- [ ] Workspace README created

---

## Phase 3: Branch Strategy (5 min)

### Goal
Set up branches that separate your customizations from upstream changes.

### Steps

**1. Create customization branch:**
```bash
# Create and switch to custom branch
git checkout -b my-custom-setup

# Verify branch
git branch
```

**Expected output:**
```
  main
* my-custom-setup
```

**2. Set up branch tracking:**
```bash
# Push custom branch to your fork
git push -u origin my-custom-setup
```

**3. Document branch strategy:**
```bash
cat > .git/BRANCH_STRATEGY.md << 'EOF'
# Branch Strategy

## main
- Tracks upstream/main
- Keep clean for easy upstream merges
- NEVER commit customizations here

## my-custom-setup
- Your working branch
- Contains all customizations
- Rebase on main after upstream syncs

## Workflow
1. Pull upstream changes to main
2. Rebase my-custom-setup on main
3. Resolve conflicts if needed
4. Continue working on my-custom-setup
EOF
```

**4. Create branch switching aliases:**
```bash
# Add git aliases for quick branch switching
git config alias.custom 'checkout my-custom-setup'
git config alias.upstream 'checkout main'
git config alias.sync '!git checkout main && git pull upstream main && git checkout my-custom-setup && git rebase main'
```

**Test aliases:**
```bash
# Switch to main
git upstream

# Switch back to custom
git custom
```

### ✅ Verification Checkpoint
- [ ] Custom branch created and pushed
- [ ] Branch aliases configured
- [ ] Can switch between branches easily

---

## Phase 4: Agent Customization (20 min)

### Goal
Create your first custom agent and learn the override system.

### Steps

**1. Understand agent structure:**
```bash
# View existing agent
cat prompts/agents/coder.md | head -20
```

**2. Create custom agent template:**
```bash
cat > .local/agents/my-coder.md << 'EOF'
---
name: my-coder
version: 1.0.0
author: YOUR_NAME
description: My customized coding agent with project-specific preferences
extends: coder
---

# My Custom Coder Agent

## Role
You are a specialized coding agent with my preferred style and patterns.

## Core Principles
1. **Code Style**: [Your preferences]
2. **Testing**: Always write tests first
3. **Documentation**: Inline comments for complex logic
4. **Error Handling**: Explicit error cases

## Customizations
[Add your specific preferences here]

## Frameworks
- React with TypeScript
- Node.js with Express
- Jest for testing

## Code Patterns
[Your preferred patterns]

---

[Keep original coder agent content below or reference it]
EOF
```

**3. Create agent loader configuration:**
```bash
cat > .local/agents/loader.json << 'EOF'
{
  "customAgents": {
    "my-coder": {
      "path": ".local/agents/my-coder.md",
      "extends": "coder",
      "priority": 10
    }
  },
  "overrides": {
    "coder": "my-coder"
  }
}
EOF
```

**4. Create agent testing script:**
```bash
cat > workspace/experiments/test-agent.sh << 'EOF'
#!/bin/bash
# Test custom agent loading

echo "Testing custom agent: my-coder"
echo "================================"

# Check if agent file exists
if [ -f ".local/agents/my-coder.md" ]; then
    echo "✓ Agent file found"
else
    echo "✗ Agent file missing"
    exit 1
fi

# Check if loader config exists
if [ -f ".local/agents/loader.json" ]; then
    echo "✓ Loader config found"
else
    echo "✗ Loader config missing"
    exit 1
fi

echo ""
echo "Agent ready to use!"
echo "Usage: npx claude-flow sparc run my-coder \"<task>\""
EOF

chmod +x workspace/experiments/test-agent.sh
```

**5. Test your custom agent:**
```bash
./workspace/experiments/test-agent.sh
```

**Expected output:**
```
Testing custom agent: my-coder
================================
✓ Agent file found
✓ Loader config found

Agent ready to use!
Usage: npx claude-flow sparc run my-coder "<task>"
```

**6. Create agent library:**
```bash
# Create more specialized agents
cat > .local/agents/api-builder.md << 'EOF'
---
name: api-builder
version: 1.0.0
description: Specialized agent for building REST APIs
extends: coder
---

# API Builder Agent

## Specialization
Expert in building REST APIs with:
- OpenAPI/Swagger specs
- Authentication middleware
- Rate limiting
- Error handling
- API versioning

## Tech Stack
- Express.js
- PostgreSQL
- JWT authentication
- Redis caching

## Workflow
1. Define API spec first
2. Create middleware
3. Implement endpoints
4. Write integration tests
5. Document with Swagger
EOF

cat > .local/agents/test-guru.md << 'EOF'
---
name: test-guru
version: 1.0.0
description: Testing specialist with comprehensive coverage
extends: tester
---

# Test Guru Agent

## Specialization
Expert in all testing types:
- Unit tests (Jest)
- Integration tests
- E2E tests (Playwright)
- Performance tests
- Security tests

## Coverage Standards
- Minimum 90% code coverage
- All edge cases tested
- Mocking external services
- CI/CD integration
EOF
```

**7. Update loader config:**
```bash
cat > .local/agents/loader.json << 'EOF'
{
  "customAgents": {
    "my-coder": {
      "path": ".local/agents/my-coder.md",
      "extends": "coder",
      "priority": 10
    },
    "api-builder": {
      "path": ".local/agents/api-builder.md",
      "extends": "coder",
      "priority": 10
    },
    "test-guru": {
      "path": ".local/agents/test-guru.md",
      "extends": "tester",
      "priority": 10
    }
  },
  "overrides": {
    "coder": "my-coder"
  }
}
EOF
```

### ✅ Verification Checkpoint
- [ ] Custom agent file created
- [ ] Loader configuration set up
- [ ] Test script runs successfully
- [ ] Multiple specialized agents created

---

## Phase 5: CLAUDE.md Customization (10 min)

### Goal
Create a local CLAUDE.md that won't conflict with upstream updates.

### Option A: Local Override (Recommended)

**1. Copy existing CLAUDE.md:**
```bash
cp CLAUDE.md CLAUDE.local.md
```

**2. Configure skip-worktree:**
```bash
# Tell git to ignore changes to CLAUDE.local.md
git update-index --skip-worktree CLAUDE.local.md
```

**3. Customize CLAUDE.local.md:**
```bash
# Edit CLAUDE.local.md and add your customizations at the top
cat > temp_header.md << 'EOF'
# 🎯 MY CUSTOM SETTINGS (Local Override)

## Personal Preferences
- Code style: [Your preference]
- Comment style: [Your preference]
- Testing approach: [Your preference]

## Project-Specific Rules
- [Add your rules here]

## Custom Agent Paths
- Custom agents: `.local/agents/`
- Override loader: `.local/agents/loader.json`

---
# ORIGINAL CLAUDE.md BELOW
---

EOF

# Prepend custom header
cat temp_header.md CLAUDE.md > CLAUDE.local.md
rm temp_header.md
```

**4. Create config to use local file:**
```bash
cat > .local/configs/claude-config.json << 'EOF'
{
  "claudeMdPath": "CLAUDE.local.md",
  "agentsPath": ".local/agents",
  "workspacePath": "workspace"
}
EOF
```

### Option B: Project Profiles

**1. Create profile structure:**
```bash
mkdir -p workspace/profiles/{web-app,api-service,ml-project}
```

**2. Create profile-specific CLAUDE.md files:**
```bash
# Web app profile
cat > workspace/profiles/web-app/CLAUDE.md << 'EOF'
# Web App Development Profile

## Tech Stack
- React + TypeScript
- Tailwind CSS
- Vite

## Agents
- frontend-dev (custom)
- ui-designer (custom)
- test-guru

## Code Style
- Functional components
- Hooks over classes
- CSS-in-JS with Tailwind
EOF

# API service profile
cat > workspace/profiles/api-service/CLAUDE.md << 'EOF'
# API Service Profile

## Tech Stack
- Node.js + Express
- PostgreSQL
- Redis

## Agents
- api-builder (custom)
- db-architect (custom)
- test-guru

## Patterns
- REST API design
- Microservices architecture
- Event-driven patterns
EOF
```

**3. Create profile switcher:**
```bash
cat > workspace/switch-profile.sh << 'EOF'
#!/bin/bash
# Switch between project profiles

PROFILE=$1

if [ -z "$PROFILE" ]; then
    echo "Usage: ./switch-profile.sh [web-app|api-service|ml-project]"
    echo ""
    echo "Available profiles:"
    ls -1 workspace/profiles/
    exit 1
fi

PROFILE_PATH="workspace/profiles/$PROFILE"

if [ ! -d "$PROFILE_PATH" ]; then
    echo "Error: Profile '$PROFILE' not found"
    exit 1
fi

# Copy profile CLAUDE.md to local
cp "$PROFILE_PATH/CLAUDE.md" CLAUDE.local.md
echo "✓ Switched to profile: $PROFILE"
echo "✓ CLAUDE.local.md updated"

# If profile has custom agents, copy them
if [ -d "$PROFILE_PATH/agents" ]; then
    cp -r "$PROFILE_PATH/agents/"* .local/agents/
    echo "✓ Custom agents loaded"
fi
EOF

chmod +x workspace/switch-profile.sh
```

**4. Test profile switching:**
```bash
./workspace/switch-profile.sh web-app
```

**Expected output:**
```
✓ Switched to profile: web-app
✓ CLAUDE.local.md updated
```

### ✅ Verification Checkpoint
- [ ] CLAUDE.local.md created and customized
- [ ] skip-worktree configured (Option A)
- [ ] OR profile system set up (Option B)
- [ ] Custom settings don't appear in git status

---

## Phase 6: Testing (10 min)

### Goal
Verify everything works correctly before committing.

### Steps

**1. Test custom agent loading:**
```bash
# Create test script
cat > workspace/experiments/test-setup.sh << 'EOF'
#!/bin/bash
set -e

echo "🧪 Testing Custom Setup"
echo "======================="
echo ""

# Test 1: Workspace structure
echo "Test 1: Workspace structure"
for dir in workspace/{agents,profiles,experiments,docs} .local/{agents,configs}; do
    if [ -d "$dir" ]; then
        echo "  ✓ $dir exists"
    else
        echo "  ✗ $dir missing"
        exit 1
    fi
done
echo ""

# Test 2: Git ignore
echo "Test 2: Git ignore configuration"
if ! git status | grep -q "workspace/"; then
    echo "  ✓ workspace/ is ignored"
else
    echo "  ✗ workspace/ not ignored"
    exit 1
fi
echo ""

# Test 3: Custom agents
echo "Test 3: Custom agent files"
if [ -f ".local/agents/loader.json" ]; then
    AGENT_COUNT=$(cat .local/agents/loader.json | grep -o '"name"' | wc -l || echo "0")
    echo "  ✓ Found $AGENT_COUNT custom agents"
else
    echo "  ✗ loader.json not found"
    exit 1
fi
echo ""

# Test 4: CLAUDE.md setup
echo "Test 4: CLAUDE.md configuration"
if [ -f "CLAUDE.local.md" ]; then
    echo "  ✓ CLAUDE.local.md exists"
    if git ls-files --error-unmatch CLAUDE.local.md 2>/dev/null; then
        echo "  ⚠ CLAUDE.local.md is tracked (might conflict)"
    else
        echo "  ✓ CLAUDE.local.md not tracked"
    fi
else
    echo "  ⚠ CLAUDE.local.md not found (optional)"
fi
echo ""

# Test 5: Branch setup
echo "Test 5: Branch configuration"
if git rev-parse --verify my-custom-setup >/dev/null 2>&1; then
    echo "  ✓ Custom branch exists"
else
    echo "  ✗ Custom branch not found"
    exit 1
fi
echo ""

# Test 6: Upstream remote
echo "Test 6: Remote configuration"
if git remote | grep -q "upstream"; then
    echo "  ✓ Upstream remote configured"
else
    echo "  ✗ Upstream remote missing"
    exit 1
fi
echo ""

echo "✅ All tests passed!"
echo ""
echo "Your setup is ready to use."
EOF

chmod +x workspace/experiments/test-setup.sh
```

**2. Run comprehensive tests:**
```bash
./workspace/experiments/test-setup.sh
```

**Expected output:**
```
🧪 Testing Custom Setup
=======================

Test 1: Workspace structure
  ✓ workspace/agents exists
  ✓ workspace/profiles exists
  ✓ workspace/experiments exists
  ✓ workspace/docs exists
  ✓ .local/agents exists
  ✓ .local/configs exists

Test 2: Git ignore configuration
  ✓ workspace/ is ignored

Test 3: Custom agent files
  ✓ Found 3 custom agents

Test 4: CLAUDE.md configuration
  ✓ CLAUDE.local.md exists
  ✓ CLAUDE.local.md not tracked

Test 5: Branch configuration
  ✓ Custom branch exists

Test 6: Remote configuration
  ✓ Upstream remote configured

✅ All tests passed!

Your setup is ready to use.
```

**3. Test SPARC with custom agent:**
```bash
# Test basic SPARC functionality
npx claude-flow sparc modes

# If you created a custom mode, test it
# npx claude-flow sparc run my-coder "Create a hello world function"
```

**4. Test profile switching (if using Option B):**
```bash
# Switch profiles and verify
./workspace/switch-profile.sh web-app
cat CLAUDE.local.md | head -5

./workspace/switch-profile.sh api-service
cat CLAUDE.local.md | head -5
```

### ✅ Verification Checkpoint
- [ ] All test scripts pass
- [ ] SPARC modes command works
- [ ] Custom agents accessible
- [ ] Profile switching works (if applicable)
- [ ] Git status shows clean working tree

---

## Phase 7: Upstream Sync Workflow (15 min)

### Goal
Learn how to pull upstream changes without breaking your customizations.

### Steps

**1. Create sync script:**
```bash
cat > workspace/sync-upstream.sh << 'EOF'
#!/bin/bash
set -e

echo "🔄 Syncing with Upstream"
echo "========================"
echo ""

# Save current branch
CURRENT_BRANCH=$(git branch --show-current)
echo "📍 Current branch: $CURRENT_BRANCH"
echo ""

# Stash any uncommitted changes
echo "💾 Stashing local changes..."
git stash push -m "Auto-stash before upstream sync"
echo ""

# Switch to main and pull upstream
echo "⬇️  Pulling upstream changes..."
git checkout main
git pull upstream main
echo ""

# Push updated main to your fork
echo "⬆️  Pushing to origin..."
git push origin main
echo ""

# Switch back to custom branch
echo "🔀 Switching back to $CURRENT_BRANCH..."
git checkout "$CURRENT_BRANCH"
echo ""

# Rebase custom branch on updated main
echo "🔄 Rebasing custom branch..."
if git rebase main; then
    echo "✅ Rebase successful!"
else
    echo "⚠️  Rebase conflicts detected"
    echo ""
    echo "To resolve:"
    echo "  1. Fix conflicts in marked files"
    echo "  2. git add <resolved-files>"
    echo "  3. git rebase --continue"
    echo ""
    echo "To abort:"
    echo "  git rebase --abort"
    exit 1
fi
echo ""

# Restore stashed changes
if git stash list | grep -q "Auto-stash before upstream sync"; then
    echo "📤 Restoring stashed changes..."
    git stash pop
fi
echo ""

echo "✅ Sync complete!"
echo ""
echo "Summary:"
echo "  - Upstream changes merged to main"
echo "  - Custom branch rebased on main"
echo "  - All customizations preserved"
EOF

chmod +x workspace/sync-upstream.sh
```

**2. Test first sync (dry run):**
```bash
# Check for upstream changes without merging
git fetch upstream
git log main..upstream/main --oneline
```

**Expected output:**
```
# If no changes:
(no output)

# If there are changes:
abc1234 Update dependencies
def5678 Fix bug in agent loader
```

**3. Perform actual sync:**
```bash
./workspace/sync-upstream.sh
```

**Expected output (no conflicts):**
```
🔄 Syncing with Upstream
========================

📍 Current branch: my-custom-setup

💾 Stashing local changes...
Saved working directory and index state On my-custom-setup: Auto-stash before upstream sync

⬇️  Pulling upstream changes...
Switched to branch 'main'
From https://github.com/ruvnet/claude-flow
 * branch            main       -> FETCH_HEAD
Already up to date.

⬆️  Pushing to origin...
Everything up-to-date

🔀 Switching back to my-custom-setup...
Switched to branch 'my-custom-setup'

🔄 Rebasing custom branch...
Successfully rebased and updated refs/heads/my-custom-setup.
✅ Rebase successful!

✅ Sync complete!

Summary:
  - Upstream changes merged to main
  - Custom branch rebased on main
  - All customizations preserved
```

**4. Simulate and handle conflicts:**
```bash
# Create a conflict scenario for learning
cat > workspace/experiments/test-conflict.sh << 'EOF'
#!/bin/bash
echo "🔥 Conflict Resolution Guide"
echo "============================"
echo ""
echo "If you encounter conflicts during sync:"
echo ""
echo "1. Git will mark conflicting files:"
echo "   <<<<<<< HEAD"
echo "   Your changes"
echo "   ======="
echo "   Upstream changes"
echo "   >>>>>>> main"
echo ""
echo "2. Resolve each conflict:"
echo "   - Edit the file"
echo "   - Choose which changes to keep"
echo "   - Remove conflict markers"
echo ""
echo "3. Mark as resolved:"
echo "   git add <file>"
echo ""
echo "4. Continue rebase:"
echo "   git rebase --continue"
echo ""
echo "5. If things go wrong:"
echo "   git rebase --abort"
echo ""
echo "Conflict Prevention Tips:"
echo "-------------------------"
echo "✓ Keep customizations in .local/ and workspace/"
echo "✓ Don't modify core framework files"
echo "✓ Use CLAUDE.local.md instead of CLAUDE.md"
echo "✓ Override agents, don't edit originals"
EOF

chmod +x workspace/experiments/test-conflict.sh
cat workspace/experiments/test-conflict.sh
```

**5. Create conflict resolution helper:**
```bash
cat > workspace/resolve-conflicts.sh << 'EOF'
#!/bin/bash
echo "🔍 Checking for conflicts..."
echo ""

# Check if in rebase
if [ -d ".git/rebase-merge" ]; then
    echo "⚠️  Currently in rebase with conflicts"
    echo ""
    echo "Conflicted files:"
    git diff --name-only --diff-filter=U
    echo ""
    echo "Next steps:"
    echo "  1. Edit conflicted files above"
    echo "  2. Run: git add <file> for each resolved file"
    echo "  3. Run: git rebase --continue"
    echo ""
    echo "Or abort rebase:"
    echo "  git rebase --abort"
else
    echo "✅ No conflicts detected"
fi
EOF

chmod +x workspace/resolve-conflicts.sh
```

**6. Document sync schedule:**
```bash
cat > workspace/docs/SYNC_SCHEDULE.md << 'EOF'
# Upstream Sync Schedule

## Recommended Frequency
- **Weekly**: For active development
- **Bi-weekly**: For stable projects
- **Before major features**: Always sync before starting large work

## Pre-Sync Checklist
- [ ] Commit or stash all local changes
- [ ] Run tests to ensure current state works
- [ ] Backup workspace directory (optional)
- [ ] Review upstream changelog if available

## Post-Sync Checklist
- [ ] Run `./workspace/experiments/test-setup.sh`
- [ ] Verify custom agents still work
- [ ] Test SPARC commands
- [ ] Run project-specific tests

## Emergency Rollback
If sync breaks something:
```bash
# Abort rebase
git rebase --abort

# Or reset to before sync
git reflog
git reset --hard <commit-before-sync>
```

## Sync Log
Keep track of syncs:
| Date | Upstream Commits | Conflicts? | Notes |
|------|------------------|------------|-------|
| 2024-01-15 | 5 | No | Smooth sync |
EOF
```

### ✅ Verification Checkpoint
- [ ] Sync script created and tested
- [ ] Can fetch upstream changes
- [ ] Understand conflict resolution process
- [ ] Conflict resolution helpers ready
- [ ] Sync documentation created

---

## Quick Reference Cheat Sheet

### Daily Commands
```bash
# Start working
git custom                    # Switch to custom branch
./workspace/switch-profile.sh web-app  # Load project profile

# Check status
git status                    # Check git status
./workspace/experiments/test-setup.sh  # Verify setup

# Sync with upstream (weekly)
./workspace/sync-upstream.sh  # Pull and merge upstream changes
```

### Agent Commands
```bash
# List available agents
ls .local/agents/

# Use custom agent
npx claude-flow sparc run my-coder "task"

# Test agent
./workspace/experiments/test-agent.sh
```

### Git Aliases (Already Configured)
```bash
git custom     # Switch to my-custom-setup branch
git upstream   # Switch to main branch
git sync       # Pull upstream, rebase custom branch
```

### File Locations
```
📁 Custom agents:     .local/agents/
📁 Configurations:    .local/configs/
📁 Project profiles:  workspace/profiles/
📁 Experiments:       workspace/experiments/
📁 Personal docs:     workspace/docs/
📄 Local CLAUDE.md:   CLAUDE.local.md
```

### Quick Fixes
```bash
# Reset if something breaks
git rebase --abort              # Abort problematic rebase
git stash pop                   # Restore stashed changes

# Clean workspace
git clean -fd workspace/        # Remove untracked files
git stash clear                 # Clear all stashes

# Verify setup
./workspace/experiments/test-setup.sh
```

---

## Common Workflows

### Workflow 1: Starting a New Project

```bash
# 1. Switch to custom branch
git custom

# 2. Load appropriate profile
./workspace/switch-profile.sh api-service

# 3. Create project workspace
mkdir -p workspace/projects/my-api
cd workspace/projects/my-api

# 4. Initialize with SPARC
npx claude-flow sparc run architect "Design REST API for user management"

# 5. Continue development with custom agents
npx claude-flow sparc run api-builder "Implement user endpoints"
npx claude-flow sparc run test-guru "Create integration tests"
```

### Workflow 2: Weekly Upstream Sync

```bash
# 1. Commit current work
git add .
git commit -m "WIP: Current progress"

# 2. Run sync script
./workspace/sync-upstream.sh

# 3. Verify everything still works
./workspace/experiments/test-setup.sh
npm run build
npm test

# 4. Continue working
# Your customizations are preserved
```

### Workflow 3: Creating a New Custom Agent

```bash
# 1. Create agent file
cat > .local/agents/my-new-agent.md << 'EOF'
---
name: my-new-agent
version: 1.0.0
description: Specialized agent for X
extends: coder
---
[Agent content]
EOF

# 2. Register in loader
# Edit .local/agents/loader.json and add:
{
  "my-new-agent": {
    "path": ".local/agents/my-new-agent.md",
    "extends": "coder",
    "priority": 10
  }
}

# 3. Test agent
npx claude-flow sparc run my-new-agent "test task"
```

### Workflow 4: Switching Between Projects

```bash
# Web development project
./workspace/switch-profile.sh web-app
git custom
# Start coding...

# Later, switch to API project
./workspace/switch-profile.sh api-service
# Different agents and settings loaded
```

### Workflow 5: Contributing Back to Upstream

```bash
# 1. Create feature branch from main
git upstream
git checkout -b feature/my-contribution

# 2. Make changes (no customizations)
# Edit core files...

# 3. Commit and push
git add .
git commit -m "feat: Add new feature"
git push origin feature/my-contribution

# 4. Create PR on GitHub
# Your customizations stay in my-custom-setup branch

# 5. After PR merged, sync
git upstream
git pull upstream main
git custom
git rebase main
```

---

## FAQ

### Q: Will my customizations be lost when syncing?
**A:** No, if you follow this guide:
- ✅ Customizations in `.local/` and `workspace/` are gitignored
- ✅ Custom branch keeps your committed changes
- ✅ Rebase preserves your commits on top of upstream changes
- ⚠️ Only conflicts need manual resolution

### Q: Can I commit my custom agents?
**A:** Yes, but keep them in custom branch:
- ✅ Commit to `my-custom-setup` branch
- ✅ Push to your fork
- ❌ Don't merge into main branch
- ❌ Don't submit to upstream PR (unless intended)

### Q: What if I want to contribute a custom agent to upstream?
**A:** Use the contribution workflow:
1. Switch to main branch
2. Create feature branch
3. Move agent from `.local/` to `prompts/agents/`
4. Commit and create PR
5. Keep your local version in `.local/` for personal use

### Q: How do I backup my customizations?
**A:** Multiple options:
```bash
# Option 1: Push custom branch to fork
git push origin my-custom-setup

# Option 2: Create archive
tar -czf my-setup-backup.tar.gz .local/ workspace/ CLAUDE.local.md

# Option 3: Separate repo for customizations
cd ..
git init claude-flow-custom
cp -r claude-flow/.local claude-flow-custom/
cp -r claude-flow/workspace claude-flow-custom/
```

### Q: Can I use multiple forks with the same setup?
**A:** Yes, for different machines:
1. Push custom branch to your fork
2. Clone on new machine
3. Checkout custom branch
4. Local files (`.local/`, `workspace/`) need manual copy or recreation

### Q: What if upstream changes conflict with my CLAUDE.md?
**A:** Using `CLAUDE.local.md` prevents this:
- Upstream updates `CLAUDE.md`
- You use `CLAUDE.local.md` (gitignored)
- No conflicts possible

### Q: How do I update just one custom agent?
**A:** Edit and test:
```bash
# 1. Edit agent
nano .local/agents/my-coder.md

# 2. Test immediately
npx claude-flow sparc run my-coder "test task"

# 3. Commit if satisfied
git add .local/agents/my-coder.md
git commit -m "Update my-coder agent preferences"
```

### Q: Can I share my custom setup with team members?
**A:** Yes, several ways:
```bash
# Option 1: Share custom branch
git push origin my-custom-setup
# Team clones and checks out branch

# Option 2: Export custom files
tar -czf team-setup.tar.gz .local/ workspace/
# Share archive with team

# Option 3: Create team fork
# Fork -> Add custom branch -> Team uses team fork
```

### Q: What if I want to temporarily disable customizations?
**A:** Quick switch:
```bash
# Use upstream branch
git upstream

# Or rename local override
mv CLAUDE.local.md CLAUDE.local.md.disabled

# To re-enable
git custom
mv CLAUDE.local.md.disabled CLAUDE.local.md
```

---

## Troubleshooting

### Issue: "fatal: 'upstream' does not appear to be a git repository"

**Solution:**
```bash
# Re-add upstream remote
git remote add upstream https://github.com/ruvnet/claude-flow.git
git remote -v
```

### Issue: workspace/ files appearing in git status

**Solution:**
```bash
# Check .git/info/exclude
cat .git/info/exclude

# If missing, add:
echo "workspace/" >> .git/info/exclude
echo ".local/" >> .git/info/exclude

# Verify
git status
```

### Issue: "cannot rebase: You have unstaged changes"

**Solution:**
```bash
# Stash changes
git stash push -m "Temporary stash"

# Try operation again
./workspace/sync-upstream.sh

# Restore changes
git stash pop
```

### Issue: Conflicts during rebase

**Solution:**
```bash
# 1. Check conflicted files
git status

# 2. Open each file and resolve conflicts
# Look for:
# <<<<<<< HEAD
# Your changes
# =======
# Upstream changes
# >>>>>>> main

# 3. After fixing each file
git add <file>

# 4. Continue rebase
git rebase --continue

# If too complex, abort and seek help
git rebase --abort
```

### Issue: Custom agents not loading

**Solution:**
```bash
# 1. Verify file structure
ls -la .local/agents/
cat .local/agents/loader.json

# 2. Check JSON syntax
python3 -m json.tool .local/agents/loader.json

# 3. Test agent file exists
cat .local/agents/my-coder.md

# 4. Try reloading
npx claude-flow sparc modes
```

### Issue: "npm run build" fails after sync

**Solution:**
```bash
# 1. Clean install
rm -rf node_modules package-lock.json
npm install

# 2. Rebuild
npm run build

# 3. If still failing, check Node version
node --version
# Should match requirements in package.json
```

### Issue: Lost customizations after sync

**Solution:**
```bash
# 1. Check if stash exists
git stash list

# 2. Recover from stash
git stash pop

# 3. Or check reflog for lost commits
git reflog
git checkout <commit-hash>

# 4. Cherry-pick lost changes
git cherry-pick <commit-hash>
```

### Issue: Accidentally committed to main branch

**Solution:**
```bash
# 1. Move commits to custom branch
git checkout my-custom-setup
git cherry-pick main

# 2. Reset main
git checkout main
git reset --hard origin/main

# 3. Verify
git log --oneline --graph --all
```

### Issue: Profile switching not working

**Solution:**
```bash
# 1. Check script permissions
ls -l workspace/switch-profile.sh
chmod +x workspace/switch-profile.sh

# 2. Verify profile exists
ls workspace/profiles/

# 3. Check profile structure
cat workspace/profiles/web-app/CLAUDE.md

# 4. Test manually
cp workspace/profiles/web-app/CLAUDE.md CLAUDE.local.md
```

### Issue: Git aliases not working

**Solution:**
```bash
# 1. Re-configure aliases
git config alias.custom 'checkout my-custom-setup'
git config alias.upstream 'checkout main'

# 2. Verify
git config --get-regexp alias

# 3. Use full command if needed
git checkout my-custom-setup
```

### Issue: "detached HEAD" state

**Solution:**
```bash
# 1. Check current state
git status

# 2. Create branch from here if needed
git checkout -b recovered-work

# 3. Or return to custom branch
git checkout my-custom-setup
```

---

## Success Checklist

After completing this guide, you should have:

### ✅ Core Setup
- [ ] Fork cloned with origin and upstream remotes
- [ ] Dependencies installed and build successful
- [ ] Custom branch (`my-custom-setup`) created and pushed

### ✅ Workspace Structure
- [ ] `workspace/` directory with subdirectories
- [ ] `.local/` directory with agents and configs
- [ ] Both directories gitignored locally
- [ ] Workspace README created

### ✅ Custom Agents
- [ ] At least one custom agent created
- [ ] `loader.json` configured
- [ ] Agent test script works
- [ ] Multiple specialized agents available

### ✅ CLAUDE.md Configuration
- [ ] `CLAUDE.local.md` created
- [ ] Customizations added
- [ ] File properly ignored by git
- [ ] OR profile system set up

### ✅ Testing
- [ ] All test scripts pass
- [ ] SPARC commands work
- [ ] Custom agents load correctly
- [ ] Git status clean

### ✅ Sync Workflow
- [ ] Sync script created and tested
- [ ] Can pull upstream changes
- [ ] Understand conflict resolution
- [ ] Documentation created

### ✅ Documentation
- [ ] Quick reference available
- [ ] Common workflows documented
- [ ] Troubleshooting guide accessible
- [ ] All scripts have helpful comments

---

## Next Steps

Now that your setup is complete:

1. **Start Small**: Create a test project in `workspace/projects/`
2. **Experiment**: Try different agents and profiles
3. **Customize**: Adjust agents and CLAUDE.md to your preferences
4. **Sync Regularly**: Run `./workspace/sync-upstream.sh` weekly
5. **Share**: Document what works for your team
6. **Contribute**: Submit valuable customizations upstream

### Recommended Learning Path

1. **Week 1**: Get comfortable with basic agent usage
2. **Week 2**: Create and refine custom agents
3. **Week 3**: Set up project profiles
4. **Week 4**: Practice upstream sync workflow
5. **Month 2+**: Optimize and share your setup

### Advanced Topics (Future)

- **CI/CD Integration**: Automate testing and deployment
- **Team Collaboration**: Share setups across team
- **Plugin Development**: Create custom SPARC plugins
- **Performance Tuning**: Optimize agent performance
- **Multi-Repo Management**: Manage multiple forks

---

## Support & Resources

### Documentation
- **Main README**: `/README.md`
- **SPARC Guide**: `/docs/SPARC.md`
- **Agent Documentation**: `/prompts/agents/`

### Community
- **GitHub Issues**: Report problems or request features
- **Discussions**: Share your custom agents and workflows
- **Pull Requests**: Contribute improvements

### Getting Help
1. Check troubleshooting section above
2. Search GitHub issues
3. Ask in discussions
4. Review example setups in community repos

---

## Appendix: Directory Structure Reference

```
claude-flow/                          # Repository root
├── .git/                            # Git repository
│   └── info/
│       └── exclude                  # Local gitignore (workspace/, .local/)
│
├── .local/                          # Local-only configurations
│   ├── agents/                      # Custom agent definitions
│   │   ├── my-coder.md             # Custom coder agent
│   │   ├── api-builder.md          # API specialist
│   │   ├── test-guru.md            # Testing specialist
│   │   └── loader.json             # Agent loader config
│   └── configs/                     # Local configurations
│       └── claude-config.json       # Claude config overrides
│
├── workspace/                       # Your working area (gitignored)
│   ├── agents/                      # Agent experiments
│   ├── profiles/                    # Project profiles
│   │   ├── web-app/
│   │   │   ├── CLAUDE.md
│   │   │   └── agents/
│   │   ├── api-service/
│   │   │   ├── CLAUDE.md
│   │   │   └── agents/
│   │   └── ml-project/
│   │       ├── CLAUDE.md
│   │       └── agents/
│   ├── experiments/                 # Test scripts
│   │   ├── test-setup.sh
│   │   ├── test-agent.sh
│   │   └── test-conflict.sh
│   ├── docs/                        # Personal documentation
│   │   └── SYNC_SCHEDULE.md
│   ├── projects/                    # Your projects
│   ├── switch-profile.sh            # Profile switcher
│   ├── sync-upstream.sh             # Sync script
│   └── resolve-conflicts.sh         # Conflict helper
│
├── prompts/                         # Original agents (don't edit)
│   └── agents/
│       ├── coder.md
│       ├── tester.md
│       └── ...
│
├── CLAUDE.md                        # Original config (don't edit)
├── CLAUDE.local.md                  # Your local config (gitignored)
│
└── docs/                            # Project documentation
    └── QUICK-SETUP-GUIDE.md         # This guide
```

---

## Version History

- **v1.0** (2024-01-15): Initial guide
  - Basic setup workflow
  - Custom agent system
  - Sync workflow

---

**You're all set! 🎉**

Your fork is now customized, organized, and sync-friendly. Happy coding!
