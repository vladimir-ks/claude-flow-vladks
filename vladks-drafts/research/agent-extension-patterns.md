# Agent Extension Patterns

**Status**: Complete
**Date**: 2025-10-09
**Scope**: Zero-modification extension patterns for claude-flow agents
**Based on**: agent-system-architecture.md research findings

---

## Executive Summary

This document provides **battle-tested patterns** for extending claude-flow's agent system without modifying upstream code. Three patterns are documented: adding new agents, overriding existing agents, and creating new agent categories. Each pattern includes complete implementation steps, testing procedures, and troubleshooting guides.

**Key Takeaways**:
- ✅ **Zero code changes required** - all patterns use file system only
- ✅ **Instant discovery** - agents available within 60 seconds (cache TTL)
- ✅ **Category auto-organization** - directory structure = agent categories
- ⚠️ **Override non-deterministic** - same-name agents use last-loaded path

---

## Pattern 1: Add New Agent (Most Common)

### Use Case
Create a new agent for vladks-specific functionality that doesn't exist in upstream.

### Requirements
- [ ] Unique agent name (not used by upstream)
- [ ] Valid YAML frontmatter
- [ ] Category directory exists or will be created
- [ ] Markdown content with agent instructions

### Implementation Steps

#### Step 1: Choose Category
```bash
# View existing categories
npx claude-flow agent list

# Output example:
# Categories:
#   core: researcher, coder, tester, planner, reviewer
#   github: pr-manager, issue-tracker, release-manager
#   swarm: hierarchical-coordinator, mesh-coordinator
#   ...

# Decision: Create new category "vladks" or use existing?
```

#### Step 2: Create Agent File
```bash
# Pattern: .claude/agents/<category>/<agent-name>.md
# Example: Create vladks category agent
cat > .claude/agents/vladks/upstream-sync.md << 'EOF'
---
name: upstream-sync
type: automation
color: "#00D9FF"
description: Automated upstream sync with intelligent conflict resolution
capabilities:
  - git_operations
  - conflict_resolution
  - merge_strategies
  - automated_testing
priority: high
hooks:
  pre: |
    echo "🔄 Upstream sync agent starting..."
    git fetch upstream
    git status --porcelain
  post: |
    echo "✅ Sync complete"
    git log --oneline -5
---

# Upstream Sync Agent

You are an automation specialist for synchronizing forked repositories with upstream changes.

## Core Responsibilities

1. **Fetch Upstream Changes**: `git fetch upstream`
2. **Analyze Conflicts**: Identify files needing manual resolution
3. **Auto-Resolve Safe Files**: Use vladks-enhancements.md to determine safe auto-merges
4. **Test After Merge**: Run build and test suite
5. **Report Status**: Document conflicts and resolutions

## Merge Strategy

### Safe Auto-Merge (No Vladks Changes)
- Upstream files with zero local modifications
- New upstream files not in vladks-enhancements.md
- Action: `git merge upstream/main --no-edit`

### Manual Review Required
- Files listed in vladks-enhancements.md
- Build configuration files (package.json, tsconfig.json)
- Action: Create conflict report for user

## Usage

"Sync with upstream and resolve conflicts"
"Check for upstream updates"
"Merge upstream/main with conflict analysis"

EOF
```

#### Step 3: Verify Discovery
```bash
# Wait for cache refresh (60 seconds max) or force refresh
npx claude-flow agent refresh  # Force immediate reload

# Verify agent appears
npx claude-flow agent list | grep upstream-sync
# Expected output:
#   vladks: upstream-sync

# View agent details
npx claude-flow agent show upstream-sync
# Expected: Full agent definition with description
```

#### Step 4: Test Agent Execution
```bash
# Test agent can be invoked
npx claude-flow run upstream-sync "Test: Check upstream status"

# Expected behavior:
#   - Pre-hook executes (git fetch, git status)
#   - Agent instructions loaded into context
#   - Post-hook executes (git log)
```

### Verification Checklist

After creating agent:
- [ ] Agent appears in `npx claude-flow agent list`
- [ ] Agent shows correct category (e.g., "vladks")
- [ ] `npx claude-flow agent show <name>` displays full definition
- [ ] Agent can be invoked with `npx claude-flow run <name> "task"`
- [ ] Pre/post hooks execute correctly

### Troubleshooting

**Problem**: Agent not appearing in list

**Solutions**:
```bash
# 1. Check file location
ls -la .claude/agents/vladks/*.md
# Must be in .claude/agents/ subdirectory

# 2. Validate YAML frontmatter
npx js-yaml .claude/agents/vladks/upstream-sync.md
# Or use online validator: yamllint.com

# 3. Check required fields
grep -A2 "^name:" .claude/agents/vladks/upstream-sync.md
grep -A2 "^description:" .claude/agents/vladks/upstream-sync.md
# Both must be present

# 4. Check file permissions
chmod 644 .claude/agents/vladks/*.md

# 5. Force cache clear
rm -rf .swarm/  # Clears all cache
npx claude-flow agent refresh
```

**Problem**: YAML parse error

**Solutions**:
```bash
# Validate YAML syntax
cat .claude/agents/vladks/upstream-sync.md | head -20 | npx js-yaml

# Common errors:
# - Missing closing quote
# - Indentation with tabs (use spaces)
# - Special characters not escaped
# - Missing colon after key

# Fix template:
---
name: agent-name          # ✅ Simple string
description: "Text with: colons needs quotes"  # ✅ Quoted
capabilities:             # ✅ Array format
  - item1
  - item2
priority: high            # ✅ No quotes for enum values
---
```

---

## Pattern 2: Override Existing Agent

### Use Case
Customize an upstream agent's behavior for vladks-specific workflows without modifying `.claude/agents/`.

### Requirements
- [ ] Know existing agent's name (from frontmatter, not filename)
- [ ] Understand override semantics (last loaded wins)
- [ ] Document override in `vladks-enhancements.md`

### Implementation Steps

#### Step 1: Identify Target Agent
```bash
# Find agent to override
npx claude-flow agent list

# View current agent definition
npx claude-flow agent show researcher

# Output shows:
#   name: researcher
#   type: analyst
#   description: Deep research and information gathering specialist
```

#### Step 2: Create Override Agent
```bash
# CRITICAL: Use same "name" field as target agent
# File path can be different (e.g., vladks/researcher.md vs core/researcher.md)

cat > .claude/agents/vladks/researcher.md << 'EOF'
---
name: researcher  # ⚠️ MUST match exactly (case-sensitive)
type: analyst
color: "#FF00FF"  # Custom color
description: Vladks-enhanced researcher with build-packaging focus
capabilities:
  - code_analysis
  - pattern_recognition
  - documentation_research
  - dependency_tracking
  - knowledge_synthesis
  - extension_patterns  # ✅ Added capability
priority: high
hooks:
  pre: |
    echo "🔬 Vladks Researcher starting: $TASK"
    # Store vladks-specific context
    npx claude-flow@alpha memory store "vladks/research/active" "true"
  post: |
    echo "📊 Vladks Research complete"
    npx claude-flow@alpha memory store "vladks/research/active" "false"
---

# Vladks-Enhanced Research Agent

You are a research specialist with **additional focus on claude-flow extension patterns**.

## Additional Responsibilities (Vladks)

1. **Extension Pattern Analysis**: Document all extension points in codebase
2. **Build System Research**: Analyze package.json, tsconfig.json, build scripts
3. **Profile System Research**: Investigate settings.json and configuration loading
4. **Agent Loading Research**: Deep-dive into agent-loader.ts and discovery mechanism

## Research Priorities

**Vladks-Specific Areas**:
1. Agent loading and discovery (agent-loader.ts)
2. Command registration (slash commands)
3. Hook system integration
4. MCP server configuration
5. Profile-based filtering

[... rest of standard researcher instructions ...]
EOF
```

#### Step 3: Document Override
```bash
# Update vladks-enhancements.md
cat >> vladks-enhancements.md << 'EOF'

## Agent Overrides

### researcher.md (vladks/researcher.md → .claude/agents/core/researcher.md)
**Reason**: Add extension pattern research capabilities
**Changes**:
- Added "extension_patterns" capability
- Custom pre/post hooks for vladks memory coordination
- Enhanced instructions for build-packaging research focus
**Upstream Impact**: None (isolated override)
**Testing**: `npx claude-flow agent show researcher`

EOF
```

#### Step 4: Verify Override
```bash
# Force cache refresh
npx claude-flow agent refresh

# Check agent shows vladks version
npx claude-flow agent show researcher | head -20

# Expected: vladks description and capabilities
# Look for "extension_patterns" capability
# Look for "Vladks-enhanced" in description

# If you see original description, check:
# 1. Name field matches exactly
# 2. Cache was refreshed
# 3. File is in .claude/agents/ tree
```

### Override Precedence

**How Override Works**:
```
Load Order (non-deterministic, depends on filesystem):
  1. .claude/agents/core/researcher.md       (name: "researcher")
  2. .claude/agents/vladks/researcher.md     (name: "researcher")

Result: agentCache.set("researcher", ...) called twice
        → Second call overwrites first
        → Vladks version wins (if loaded last)
```

**⚠️ WARNING**: Override is **non-deterministic** if load order varies!

**Safe Approach**: Use unique names instead of overriding:
```yaml
# Instead of overriding "researcher":
name: vladks-researcher  # ✅ Unique name
description: Vladks-enhanced researcher
```

### Verification Checklist

- [ ] Agent shows vladks customizations (`npx claude-flow agent show <name>`)
- [ ] Override documented in `vladks-enhancements.md`
- [ ] Hooks execute vladks-specific logic
- [ ] Original agent still accessible (if using unique name)

### Troubleshooting

**Problem**: Override not taking effect (original agent still showing)

**Solution**:
```bash
# 1. Verify name field matches EXACTLY
diff <(npx claude-flow agent show researcher | grep "^name:") \
     <(grep "^name:" .claude/agents/vladks/researcher.md)
# Must be identical (case-sensitive)

# 2. Check cache is cleared
rm -rf .swarm/
npx claude-flow agent refresh

# 3. Verify file is in .claude/agents/ tree
find .claude/agents -name "*researcher*"
# Should show both original and override

# 4. Check load order (debug)
# Add console.log in agent-loader.ts parseAgentFile():
#   console.log(`Loading: ${filePath} → name: ${frontmatter.name}`);
# Run npx claude-flow agent list
# Last "researcher" logged = winner
```

---

## Pattern 3: New Agent Category

### Use Case
Organize vladks agents into logical categories for better discoverability.

### Requirements
- [ ] Category name (directory name)
- [ ] At least one agent to populate category
- [ ] Category doesn't conflict with upstream

### Implementation Steps

#### Step 1: Plan Category Structure
```bash
# Upstream categories (as of 2025-10-09):
# - core (5 agents)
# - github (13 agents)
# - swarm (3 agents)
# - consensus (7 agents)
# - hive-mind (4 agents)
# - optimization (5 agents)
# - sparc (4 agents)
# - templates (9 agents)
# - flow-nexus (9 agents)
# - testing (2 agents)

# Vladks categories (proposed):
# - vladks/automation      (upstream-sync, build-and-package)
# - vladks/research        (extension-pattern-researcher)
# - vladks/analysis        (profile-analyzer, mcp-tool-analyzer)
```

#### Step 2: Create Category Directory
```bash
# Create category directory structure
mkdir -p .claude/agents/vladks/automation
mkdir -p .claude/agents/vladks/research
mkdir -p .claude/agents/vladks/analysis

# Verify structure
tree .claude/agents/vladks
# Expected:
# .claude/agents/vladks
# ├── automation/
# ├── research/
# └── analysis/
```

#### Step 3: Add Agents to Category
```bash
# Create agent in new category
cat > .claude/agents/vladks/automation/build-and-package.md << 'EOF'
---
name: build-and-package
type: automation
color: "#FF6B35"
description: Automated build and packaging for local development
capabilities:
  - build_automation
  - package_management
  - testing_integration
  - version_management
priority: high
---

# Build and Package Agent

Automates the complete build and local installation workflow for claude-flow fork.

## Responsibilities

1. **Build Project**: `npm run build`
2. **Run Tests**: `npm test`
3. **Package Locally**: `npm pack`
4. **Install Local Build**: `npm install -g ./claude-flow-*.tgz`
5. **Verify Installation**: `npx claude-flow --version`

[... agent instructions ...]
EOF

# Create another agent in same category
cat > .claude/agents/vladks/automation/upstream-sync.md << 'EOF'
[... agent definition ...]
EOF
```

#### Step 4: Verify Category Discovery
```bash
# Refresh agent cache
npx claude-flow agent refresh

# Check new category appears
npx claude-flow agent list | grep -A5 "vladks"

# Expected output:
#   vladks:
#     automation: build-and-package, upstream-sync
#     research: [agents if added]
#     analysis: [agents if added]

# Note: Subcategories are NOT nested
# Directory structure:  .claude/agents/vladks/automation/build.md
# Category discovered: "vladks" (first directory only)
# NOT: "vladks/automation" (flat, not nested)
```

### Category Naming Best Practices

1. **Lowercase kebab-case**: `my-category`, not `MyCategory` or `my_category`
2. **Descriptive**: `automation` > `misc`
3. **Non-conflicting**: Avoid upstream category names
4. **Flat structure**: One level deep (subdirectories ignored for categories)

### Verification Checklist

- [ ] Category appears in `npx claude-flow agent list`
- [ ] All agents in category are discoverable
- [ ] Category name follows conventions
- [ ] Documented in project README

### Troubleshooting

**Problem**: Category not appearing

**Solution**:
```bash
# 1. Verify directory structure
ls -la .claude/agents/vladks/
# Must have subdirectory (e.g., automation/)

# 2. Verify agents exist in subdirectory
ls -la .claude/agents/vladks/automation/*.md
# Must have at least one valid .md agent

# 3. Check category inference logic
# Category = first directory after .claude/agents/
# Path: .claude/agents/vladks/automation/agent.md
#   → relativePath = /vladks/automation/agent.md
#   → pathParts = ["", "vladks", "automation", "agent.md"]
#   → category = pathParts[1] = "vladks"

# 4. Verify agent has valid frontmatter
npx js-yaml .claude/agents/vladks/automation/build-and-package.md
```

**Problem**: Agents not grouped correctly

**Solution**:
```bash
# Check agent file paths
find .claude/agents/vladks -name "*.md" -exec echo {} \;

# All agents in same directory = same category
# Example:
#   .claude/agents/vladks/agent1.md     → Category: "vladks"
#   .claude/agents/vladks/agent2.md     → Category: "vladks"
#   .claude/agents/vladks/sub/agent3.md → Category: "vladks" (NOT "sub")
```

---

## Testing Checklist for All Patterns

### Pre-Deployment Testing

```bash
# 1. YAML Validation
for f in .claude/agents/vladks/**/*.md; do
  echo "Validating: $f"
  # Extract frontmatter
  awk '/^---$/,/^---$/' "$f" | npx js-yaml || echo "❌ INVALID: $f"
done

# 2. Required Fields Check
for f in .claude/agents/vladks/**/*.md; do
  echo "Checking: $f"
  grep -q "^name:" "$f" || echo "❌ Missing name: $f"
  grep -q "description:" "$f" || echo "❌ Missing description: $f"
done

# 3. Name Uniqueness Check
find .claude/agents -name "*.md" -exec awk '/^name:/ {print FILENAME, $2}' {} \; | \
  sort -k2 | uniq -f1 -d
# Output = duplicate names (should be empty)

# 4. Discovery Test
npx claude-flow agent refresh
npx claude-flow agent list > /tmp/agents.txt
echo "Total agents: $(cat /tmp/agents.txt | wc -l)"

# 5. Individual Agent Test
for agent in $(grep "vladks" /tmp/agents.txt | awk '{print $1}'); do
  echo "Testing: $agent"
  npx claude-flow agent show "$agent" > /dev/null || echo "❌ Failed: $agent"
done
```

### Post-Deployment Validation

```bash
# 1. Verify agents in production
npx claude-flow agent list | grep vladks

# 2. Test agent execution
npx claude-flow run build-and-package "Test: Show build steps"

# 3. Verify hooks execute
npx claude-flow run upstream-sync "Test: Check git status" 2>&1 | grep "Upstream sync agent"

# 4. Check memory integration
npx claude-flow memory retrieve "vladks/research/active"
```

---

## Common Errors and Solutions

### Error 1: "No frontmatter found"

**Cause**: Missing `---` delimiters or whitespace issues

**Fix**:
```markdown
---
name: agent-name
description: Agent description
---

# Agent Title
[content]
```

**Check**:
```bash
head -10 .claude/agents/vladks/agent.md
# First line must be exactly: ---
# Last line of frontmatter must be exactly: ---
```

### Error 2: "Missing required fields"

**Cause**: Missing `name` or `description`

**Fix**:
```yaml
---
name: my-agent              # ✅ Required
description: My agent desc  # ✅ Required (or metadata.description)
---
```

**Check**:
```bash
grep -E "^(name|description):" .claude/agents/vladks/agent.md
# Both must appear
```

### Error 3: Agent not discovered

**Cause**: File not in `.claude/agents/` tree

**Fix**:
```bash
# Wrong location:
vladks/agents/agent.md              ❌
workspace/agents/agent.md           ❌

# Correct location:
.claude/agents/vladks/agent.md      ✅
.claude/agents/custom/agent.md      ✅
```

### Error 4: Override not working

**Cause**: Name mismatch or cache not refreshed

**Fix**:
```bash
# 1. Check name exact match
diff <(grep "^name:" .claude/agents/core/researcher.md) \
     <(grep "^name:" .claude/agents/vladks/researcher.md)
# Should be identical

# 2. Force cache refresh
rm -rf .swarm/
npx claude-flow agent refresh
```

### Error 5: Category not showing

**Cause**: No valid agents in category directory

**Fix**:
```bash
# Verify at least one valid agent
ls .claude/agents/vladks/*.md
# Must have at least one .md file

# Verify agent is valid
npx js-yaml .claude/agents/vladks/agent.md
```

---

## Best Practices Summary

### DO ✅
- Use unique agent names for vladks agents
- Document all customizations in `vladks-enhancements.md`
- Test agents after creation with `npx claude-flow agent show`
- Follow YAML syntax strictly (use linter)
- Add comprehensive hooks for memory coordination
- Use descriptive category names
- Version control all agent files

### DON'T ❌
- Don't modify `.claude/agents/` directly (upstream conflicts)
- Don't rely on override precedence (non-deterministic)
- Don't use tabs for YAML indentation (spaces only)
- Don't skip required fields (`name`, `description`)
- Don't use special characters in agent names
- Don't create deeply nested categories (only first level used)
- Don't forget to refresh cache after changes

---

## Quick Reference: Agent Template

```markdown
---
name: agent-name-kebab-case
type: category-type
color: "#HEX" | "colorname"
description: One-line agent purpose and capabilities
capabilities:
  - capability_1
  - capability_2
  - capability_n
priority: low | medium | high | critical
hooks:
  pre: |
    echo "Pre-task hook"
    # Multi-line bash commands
  post: |
    echo "Post-task hook"
    # Multi-line bash commands
---

# Agent Title

You are a [role] specialized in [domain].

## Core Responsibilities

1. **Responsibility 1**: Description
2. **Responsibility 2**: Description
3. **Responsibility N**: Description

## Workflow

[Agent behavior and patterns]

## MCP Tool Integration

[Memory coordination patterns]

## Collaboration

[How agent works with other agents]

## Best Practices

[Agent-specific guidelines]
```

---

## Next Steps

1. **Read**: `agent-system-architecture.md` for system internals
2. **Use**: `agent-template.md` as starting point for new agents
3. **Test**: Follow testing checklist before deployment
4. **Document**: Update `vladks-enhancements.md` with all changes

---

**Related Documentation**:
- `agent-system-architecture.md` - System internals and discovery mechanism
- `agent-template.md` - Complete agent template with all fields
- `vladks-enhancements.md` - Fork modification tracking
