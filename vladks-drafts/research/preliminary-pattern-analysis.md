# Preliminary Pattern Analysis - Phase 2 Preparation

**Status**: 🔄 In Progress (Pre-Phase 2)
**Created**: 2025-10-09
**Agent**: Pattern Discovery & Synthesis Analyst
**Phase**: Phase 2 Preparation (waiting for Phase 1 completion)
**Source**: Analysis of existing research documents

---

## Purpose

This document extracts preliminary patterns from existing research to prepare for comprehensive Phase 2 pattern synthesis work. These patterns will be validated, expanded, and formalized once Phase 1 research (Areas 1-6) completes.

---

## Table of Contents

1. [Extension Patterns Identified](#extension-patterns-identified)
2. [Upstream Sync Patterns](#upstream-sync-patterns)
3. [Preliminary Decision Matrices](#preliminary-decision-matrices)
4. [Pattern Complexity Classification](#pattern-complexity-classification)
5. [Anti-Patterns Observed](#anti-patterns-observed)
6. [Next Steps](#next-steps)

---

## Extension Patterns Identified

### Pattern 1: Agent Overlay System
**Source**: AGENT-OVERLAY-SYSTEM.md
**Type**: Agent Extension
**Complexity**: Medium
**Maintenance**: Low

**Description**:
Three-tier agent loading priority system enabling zero-modification customization of agents.

**Implementation**:
```
Priority Chain:
1. .local/overrides/{agent}.md (highest - user modifications)
2. .local/agents/{agent}.md (custom agents)
3. .claude/agents/{agent}.md (lowest - upstream)
```

**Code Snippet** (from existing research):
```typescript
async getAgent(name: string): Promise<AgentDefinition | null> {
  // Priority 1: Project Override
  const overridePath = this.findAgentInDirectory(
    resolve(this.claudeDir, 'agents-override'),
    name
  );
  if (overridePath) return this.parseAgentFile(overridePath);

  // Priority 2: Custom Agent
  const customPath = this.findAgentInDirectory(
    resolve(this.claudeDir, 'agents-custom'),
    name
  );
  if (customPath) return this.parseAgentFile(customPath);

  // Priority 3: Upstream Core
  const corePath = this.findAgentInDirectory(
    resolve(this.claudeDir, 'agents'),
    name
  );
  if (corePath) return this.parseAgentFile(corePath);

  return null;
}
```

**Upstream Conflict Risk**: Low
- Custom directories never tracked by upstream
- No source code modification required
- Survives upstream updates automatically

**Use Cases**:
- Override upstream agent behavior per-project
- Add company-specific coding standards
- Create specialized agents for specific tasks

---

### Pattern 2: Profile-Based Agent Filtering
**Source**: AGENT-OVERLAY-SYSTEM.md
**Type**: Agent Extension
**Complexity**: Simple
**Maintenance**: Zero

**Description**:
JSON-based profile system to enable/disable agents without code changes.

**Implementation**:
```json
{
  "name": "minimal",
  "agents": {
    "include": ["coder", "reviewer", "tester"],
    "exclude": ["*-coordinator", "*-manager"]
  },
  "context": {
    "maxAgents": 3,
    "topology": "sequential"
  }
}
```

**Upstream Conflict Risk**: Zero
- Profile files are separate from upstream code
- Profile loader can be added as extension
- Environment variable activation: `CLAUDE_FLOW_PROFILE=minimal`

**Use Cases**:
- Context optimization (reduce token usage)
- Project-type specialization (frontend, backend, ML)
- Team-specific agent sets

**Context Savings**: 60-89% (based on Investigation 07 findings)

---

### Pattern 3: Agent Extension via Frontmatter
**Source**: AGENT-OVERLAY-SYSTEM.md
**Type**: Agent Extension
**Complexity**: Simple
**Maintenance**: Zero

**Description**:
Extend upstream agents by creating `.extend.md` files that append to base agent.

**Implementation**:
```markdown
---
extends: core/coder
priority: 10
---

# Extended Coder Agent

## Additional Instructions
- Use functional programming patterns
- Always include JSDoc comments

## Overrides
temperature: 0.3
max_tokens: 4000
```

**Upstream Conflict Risk**: Zero
- Extension files separate from upstream
- Base agent remains unchanged
- Merge happens at runtime

**Use Cases**:
- Add project-specific rules to existing agents
- Adjust agent parameters per-project
- Layer company standards on top of upstream agents

---

### Pattern 4: Local-Only File Management
**Source**: FORK-WORKFLOW-GUIDE.md
**Type**: Git Workflow
**Complexity**: Simple
**Maintenance**: Zero

**Description**:
Use `.git/info/exclude` + `--skip-worktree` for per-user customizations.

**Implementation**:
```bash
# Add to .git/info/exclude (never tracked)
cat >> .git/info/exclude <<'EOF'
.local/
workspace/
notes/
*.local.md
EOF

# Mark tracked file as "don't track changes" (for customization)
git update-index --skip-worktree CLAUDE.md
```

**Upstream Conflict Risk**: Zero
- `.git/info/exclude` is local-only (never synced)
- `--skip-worktree` preserves local modifications
- Upstream can't overwrite local-only files

**Use Cases**:
- Per-user agent configurations
- Local experiments and notes
- Project-specific overrides

---

### Pattern 5: Configuration Layer System
**Source**: AGENT-OVERLAY-SYSTEM.md, FORK-WORKFLOW-GUIDE.md
**Type**: Configuration Management
**Complexity**: Medium
**Maintenance**: Low

**Description**:
Four-layer configuration precedence system.

**Layer Hierarchy** (highest to lowest priority):
```
Layer 4: Project Override  (.local/projects/A/config.json)
    ↓
Layer 3: User Custom      (.claude/agents.custom/*)
    ↓
Layer 2: Repository       (.claude/agents/*)
    ↓
Layer 1: System Default   (built-in)
```

**Upstream Conflict Risk**: Low
- Only Layer 2 tracked by upstream
- Layers 3-4 are local-only or fork-specific
- Merge strategy: preserve higher layers

**Use Cases**:
- Per-project customization
- Team-wide standards (Layer 3)
- Personal preferences (Layer 4)

---

## Upstream Sync Patterns

### Pattern 6: Clean Branch Strategy
**Source**: FORK-WORKFLOW-GUIDE.md
**Type**: Git Workflow
**Complexity**: Simple
**Maintenance**: Low

**Description**:
Separate upstream mirror (`main`) from customizations (`custom`).

**Branch Architecture**:
```
upstream/main (read-only)
    ↓ fetch/merge --ff-only
  main (clean mirror, no customizations)
    ↓ merge --no-ff
  custom (stable customizations)
    ↓ branch
  projects/* (project-specific, local-only)
```

**Workflow**:
```bash
# Step 1: Update main (fast-forward only, should never conflict)
git checkout main
git merge --ff-only upstream/main

# Step 2: Test upstream changes
npm test

# Step 3: Merge into custom (resolve conflicts favoring customizations)
git checkout custom
git merge main --no-ff
```

**Conflict Resolution Rules**:
| File Type | Strategy | Reason |
|-----------|----------|--------|
| `src/**/*.js` | Accept upstream | Core functionality |
| `CLAUDE.md` | Manual merge | Combine both |
| `.claude/agents/**` | Accept upstream | Base agents |
| `.claude/agents.custom/**` | Keep yours | Your code |
| `package.json` | Accept upstream + re-add deps | Dependencies |

**Upstream Conflict Risk**: Low
- `main` branch never has conflicts (fast-forward only)
- Conflicts isolated to `custom` branch
- Easy rollback via branch backup

---

### Pattern 7: Automated Upstream Sync
**Source**: FORK-WORKFLOW-GUIDE.md
**Type**: Automation
**Complexity**: Medium
**Maintenance**: Low

**Description**:
Script-based upstream sync with testing and rollback.

**Implementation** (script outline):
```bash
#!/bin/bash
# sync-upstream.sh

# 1. Stash local work
git stash

# 2. Backup custom branch
git branch custom-backup-$(date +%Y%m%d)

# 3. Update main
git checkout main
git merge --ff-only upstream/main

# 4. Test
npm test || exit 1

# 5. Merge to custom
git checkout custom
git merge main --no-ff

# 6. Test customizations
npm test
```

**Upstream Conflict Risk**: Very Low
- Automated testing catches breaking changes
- Backup branch enables instant rollback
- Stash preserves work-in-progress

---

### Pattern 8: Conflict Resolution by File Type
**Source**: FORK-WORKFLOW-GUIDE.md
**Type**: Merge Strategy
**Complexity**: Simple
**Maintenance**: Zero

**Description**:
Categorize files by conflict resolution strategy.

**File Categories**:

| Category | Files | Strategy | Auto-Resolve? |
|----------|-------|----------|---------------|
| **Core Code** | `src/**/*.{js,ts}` | Accept upstream | Yes |
| **Upstream Agents** | `.claude/agents/**` | Accept upstream | Yes |
| **Custom Agents** | `.claude/agents.custom/**` | Keep yours | Yes |
| **Configuration** | `CLAUDE.md`, `.claude/settings.json` | Manual merge | No |
| **Dependencies** | `package.json`, `package-lock.json` | Upstream + re-add custom | Semi |
| **Tests** | `tests/**`, `*.test.{js,ts}` | Accept upstream | Yes |
| **CI/CD** | `.github/**` | Accept upstream | Yes |

**Implementation** (conceptual):
```bash
# .gitattributes (define merge strategies)
src/**/*.js merge=ours-upstream
.claude/agents/** merge=ours-upstream
.claude/agents.custom/** merge=ours-custom
CLAUDE.md merge=manual
```

**Upstream Conflict Risk**: Very Low
- Clear rules eliminate merge ambiguity
- Most files auto-resolve
- Manual merge only for configs

---

## Preliminary Decision Matrices

### Matrix 1: Extension Type → Implementation Strategy

| Extension Type | Build-Time | Runtime | Zero-Mod | Maintenance | Upstream Risk |
|----------------|-----------|---------|----------|-------------|---------------|
| **Agent Override** | ❌ | ✅ | ✅ | Low | Zero |
| **Agent Extension** | ❌ | ✅ | ✅ | Zero | Zero |
| **New Custom Agent** | ❌ | ✅ | ✅ | Zero | Zero |
| **Profile System** | ❌ | ✅ | ✅ | Zero | Zero |
| **Config Override** | ❌ | ✅ | ✅ | Low | Low |
| **Source Code Patch** | ✅ | ❌ | ❌ | High | High |

**Recommendation**: Prefer runtime zero-modification patterns (rows 1-5).

---

### Matrix 2: Code Location → Override Method → Maintenance Cost

| Code Location | Override Method | Maintenance Cost | Conflict Risk | Recommendation |
|---------------|-----------------|------------------|---------------|----------------|
| `.claude/agents/` | Create `.claude/agents.custom/` | Zero | Zero | ✅ Use this |
| `src/core/` | Fork + patch file | High | High | ❌ Avoid |
| `src/core/` | Extend via plugin API | Low | Low | ⚠️ If API exists |
| `CLAUDE.md` | Use `--skip-worktree` | Low | Low | ✅ Use this |
| `package.json` | Fork + document changes | Medium | Medium | ⚠️ Last resort |

**Recommendation**: Prefer `.custom/` directories and skip-worktree over source code changes.

---

### Matrix 3: Feature Complexity → Build vs Runtime Choice

| Feature Complexity | Build-Time | Runtime | Reason |
|--------------------|-----------|---------|--------|
| **Simple** (disable agent) | ❌ | ✅ Profile JSON | Zero maintenance |
| **Medium** (override agent) | ❌ | ✅ Overlay system | Easy upstream sync |
| **Complex** (change core logic) | ⚠️ Patch | ❌ | High maintenance, avoid if possible |
| **Very Complex** (rewrite subsystem) | ⚠️ Fork | ❌ | Consider upstream contribution |

**Recommendation**: Almost always use runtime patterns unless absolutely necessary.

---

### Matrix 4: Conflict Risk → Resolution Pattern

| Conflict Risk | File Types | Resolution Pattern | Automation Level |
|---------------|------------|-------------------|------------------|
| **Zero** | `.local/**`, `workspace/**` | N/A (never tracked) | 100% |
| **Very Low** | `.claude/agents.custom/**` | Keep yours | 100% |
| **Low** | `CLAUDE.md` (with skip-worktree) | Keep yours | 100% |
| **Medium** | `CLAUDE.md` (tracked) | Manual merge | Manual |
| **High** | `src/**/*.js` (if modified) | Accept upstream | Manual |
| **Very High** | `package.json` (if modified) | Accept upstream + re-add | 50% |

**Recommendation**: Structure customizations to stay in Zero/Very Low categories.

---

## Pattern Complexity Classification

### Classification System

| Complexity | Lines of Code | Files Touched | Upstream Files | Build Changes | Time to Implement |
|------------|--------------|---------------|----------------|---------------|-------------------|
| **Simple** | < 50 | 1-2 | 0 | No | < 1 hour |
| **Medium** | 50-200 | 3-5 | 0-1 | No | 1-4 hours |
| **Complex** | 200-500 | 6-10 | 2-5 | Maybe | 4-8 hours |
| **Very Complex** | 500+ | 10+ | 5+ | Yes | 1-5 days |

### Pattern Classifications (Preliminary)

**Simple Patterns**:
- Profile-Based Agent Filtering (Pattern 2)
- Agent Extension via Frontmatter (Pattern 3)
- Local-Only File Management (Pattern 4)
- Conflict Resolution by File Type (Pattern 8)

**Medium Patterns**:
- Agent Overlay System (Pattern 1)
- Configuration Layer System (Pattern 5)
- Clean Branch Strategy (Pattern 6)
- Automated Upstream Sync (Pattern 7)

**Complex Patterns**: (To be identified in Phase 1)

**Very Complex Patterns**: (To be identified in Phase 1)

---

## Anti-Patterns Observed

### Anti-Pattern 1: Direct Upstream Modification
**Problem**: Editing files in `src/` or `.claude/agents/` directly.

**Why Bad**:
- Merge conflicts on every upstream update
- Difficult to track what was changed
- Hard to rollback or test upstream version

**Better Alternative**:
- Use Agent Overlay System (Pattern 1)
- Use Configuration Layer System (Pattern 5)

---

### Anti-Pattern 2: Using .gitignore for Local-Only Files
**Problem**: Adding `.local/` to `.gitignore` (committed file).

**Why Bad**:
- Forces all users to have same ignore patterns
- Can't be customized per-user
- Gets pushed to fork (affects others)

**Better Alternative**:
- Use `.git/info/exclude` (local-only, not committed)
- Use `--skip-worktree` for tracked files

---

### Anti-Pattern 3: Single Branch for Everything
**Problem**: Working directly in `main` branch with customizations.

**Why Bad**:
- Can't fast-forward merge from upstream
- Difficult to test upstream changes
- No clean separation of concerns

**Better Alternative**:
- Use Clean Branch Strategy (Pattern 6)
- Keep `main` as upstream mirror
- Work in `custom` branch

---

### Anti-Pattern 4: Hard-Coding Project-Specific Config
**Problem**: Editing `CLAUDE.md` directly with project-specific rules.

**Why Bad**:
- Same config across all projects
- Can't switch contexts easily
- Conflicts with upstream updates

**Better Alternative**:
- Use Profile System (Pattern 2)
- Use `.local/projects/*/CLAUDE.md` overrides
- Use `--skip-worktree` if needed

---

### Anti-Pattern 5: Modifying package.json Dependencies
**Problem**: Adding custom dependencies to `package.json`.

**Why Bad**:
- Conflicts on every upstream update
- Difficult to track what was added
- May break upstream build

**Better Alternative**:
- Document custom dependencies separately
- Use `scripts/post-install.sh` for additional setup
- Consider workspace packages for extensions

---

## Next Steps

### Immediate (Pre-Phase 2)
- [x] Extract preliminary patterns from existing research
- [x] Create preliminary decision matrices
- [x] Identify anti-patterns
- [ ] Set up pattern catalog template structure
- [ ] Create upstream sync pattern template
- [ ] Design pattern complexity classification system

### Phase 2 (After Phase 1 Completion)
**Timing**: 6-8 hours after Phase 1 Areas 1-6 complete

1. **Extension Pattern Catalog** (3 hours)
   - Validate preliminary patterns against Phase 1 findings
   - Add 10-15 additional patterns from Areas 1-6
   - Categorize by: Agent, Command, Hook, MCP, Settings
   - Classify complexity: Simple/Medium/Complex
   - Rate maintenance: Zero/Low/Medium/High

2. **Maintenance Strategy Design** (2 hours)
   - Analyze upstream change patterns
   - Categorize files by conflict risk
   - Design resolution workflows for each category
   - Create automation scripts

3. **Decision Matrices Creation** (1.5 hours)
   - Expand preliminary matrices with Phase 1 data
   - Add 2-3 additional matrices
   - Create usage guide
   - Build quick reference

4. **Anti-Pattern Documentation** (30 min)
   - Validate preliminary anti-patterns
   - Add examples from Phase 1
   - Document alternatives
   - Create checklist

### Deliverables
**Location**: `vladks-drafts/research/`

1. `zero-modification-patterns.md` (~700 lines)
   - 15-20 patterns from Phase 1 + preliminary
   - Complexity matrix
   - Decision tree
   - Code examples

2. `upstream-sync-patterns.md` (~500 lines)
   - File risk categorization
   - 3 resolution workflows
   - Conflict examples with solutions
   - Automation scripts

3. `extension-pattern-decision-tree.md` (~300 lines)
   - 6-8 comprehensive matrices
   - Usage guide
   - Quick reference
   - Pattern selection flowchart

---

## Pattern Discovery Notes

### Patterns from AGENT-OVERLAY-SYSTEM.md
- ✅ Three-tier agent loading (override → custom → upstream)
- ✅ Profile-based filtering (include/exclude patterns)
- ✅ Agent extension via frontmatter
- ✅ Wildcard pattern matching
- ✅ Profile inheritance
- ✅ Lazy loading + caching strategy

### Patterns from FORK-WORKFLOW-GUIDE.md
- ✅ Clean branch strategy (main → custom → projects/*)
- ✅ Local-only file management (.git/info/exclude + skip-worktree)
- ✅ Configuration layer system (4 layers)
- ✅ Conflict resolution by file type
- ✅ Automated sync with testing
- ✅ Backup branches before merge

### Patterns to Investigate in Phase 1
- Command registration and override mechanisms
- Hook extension points
- MCP server integration patterns
- Settings hierarchy and precedence
- Build-time vs runtime customization
- Plugin architecture patterns

---

## Status Summary

**Current State**: Phase 2 Preparation
**Patterns Identified**: 8 core patterns
**Decision Matrices**: 4 preliminary matrices
**Anti-Patterns**: 5 documented
**Ready for Phase 2**: ✅ Yes (waiting for Phase 1 completion)

**Memory Key**: `hive/phase2/preliminary-patterns`
**Coordination**: Monitoring Phase 1 progress, ready to synthesize when complete

---

**Agent**: Pattern Discovery & Synthesis Analyst
**Phase**: Pre-Phase 2 (Preparation)
**Last Updated**: 2025-10-09
**Status**: 🟡 Waiting for Phase 1 completion to begin comprehensive synthesis
