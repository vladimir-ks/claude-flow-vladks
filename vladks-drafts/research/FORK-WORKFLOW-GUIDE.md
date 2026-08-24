# Fork Workflow Guide: Managing Customizations with Upstream Compatibility

**Version:** 1.0.0
**Last Updated:** 2025-10-08
**Repository:** `vladimir-ks/claude-flow-vladks` (fork of `ruvnet/claude-flow`)

---

## Executive Summary

This guide establishes a comprehensive workflow for maintaining a heavily customized fork while preserving the ability to sync with upstream updates. The recommended approach uses a **hybrid strategy** combining:

1. **Branch hierarchy** (`main` → `custom` → `project/*`)
2. **Local-only files** via `.git/info/exclude` + `--skip-worktree`
3. **Configuration layering** for agent customization
4. **Strategic merge workflow** for upstream updates

**Key Benefits:**
- ✅ Sync upstream without losing customizations
- ✅ Per-project configurations and disabled agents
- ✅ Local-only experiments and notes never pushed
- ✅ Clean separation: custom code vs upstream code
- ✅ Easy testing of updates before integration

---

## Table of Contents

1. [Branch Strategy](#1-branch-strategy)
2. [Local-Only File Management](#2-local-only-file-management)
3. [Customization Layers](#3-customization-layers)
4. [Upstream Sync Strategy](#4-upstream-sync-strategy)
5. [Practical Examples](#5-practical-examples)
6. [Troubleshooting](#6-troubleshooting)
7. [Quick Reference](#7-quick-reference)

---

## 1. Branch Strategy

### 1.1 Branch Hierarchy

```
┌──────────────────────────────────────────────────────────────┐
│                        UPSTREAM                               │
│                 ruvnet/claude-flow (main)                     │
└───────────────────────────┬──────────────────────────────────┘
                            │ fetch/merge
┌───────────────────────────▼──────────────────────────────────┐
│                         MAIN                                  │
│              vladimir-ks/main (clean mirror)                  │
│              - No customizations                              │
│              - Fast-forward only from upstream                │
└───────────────────────────┬──────────────────────────────────┘
                            │ merge --no-ff
┌───────────────────────────▼──────────────────────────────────┐
│                        CUSTOM                                 │
│              vladimir-ks/custom (stable custom)               │
│              - Your agent customizations                      │
│              - Extended CLAUDE.md                             │
│              - Custom agents library                          │
└───────────────────────────┬──────────────────────────────────┘
                            │ branch/merge
        ┌───────────────────┼───────────────────┐
        │                   │                   │
┌───────▼────────┐  ┌───────▼────────┐  ┌──────▼──────┐
│  projects/A    │  │  projects/B    │  │ custom/feat │
│  - Disabled    │  │  - Special     │  │ - Testing   │
│    agents      │  │    configs     │  │   new agent │
│  - Custom      │  │  - Custom      │  │             │
│    CLAUDE.md   │  │    agents      │  │             │
└────────────────┘  └────────────────┘  └─────────────┘
```

### 1.2 Branch Purposes

| Branch | Purpose | Push to GitHub? | Merge Strategy |
|--------|---------|-----------------|----------------|
| `main` | Clean mirror of upstream | ✅ Yes | Fast-forward only |
| `custom` | Your stable customizations | ✅ Yes | Merge commits from main |
| `projects/*` | Project-specific configs | ❌ No (optional) | Branch from custom |
| `custom/*` | Feature experiments | ❌ No (local only) | Branch from custom |

### 1.3 Initial Setup

```bash
# Ensure upstream is configured
git remote add upstream git@github.com:ruvnet/claude-flow.git
git remote -v

# Create branch structure
git checkout main
git branch custom main
git checkout custom

# (Optional) Create project branches
git branch projects/project-a custom
git branch projects/project-b custom
```

### 1.4 Branch Workflow Rules

**MAIN Branch:**
- ✅ Always stays clean (no customizations)
- ✅ Only fast-forward merges from upstream
- ✅ Never commit custom changes here
- ✅ Used as testing ground for upstream updates

**CUSTOM Branch:**
- ✅ Your default working branch
- ✅ Contains all stable customizations
- ✅ Merge from main after testing upstream updates
- ✅ Push to GitHub for backup

**PROJECT/* Branches:**
- ✅ Per-project configurations
- ✅ Disabled agents via `.claude/agents.disabled.json`
- ✅ Project-specific CLAUDE.md overrides
- ❌ Optional: Don't push (keep local-only)

---

## 2. Local-Only File Management

### 2.1 Comparison: Local-Only Strategies

| Method | Pros | Cons | Use Case |
|--------|------|------|----------|
| **`.gitignore`** | Simple, shared with team | Affects everyone, pushed to GitHub | Standard: `node_modules/`, `*.log` |
| **`.git/info/exclude`** | Local-only, not shared | Manual per clone | Personal: `notes/`, experiments |
| **`--skip-worktree`** | Survives merges, explicit | Requires manual management | Config overrides: `.env.local` |
| **`--assume-unchanged`** | Performance hint | Breaks on conflicts | ❌ Not recommended |

**Recommendation:** Use **`.git/info/exclude` + `--skip-worktree`** for local-only files.

### 2.2 Setup Local-Only Files

#### A. Using `.git/info/exclude` (Preferred for Directories)

```bash
# Edit .git/info/exclude
cat >> .git/info/exclude <<'EOF'
# Local-only files (never tracked)
.research/
.trash/
.experiments/
notes/
scratch/
.local/
*.local.md
EOF

# Verify
git check-ignore -v .research/somefile.txt
# Output: .git/info/exclude:2:.research/    .research/somefile.txt
```

#### B. Using `--skip-worktree` (For Tracked Files)

```bash
# Mark file as "skip worktree" (for already-tracked files you want to customize)
git update-index --skip-worktree CLAUDE.md
git update-index --skip-worktree .claude/settings.local.json

# Now you can modify these files without Git tracking changes
echo "# My custom notes" >> CLAUDE.md
git status  # Won't show CLAUDE.md as modified

# List all skip-worktree files
git ls-files -v | grep '^S'

# To undo (before pulling upstream changes):
git update-index --no-skip-worktree CLAUDE.md
```

### 2.3 Recommended Local-Only Structure

```
claude-flow/
├── .trash/                    # Moved files (never pushed)
├── .research/                 # Research notes (never pushed)
├── .experiments/              # Test code (never pushed)
├── notes/                     # Personal notes (never pushed)
├── scratch/                   # Temporary work (never pushed)
├── .local/                    # Local configs (never pushed)
│   ├── agents/               # Local-only custom agents
│   ├── projects/             # Project configs
│   └── overrides/            # Config overrides
├── .claude/
│   ├── agents/               # Upstream agents (tracked)
│   ├── agents.custom/        # Your custom agents (pushed)
│   ├── agents.disabled.json  # Per-project disabled agents (local)
│   └── settings.local.json   # Local overrides (already in .gitignore)
└── CLAUDE.md                  # Main config (tracked, but use skip-worktree)
```

### 2.4 Setup Script

```bash
#!/bin/bash
# setup-local-files.sh - Run once per clone

# Add patterns to .git/info/exclude
cat >> .git/info/exclude <<'EOF'
# Personal workspace
.research/
.trash/
.experiments/
notes/
scratch/
.local/

# Local configs
*.local.md
*-local.json
*.private.*
EOF

# Create directories
mkdir -p .research .trash .experiments notes scratch .local/{agents,projects,overrides}

# Mark files as skip-worktree if you want to customize them locally
# git update-index --skip-worktree CLAUDE.md
# git update-index --skip-worktree .claude/settings.local.json

echo "✅ Local-only file structure configured"
```

---

## 3. Customization Layers

### 3.1 Configuration Layer Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Layer 4: Project Override                 │
│              .local/projects/project-a/config.json           │
│              (Highest priority, local-only)                  │
└──────────────────────────┬──────────────────────────────────┘
                           │ overrides
┌──────────────────────────▼──────────────────────────────────┐
│                    Layer 3: User Customization               │
│              .claude/agents.custom/*                         │
│              CLAUDE.md (custom branch)                       │
│              (Your stable customizations)                    │
└──────────────────────────┬──────────────────────────────────┘
                           │ extends
┌──────────────────────────▼──────────────────────────────────┐
│                    Layer 2: Repository Default               │
│              .claude/agents/*                                │
│              CLAUDE.md (main branch)                         │
│              (Upstream defaults)                             │
└──────────────────────────┬──────────────────────────────────┘
                           │ fallback
┌──────────────────────────▼──────────────────────────────────┐
│                    Layer 1: System Default                   │
│              Built-in agent templates                        │
│              (Hardcoded defaults)                            │
└─────────────────────────────────────────────────────────────┘
```

### 3.2 Agent Customization Strategies

#### A. Extending Existing Agents (Recommended)

**Directory Structure:**
```
.claude/
├── agents/               # Upstream (don't modify directly)
│   ├── core/
│   │   ├── coder.md
│   │   ├── reviewer.md
│   │   └── tester.md
│   └── ...
├── agents.custom/        # Your extensions (pushed to your fork)
│   ├── core/
│   │   ├── coder.extend.md      # Extends upstream coder
│   │   └── reviewer.extend.md
│   └── specialized/
│       ├── documentation-writer.md  # New agent
│       └── security-auditor.md
└── agents.disabled.json  # Per-project disabled agents (local-only)
```

**agents.custom/core/coder.extend.md:**
```markdown
---
extends: core/coder
priority: 10
---

# Extended Coder Agent

## Additional Instructions (appended to base agent)

### Code Style Preferences
- Use functional programming patterns
- Prefer composition over inheritance
- Always include JSDoc comments

### Project-Specific Rules
- Use Prettier with 2-space indentation
- Import order: stdlib → external → internal
- Max function length: 50 lines

## Overrides

### Temperature
temperature: 0.3  # Lower than default for more consistent code

### Max Tokens
max_tokens: 4000  # Longer responses for complex code
```

#### B. Creating New Agents

**agents.custom/specialized/documentation-writer.md:**
```markdown
---
name: documentation-writer
category: specialized
description: Technical documentation specialist
version: 1.0.0
---

# Documentation Writer Agent

You are a technical documentation specialist focused on creating clear, comprehensive documentation.

## Core Responsibilities

1. **API Documentation**: OpenAPI/Swagger specs
2. **Architecture Docs**: System design documents
3. **User Guides**: Step-by-step tutorials
4. **Code Comments**: Inline documentation
5. **README Files**: Project overview and setup

## Documentation Standards

- **Clarity**: Write for audience (technical vs. non-technical)
- **Completeness**: Cover all edge cases
- **Examples**: Include code samples
- **Structure**: Use consistent formatting
- **Diagrams**: Create visual aids (Mermaid, PlantUML)

## Output Format

### API Documentation
- Method, endpoint, parameters
- Request/response examples
- Error codes and handling
- Authentication requirements

### Architecture Docs
- C4 diagrams (Context, Container, Component)
- Data flow diagrams
- Sequence diagrams
- Deployment diagrams
```

### 3.3 Per-Project Agent Configuration

#### A. Disabling Agents Per Project

**Create `.claude/agents.disabled.json` (local-only):**
```json
{
  "version": "1.0.0",
  "project": "project-a",
  "disabled_agents": [
    "github-modes",
    "pr-manager",
    "release-manager",
    "ml-developer",
    "mobile-dev"
  ],
  "reason": {
    "github-modes": "Not using GitHub for this project",
    "ml-developer": "No ML components in this project"
  }
}
```

**Add to `.git/info/exclude`:**
```bash
echo ".claude/agents.disabled.json" >> .git/info/exclude
```

#### B. Project-Specific CLAUDE.md Override

**Create `.local/projects/project-a/CLAUDE.md.override`:**
```markdown
# Project A - Custom Configuration

## Project-Specific Rules
- Use Python 3.11+ syntax
- Follow PEP 8 style guide
- Use type hints for all functions
- Prefer pytest over unittest

## Disabled Features
- GitHub integration (using GitLab)
- Mobile development tools
- ML/AI features
```

**Usage:**
```bash
# Symlink or copy when working on project A
ln -sf .local/projects/project-a/CLAUDE.md.override CLAUDE.md.local

# Add to skip-worktree
git update-index --skip-worktree CLAUDE.md.local
```

### 3.4 Configuration Loader (Conceptual Implementation)

```javascript
// .claude/config-loader.js (conceptual)
const fs = require('fs');
const path = require('path');

function loadAgentConfig(agentName) {
  const layers = [
    // Layer 1: System default (built-in)
    getSystemDefault(agentName),

    // Layer 2: Repository default (upstream)
    loadMarkdown(`.claude/agents/${agentName}.md`),

    // Layer 3: User customization (your fork)
    loadMarkdown(`.claude/agents.custom/${agentName}.extend.md`),

    // Layer 4: Project override (local-only)
    loadJSON(`.local/projects/${getCurrentProject()}/agents/${agentName}.json`)
  ];

  return mergeConfigs(layers);
}

function isAgentDisabled(agentName) {
  const disabledConfig = '.claude/agents.disabled.json';
  if (!fs.existsSync(disabledConfig)) return false;

  const config = JSON.parse(fs.readFileSync(disabledConfig));
  return config.disabled_agents.includes(agentName);
}
```

---

## 4. Upstream Sync Strategy

### 4.1 Sync Workflow Overview

```
┌─────────────────────────────────────────────────────────────┐
│ Step 1: Fetch upstream                                       │
│ $ git fetch upstream main                                    │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│ Step 2: Test in main branch (clean)                         │
│ $ git checkout main                                          │
│ $ git merge --ff-only upstream/main                          │
│ $ npm install && npm test                                    │
└──────────────────────────┬──────────────────────────────────┘
                           │
                    ┌──────┴──────┐
                    │             │
           ┌────────▼───────┐ ┌──▼─────────┐
           │   Tests Pass   │ │ Tests Fail │
           └────────┬───────┘ └──┬─────────┘
                    │             │
                    │    ┌────────▼─────────────┐
                    │    │ Fix conflicts first  │
                    │    │ or wait for upstream │
                    │    │ to stabilize         │
                    │    └──────────────────────┘
                    │
┌───────────────────▼──────────────────────────────────────────┐
│ Step 3: Merge into custom branch                             │
│ $ git checkout custom                                         │
│ $ git merge main --no-ff                                      │
│ (Resolve conflicts, prefer your customizations)              │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│ Step 4: Test customizations                                  │
│ $ npm test                                                    │
│ $ npx claude-flow sparc modes  # Verify agents               │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│ Step 5: Push updates                                         │
│ $ git push origin main                                       │
│ $ git push origin custom                                     │
└─────────────────────────────────────────────────────────────┘
```

### 4.2 Merge Strategy: Custom vs Upstream

#### A. Conflict Resolution Rules

| File Type | Strategy | Reasoning |
|-----------|----------|-----------|
| **Core code** (`src/`) | Accept upstream | Preserve upstream functionality |
| **Your agents** (`.claude/agents.custom/`) | Keep yours | Your customizations |
| **CLAUDE.md** | Manual merge | Combine both |
| **package.json** | Accept upstream, re-add custom | Preserve dependencies |
| **Tests** | Accept upstream | Ensure compatibility |
| **Config files** | Manual merge | Depends on changes |

#### B. Detailed Merge Process

```bash
# Step 1: Stash local-only work
git stash push -m "Local experiments before upstream sync"

# Step 2: Fetch and merge upstream into main
git checkout main
git fetch upstream main
git merge --ff-only upstream/main  # Should succeed (no conflicts)

# Step 3: Test upstream changes
npm install
npm run build
npm test
npx claude-flow sparc modes

# Step 4: Create a backup of custom branch
git branch custom-backup-$(date +%Y%m%d) custom

# Step 5: Merge main into custom
git checkout custom
git merge main --no-ff -m "Merge upstream updates from main"

# Step 6: Resolve conflicts (if any)
# Use merge tool or manual resolution
git status  # See conflicted files

# For CLAUDE.md conflicts:
# - Keep your custom sections
# - Add new upstream sections
# - Merge overlapping sections manually

# Step 7: Verify merge
npm install
npm test
npx claude-flow sparc modes

# Step 8: Push updates
git push origin main
git push origin custom
```

### 4.3 Handling CLAUDE.md Conflicts

**Conflict Example:**
```markdown
<<<<<<< HEAD (custom)
# My Custom Configuration
- Custom agent: documentation-writer
- Disabled: github-modes, mobile-dev

## Project-Specific Rules
- Use TypeScript strict mode
=======
# Updated Configuration (v2.6.0)
- New agent: performance-analyzer
- Enhanced: coder agent with AI assistance

## New Features
- Neural training support
>>>>>>> main (upstream)
```

**Resolution Strategy:**
```markdown
# My Custom Configuration (merged with v2.6.0)

## Upstream Updates (v2.6.0)
- New agent: performance-analyzer
- Enhanced: coder agent with AI assistance
- Neural training support

## My Customizations
- Custom agent: documentation-writer
- Disabled agents: github-modes, mobile-dev

## Project-Specific Rules
- Use TypeScript strict mode

## New Features
- Neural training support (from upstream)
- Documentation automation (custom)
```

### 4.4 Automation Script

**scripts/sync-upstream.sh:**
```bash
#!/bin/bash
set -e

echo "🔄 Syncing with upstream ruvnet/claude-flow..."

# Stash uncommitted changes
git stash push -m "Pre-sync stash $(date +%Y%m%d-%H%M%S)"

# Fetch upstream
echo "📡 Fetching upstream..."
git fetch upstream main

# Switch to main and fast-forward
echo "⚡ Updating main branch..."
git checkout main
git merge --ff-only upstream/main

# Test upstream changes
echo "🧪 Testing upstream changes..."
npm install
npm run build
npm test

# Create backup of custom
BACKUP_BRANCH="custom-backup-$(date +%Y%m%d-%H%M%S)"
echo "💾 Creating backup: $BACKUP_BRANCH"
git branch "$BACKUP_BRANCH" custom

# Merge into custom
echo "🔀 Merging into custom branch..."
git checkout custom
if git merge main --no-ff -m "Merge upstream $(date +%Y%m%d)"; then
  echo "✅ Merge successful!"

  # Test customizations
  echo "🧪 Testing customizations..."
  npm test

  echo "✅ Sync complete!"
  echo "📤 Push with: git push origin main custom"
else
  echo "⚠️  Merge conflicts detected!"
  echo "📝 Resolve conflicts, then run:"
  echo "   git add ."
  echo "   git commit"
  echo "   git push origin main custom"
fi
```

---

## 5. Practical Examples

### 5.1 Example 1: Customize the 'coder' Agent for Project A

**Scenario:** You want the coder agent to use specific code style for Project A.

**Solution:**

```bash
# 1. Create project-specific config
mkdir -p .local/projects/project-a/agents
cat > .local/projects/project-a/agents/coder.json <<'EOF'
{
  "extends": "core/coder",
  "overrides": {
    "style": {
      "indentation": 2,
      "quotes": "single",
      "semicolons": false,
      "max_line_length": 100
    },
    "patterns": {
      "prefer": ["functional", "composition"],
      "avoid": ["classes", "inheritance"]
    },
    "frameworks": {
      "primary": "React",
      "testing": "Jest"
    }
  }
}
EOF

# 2. Create loader script
cat > .local/load-project.sh <<'EOF'
#!/bin/bash
PROJECT=$1
if [ -z "$PROJECT" ]; then
  echo "Usage: ./load-project.sh <project-name>"
  exit 1
fi

# Symlink project config
ln -sf .local/projects/$PROJECT/agents/coder.json .claude/agents.custom/core/coder.override.json
echo "✅ Loaded project: $PROJECT"
EOF

chmod +x .local/load-project.sh

# 3. Load project configuration
./.local/load-project.sh project-a

# 4. Add to .git/info/exclude
echo ".claude/agents.custom/core/coder.override.json" >> .git/info/exclude
```

**Alternative: Branch-based approach**

```bash
# Create project branch
git checkout custom
git branch projects/project-a
git checkout projects/project-a

# Modify agent directly
cat >> .claude/agents.custom/core/coder.extend.md <<'EOF'

## Project A Customizations
- Use single quotes
- No semicolons
- 2-space indentation
- Functional programming style
EOF

# Commit to project branch (local only, not pushed)
git add .claude/agents.custom/core/coder.extend.md
git commit -m "Project A: Customize coder agent"

# Work in this branch for Project A
# Switch back to custom branch for other projects
```

### 5.2 Example 2: Add New 'documentation-writer' Agent

**Scenario:** Create a custom agent for documentation tasks.

**Solution:**

```bash
# 1. Create agent directory
mkdir -p .claude/agents.custom/specialized

# 2. Create agent file
cat > .claude/agents.custom/specialized/documentation-writer.md <<'EOF'
---
name: documentation-writer
category: specialized
description: Technical documentation specialist
version: 1.0.0
author: Vladimir K.S.
---

# Documentation Writer Agent

You are a technical documentation specialist focused on creating clear, comprehensive documentation.

## Core Responsibilities

1. **API Documentation**: OpenAPI/Swagger specifications
2. **Architecture Documents**: System design and C4 diagrams
3. **User Guides**: Step-by-step tutorials with examples
4. **Code Documentation**: Inline comments and JSDoc
5. **README Files**: Project overview and quick start

## Documentation Standards

### Clarity
- Write for your audience (adjust technical depth)
- Use active voice
- Define acronyms on first use

### Completeness
- Cover all public APIs
- Document edge cases and error handling
- Include prerequisites and assumptions

### Examples
- Provide working code samples
- Show both simple and complex use cases
- Include expected output

### Structure
- Use consistent heading hierarchy
- Add table of contents for long docs
- Include "Quick Start" section

### Visual Aids
- Create diagrams with Mermaid or PlantUML
- Use tables for comparisons
- Add screenshots for UI documentation

## Output Formats

### API Documentation Template
\`\`\`markdown
# API: [Endpoint Name]

## Overview
Brief description of what this endpoint does.

## Endpoint
\`METHOD /path/to/endpoint\`

## Parameters
| Name | Type | Required | Description |
|------|------|----------|-------------|
| id | string | Yes | Resource identifier |

## Request Example
\`\`\`json
{
  "id": "123",
  "action": "update"
}
\`\`\`

## Response Example
\`\`\`json
{
  "status": "success",
  "data": { ... }
}
\`\`\`

## Error Codes
- 400: Invalid parameters
- 404: Resource not found
\`\`\`

### Architecture Document Template
\`\`\`markdown
# System Architecture: [Component Name]

## Context Diagram (C4 Level 1)
\`\`\`mermaid
graph TB
  User --> System
  System --> Database
\`\`\`

## Components
- **Component A**: Handles authentication
- **Component B**: Manages data persistence

## Data Flow
1. User sends request
2. System validates
3. Database stores
\`\`\`
EOF

# 3. Test the agent
npx claude-flow agent list | grep documentation-writer

# 4. Commit to custom branch
git add .claude/agents.custom/specialized/documentation-writer.md
git commit -m "Add documentation-writer custom agent"

# 5. Push to your fork
git push origin custom
```

### 5.3 Example 3: Different CLAUDE.md Per Project

**Scenario:** Project A needs different configuration than Project B.

**Solution:**

```bash
# 1. Create project configs
mkdir -p .local/projects/{project-a,project-b}

# 2. Project A config (Python focus)
cat > .local/projects/project-a/CLAUDE.md <<'EOF'
# CLAUDE.md - Project A (Python API)

## Project Context
- Language: Python 3.11+
- Framework: FastAPI
- Database: PostgreSQL
- Testing: pytest

## Code Style
- Follow PEP 8
- Use type hints
- Max line length: 100
- Use Black formatter

## Disabled Agents
- mobile-dev
- ml-developer
- github-modes

## Custom Instructions
- Always include docstrings
- Use async/await for I/O
- Prefer dependency injection
EOF

# 3. Project B config (React focus)
cat > .local/projects/project-b/CLAUDE.md <<'EOF'
# CLAUDE.md - Project B (React UI)

## Project Context
- Language: TypeScript
- Framework: React 18 + Next.js
- Styling: Tailwind CSS
- Testing: Jest + React Testing Library

## Code Style
- Use functional components
- Prefer hooks over classes
- 2-space indentation
- Single quotes

## Disabled Agents
- backend-dev
- cicd-engineer

## Custom Instructions
- Use React 18 features (Suspense, etc.)
- Optimize for performance
- Accessibility first (WCAG 2.1 AA)
EOF

# 4. Create switcher script
cat > .local/switch-project.sh <<'EOF'
#!/bin/bash
PROJECT=$1
if [ -z "$PROJECT" ]; then
  echo "Usage: ./switch-project.sh <project-name>"
  echo "Available: project-a, project-b"
  exit 1
fi

CONFIG_DIR=".local/projects/$PROJECT"
if [ ! -d "$CONFIG_DIR" ]; then
  echo "❌ Project not found: $PROJECT"
  exit 1
fi

# Remove previous skip-worktree
git update-index --no-skip-worktree CLAUDE.md 2>/dev/null || true

# Copy project config
cp "$CONFIG_DIR/CLAUDE.md" CLAUDE.md

# Mark as skip-worktree
git update-index --skip-worktree CLAUDE.md

# Copy disabled agents config if exists
if [ -f "$CONFIG_DIR/agents.disabled.json" ]; then
  cp "$CONFIG_DIR/agents.disabled.json" .claude/agents.disabled.json
fi

echo "✅ Switched to project: $PROJECT"
echo "📝 CLAUDE.md updated (skip-worktree enabled)"
EOF

chmod +x .local/switch-project.sh

# 5. Use it
./.local/switch-project.sh project-a
# Work on project A...

./.local/switch-project.sh project-b
# Work on project B...
```

### 5.4 Example 4: Upstream Releases v2.6.0 - How to Update

**Scenario:** Upstream released v2.6.0 with new features and bug fixes.

**Solution:**

```bash
# 1. Check current state
git status  # Ensure clean working tree
git branch  # Confirm you're on custom branch

# 2. Fetch upstream
git fetch upstream main
git fetch --tags upstream  # Get version tags

# 3. View changes
git log --oneline custom..upstream/main  # See what's new
git diff custom upstream/main -- CHANGELOG.md  # Read changelog

# 4. Switch to main and update
git checkout main
git merge --ff-only upstream/main
git tag v2.6.0-upstream  # Tag for reference

# 5. Review changes
git log --oneline HEAD~10..HEAD  # Recent commits
git diff HEAD~10..HEAD -- src/  # Code changes
git diff HEAD~10..HEAD -- .claude/agents/  # Agent changes

# 6. Test upstream version
npm install  # Update dependencies
npm run build
npm test
npx claude-flow sparc modes  # Test CLI

# 7. If tests pass, merge into custom
git checkout custom
git merge main --no-ff -m "Merge upstream v2.6.0"

# 8. Resolve conflicts (example for CLAUDE.md)
# Edit CLAUDE.md manually if conflicts
git add CLAUDE.md
git commit  # If conflicts were resolved

# 9. Test your customizations
npm test
npx claude-flow agent list  # Verify custom agents still work

# 10. Document changes
cat >> .local/UPSTREAM-UPDATES.md <<EOF
## v2.6.0 - $(date +%Y-%m-%d)

### Upstream Changes
- New performance-analyzer agent
- Enhanced neural training
- Bug fixes in swarm coordination

### Conflicts Resolved
- CLAUDE.md: Merged new upstream sections with custom config
- package.json: Added new dependencies

### Testing
- ✅ All tests pass
- ✅ Custom agents working
- ✅ CLI commands functional

### Action Items
- [ ] Review new performance-analyzer agent
- [ ] Test neural training features
- [ ] Update project-specific configs if needed
EOF

# 11. Push updates
git push origin main
git push origin custom

# 12. Restore local experiments
git stash pop  # If you stashed earlier
```

**Rollback if Issues Found:**

```bash
# If you encounter issues after merge
git checkout custom
git reset --hard custom-backup-20251008  # Use backup branch
git push origin custom --force-with-lease  # Careful!

# Or create a revert commit
git revert -m 1 HEAD  # Revert merge commit
```

---

## 6. Troubleshooting

### 6.1 Common Issues

#### Issue 1: Merge Conflicts in CLAUDE.md

**Symptoms:**
```bash
$ git merge main
Auto-merging CLAUDE.md
CONFLICT (content): Merge conflict in CLAUDE.md
```

**Solution:**
```bash
# 1. Open CLAUDE.md in editor
# 2. Resolve conflicts (keep both sections, reorganize)
# 3. Test the merged config
npx claude-flow sparc modes

# 4. Commit resolution
git add CLAUDE.md
git commit -m "Resolve CLAUDE.md merge conflict (upstream v2.6.0)"
```

#### Issue 2: Upstream Changes Break Custom Agents

**Symptoms:**
```bash
$ npx claude-flow agent list
Error: Agent 'documentation-writer' failed to load
```

**Solution:**
```bash
# 1. Check what changed in agent loader
git diff main~10..main -- src/agents/

# 2. Update custom agent format
# Edit .claude/agents.custom/specialized/documentation-writer.md
# Match new format/schema

# 3. Test individual agent
npx claude-flow agent test documentation-writer

# 4. Report issue if upstream broke compatibility
gh issue create --title "Breaking change in agent loader v2.6.0"
```

#### Issue 3: Skip-Worktree File Has Upstream Changes

**Symptoms:**
```bash
$ git merge main
error: Your local changes to the following files would be overwritten by merge:
        CLAUDE.md
```

**Solution:**
```bash
# 1. Stash your version
cp CLAUDE.md CLAUDE.md.backup

# 2. Remove skip-worktree
git update-index --no-skip-worktree CLAUDE.md

# 3. Merge upstream
git checkout --theirs CLAUDE.md  # Accept upstream version
git merge main

# 4. Manually merge your changes
# Compare CLAUDE.md and CLAUDE.md.backup
# Merge sections manually

# 5. Re-enable skip-worktree
git update-index --skip-worktree CLAUDE.md
```

#### Issue 4: Accidentally Pushed Local-Only Files

**Symptoms:**
```bash
# .research/ or .experiments/ appears in GitHub
```

**Solution:**
```bash
# 1. Remove from Git history (if just pushed)
git rm -r --cached .research/
git commit -m "Remove local-only files from tracking"
git push origin custom

# 2. Ensure .git/info/exclude is correct
cat >> .git/info/exclude <<'EOF'
.research/
.experiments/
notes/
EOF

# 3. For sensitive data, use git-filter-repo
# pip install git-filter-repo
git filter-repo --path .research/ --invert-paths
git push origin custom --force-with-lease  # CAREFUL!
```

### 6.2 Debugging Checklist

```bash
# Check branch status
git branch -vv

# Check remote configuration
git remote -v

# Check skip-worktree files
git ls-files -v | grep '^S'

# Check ignored files
git check-ignore -v <file>

# Check for conflicts
git diff --name-only --diff-filter=U

# Verify agent loading
npx claude-flow agent list --verbose

# Check configuration layers
npx claude-flow config show --all-layers
```

---

## 7. Quick Reference

### 7.1 Essential Commands

```bash
# Branch management
git checkout main              # Switch to clean upstream mirror
git checkout custom            # Switch to customized branch
git branch projects/new-proj   # Create project branch

# Upstream sync
git fetch upstream main                    # Fetch updates
git merge --ff-only upstream/main          # Update main (fast-forward)
git merge main --no-ff                     # Merge main into custom

# Local-only files
git update-index --skip-worktree <file>    # Hide changes from Git
git update-index --no-skip-worktree <file> # Undo skip-worktree
git ls-files -v | grep '^S'                # List skip-worktree files

# Configuration
.local/switch-project.sh project-a         # Switch project config
.local/load-project.sh project-a           # Load project settings

# Testing
npm test                                   # Run tests
npx claude-flow sparc modes                # List available modes
npx claude-flow agent list                 # List agents
```

### 7.2 File Organization Summary

```
✅ TRACKED (pushed to GitHub):
  - src/                          # Core code (upstream)
  - .claude/agents/               # Upstream agents
  - .claude/agents.custom/        # Your custom agents
  - CLAUDE.md                     # Main config (custom branch)
  - package.json                  # Dependencies

❌ NEVER TRACKED (.git/info/exclude):
  - .research/                    # Research notes
  - .trash/                       # Deleted files
  - .experiments/                 # Test code
  - notes/                        # Personal notes
  - .local/                       # Local configs

🔒 TRACKED BUT SKIP-WORKTREE (customizable locally):
  - CLAUDE.md                     # Per-project override
  - .claude/agents.disabled.json  # Per-project disabled agents
```

### 7.3 Branch Strategy Summary

| Branch | Purpose | Push? | Merge From | Merge To |
|--------|---------|-------|------------|----------|
| `main` | Clean upstream mirror | ✅ Yes | `upstream/main` (fast-forward) | → `custom` |
| `custom` | Stable customizations | ✅ Yes | `main` (merge commit) | → `projects/*` |
| `projects/A` | Project-specific | ❌ No | `custom` | (local only) |
| `custom/feature` | Experiments | ❌ No | `custom` | → `custom` (if successful) |

### 7.4 Conflict Resolution Priority

| File Type | Strategy | Reason |
|-----------|----------|--------|
| `src/**/*.js` | ⬆️ Upstream | Core functionality |
| `CLAUDE.md` | ⚖️ Manual | Merge both |
| `.claude/agents/**` | ⬆️ Upstream | Base agents |
| `.claude/agents.custom/**` | ⬇️ Yours | Your code |
| `package.json` | ⬆️ Upstream + re-add custom deps | Dependencies |
| `tests/**` | ⬆️ Upstream | Compatibility |
| `.github/**` | ⬆️ Upstream | CI/CD |

---

## Appendix A: Visual Diagrams

### A.1 Complete Workflow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    UPSTREAM (ruvnet/claude-flow)                 │
│                          main branch                             │
└────────────────────────────┬────────────────────────────────────┘
                             │ git fetch upstream
                             │ git merge --ff-only
┌────────────────────────────▼────────────────────────────────────┐
│                    YOUR FORK: main branch                        │
│                    (vladimir-ks/claude-flow)                     │
│                    - Clean mirror of upstream                    │
│                    - No customizations                           │
│                    - Test ground for updates                     │
└────────────────────────────┬────────────────────────────────────┘
                             │ git merge --no-ff
                             │ (after testing)
┌────────────────────────────▼────────────────────────────────────┐
│                    YOUR FORK: custom branch                      │
│                    (Default working branch)                      │
│                                                                   │
│  ✅ Your stable customizations:                                 │
│     - .claude/agents.custom/                                     │
│     - Modified CLAUDE.md                                         │
│     - Custom agents                                              │
│                                                                   │
│  ❌ Local-only (never tracked):                                 │
│     - .research/, .trash/, notes/                               │
│     - .local/ (configs, overrides)                              │
│     - .experiments/                                              │
└────────────┬───────────────────────┬────────────────────────────┘
             │                       │
             │ branch                │ branch
             │                       │
     ┌───────▼──────┐        ┌──────▼────────┐
     │ projects/A   │        │ custom/feat-x │
     │ (local only) │        │ (experiment)  │
     │              │        │               │
     │ - Custom     │        │ - Test new    │
     │   CLAUDE.md  │        │   agent       │
     │ - Disabled   │        │ - Prototype   │
     │   agents     │        │   features    │
     └──────────────┘        └───────────────┘
```

### A.2 Configuration Loading Flow

```
Request: Load agent "coder"
            │
            ▼
┌───────────────────────────┐
│ 1. Check if disabled      │◄──── .claude/agents.disabled.json
│    (per-project)          │      (local-only)
└─────────────┬─────────────┘
              │ not disabled
              ▼
┌───────────────────────────┐
│ 2. Load base agent        │◄──── .claude/agents/core/coder.md
│    (upstream)             │      (tracked, upstream)
└─────────────┬─────────────┘
              │
              ▼
┌───────────────────────────┐
│ 3. Load custom extension  │◄──── .claude/agents.custom/core/coder.extend.md
│    (if exists)            │      (tracked, your fork)
└─────────────┬─────────────┘
              │
              ▼
┌───────────────────────────┐
│ 4. Load project override  │◄──── .local/projects/A/agents/coder.json
│    (if exists)            │      (local-only)
└─────────────┬─────────────┘
              │
              ▼
┌───────────────────────────┐
│ 5. Merge all layers       │
│    (priority: 4 > 3 > 2)  │
└─────────────┬─────────────┘
              │
              ▼
       Final Agent Config
```

---

## Appendix B: Setup Checklist

### Initial Setup (One-Time)

- [ ] Verify remotes: `git remote -v`
  - [ ] `origin` points to your fork
  - [ ] `upstream` points to ruvnet/claude-flow

- [ ] Create branch structure:
  - [ ] `git branch custom main`
  - [ ] `git checkout custom`

- [ ] Setup local-only files:
  - [ ] Create `.git/info/exclude` with patterns
  - [ ] Create directories: `.research/`, `.trash/`, `.experiments/`, `notes/`, `.local/`
  - [ ] Run: `mkdir -p .local/{agents,projects,overrides}`

- [ ] Setup custom agents:
  - [ ] Create: `.claude/agents.custom/`
  - [ ] Add custom agents or extensions

- [ ] Test setup:
  - [ ] `npm install`
  - [ ] `npm test`
  - [ ] `npx claude-flow sparc modes`

### Per-Project Setup

- [ ] Create project directory:
  - [ ] `mkdir -p .local/projects/<project-name>`

- [ ] Create project config:
  - [ ] `.local/projects/<project-name>/CLAUDE.md`
  - [ ] `.local/projects/<project-name>/agents.disabled.json`

- [ ] Switch to project:
  - [ ] Run: `.local/switch-project.sh <project-name>`

- [ ] (Optional) Create project branch:
  - [ ] `git branch projects/<project-name> custom`
  - [ ] `git checkout projects/<project-name>`

### Before Upstream Sync

- [ ] Clean working tree:
  - [ ] `git status` (should be clean)
  - [ ] Stash experiments: `git stash push -m "Before sync"`

- [ ] Create backup:
  - [ ] `git branch custom-backup-$(date +%Y%m%d) custom`

- [ ] Fetch upstream:
  - [ ] `git fetch upstream main`
  - [ ] Review: `git log --oneline custom..upstream/main`

---

## Appendix C: Advanced Scenarios

### C.1 Contributing Back to Upstream

If you create a useful agent that could benefit the community:

```bash
# 1. Create a clean feature branch from upstream
git fetch upstream main
git checkout -b feature/new-agent upstream/main

# 2. Copy your agent (without project-specific customizations)
cp .claude/agents.custom/specialized/documentation-writer.md \
   .claude/agents/specialized/documentation-writer.md

# 3. Clean up for community use
# - Remove personal preferences
# - Add comprehensive documentation
# - Add examples

# 4. Commit and push to your fork
git add .claude/agents/specialized/documentation-writer.md
git commit -m "Add documentation-writer agent"
git push origin feature/new-agent

# 5. Create pull request to upstream
gh pr create \
  --base ruvnet/claude-flow:main \
  --head vladimir-ks/claude-flow:feature/new-agent \
  --title "Add documentation-writer agent" \
  --body "Community contribution: specialized agent for technical documentation"
```

### C.2 Managing Multiple Forks

If you maintain forks for different teams/clients:

```bash
# Add multiple remotes
git remote add client-a git@github.com:client-a/claude-flow-fork.git
git remote add client-b git@github.com:client-b/claude-flow-fork.git

# Push custom branch to different forks
git push client-a custom:main
git push client-b custom:client-b-custom

# Pull client-specific changes
git fetch client-a main
git merge client-a/main --no-ff -m "Merge Client A customizations"
```

### C.3 Automated Testing Before Merge

Create pre-merge test script:

```bash
# scripts/test-merge.sh
#!/bin/bash
set -e

UPSTREAM_BRANCH=${1:-upstream/main}

echo "🧪 Testing merge with $UPSTREAM_BRANCH..."

# Create temporary merge branch
git checkout custom
git checkout -b test-merge-$(date +%Y%m%d-%H%M%S)

# Merge upstream
git merge $UPSTREAM_BRANCH --no-commit --no-ff

# Run tests
npm install
npm run build
npm test
npx claude-flow sparc modes

# If all tests pass
echo "✅ Merge test successful!"
echo "📝 To apply: git checkout custom && git merge $UPSTREAM_BRANCH"

# Clean up
git merge --abort
git checkout custom
git branch -D test-merge-*
```

---

## Support & Resources

- **Claude-Flow Docs**: https://github.com/ruvnet/claude-flow
- **Your Fork**: https://github.com/vladimir-ks/claude-flow-vladks
- **This Guide**: `/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/docs/FORK-WORKFLOW-GUIDE.md`

**Maintained by:** Vladimir K.S.
**Last Updated:** 2025-10-08
**Version:** 1.0.0

---

**Remember:**
- ✅ `main` = clean upstream mirror (fast-forward only)
- ✅ `custom` = your stable customizations (merge from main)
- ✅ `.local/` = never tracked, always local-only
- ✅ Test upstream changes in `main` before merging to `custom`
- ✅ Use `--skip-worktree` for per-project customizations
