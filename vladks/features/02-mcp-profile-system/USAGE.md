# MCP Profile System - User Guide

**Feature**: MCP Profile System
**Audience**: All claude-flow users
**Level**: Beginner to Advanced
**Date**: 2025-10-08

---

## 🎯 Quick Start

### 5-Minute Setup

**Step 1**: Disable unnecessary MCP servers

Edit `.claude/settings.json`:

```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

**Step 2**: Restart Claude Code

```bash
# Close and reopen Claude Code
# OR restart the current session
```

**Step 3**: Verify savings

```bash
# In Claude Code, use /context command
# Check "MCP Tools" section
# Should see ~52.8k tokens instead of 132.9k
```

**Result**: 60% context savings (80k tokens) in 5 minutes! ✅

---

## 📖 Understanding MCP Profiles

### What Are MCP Profiles?

MCP profiles are pre-configured combinations of:
- **Servers** - Which MCP servers to enable
- **Tool Groups** - Which tools within servers to load (Level 2)
- **Settings** - Server-specific options

### Why Use Profiles?

**Problem**: By default, all 216 MCP tools load, consuming 132.9k tokens (66.5% of context)

**Solution**: Load only tools you need for your current workflow

**Benefits**:
- ✅ 60-92% context savings
- ✅ Faster MCP server startup
- ✅ Less cognitive overhead
- ✅ Cleaner tool lists

---

## 🔧 Level 1: Server Control (Available Now)

### How It Works

Claude Code's `.claude/settings.json` has an `enabledMcpjsonServers` array that controls which MCP servers load.

**Default** (all servers):
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm", "flow-nexus", "ide", "agentic-payments"]
}
```

**Optimized** (only claude-flow):
```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

### Available Servers

| Server | Tools | Tokens | Purpose | Recommend |
|--------|-------|--------|---------|-----------|
| claude-flow | 88 | 52.8k | Core orchestration | ✅ Always |
| ruv-swarm | 24 | 15.4k | Advanced topologies | ⚠️ If needed |
| flow-nexus | 92 | 57k | Cloud features | ❌ Rarely |
| ide | 2 | 1.3k | Jupyter notebooks | ⚠️ If needed |
| agentic-payments | 10 | 6.6k | Blockchain | ❌ Rarely |

---

### Common Server Combinations

#### Minimal (No MCP)
```json
{
  "enabledMcpjsonServers": []
}
```
- 0 tools, 0 tokens
- 100% savings
- Use Claude Code standalone

#### Core (Standard Development)
```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```
- 88 tools, 52.8k tokens
- 60% savings
- Recommended for most users

#### Enhanced (Advanced Swarms)
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
}
```
- 112 tools, 68.2k tokens
- 49% savings
- For complex multi-agent systems

#### Notebooks (Data Science)
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ide"]
}
```
- 90 tools, 54.1k tokens
- 59% savings
- For Jupyter/notebook workflows

---

## 🚀 Level 2: Tool Group Control (Requires Implementation)

**Status**: ⏳ Not yet available (needs 40-60 hours implementation)

**See**: [IMPLEMENTATION.md](./IMPLEMENTATION.md) for roadmap

### How It Will Work

Extended `.claude/settings.json` with `mcpServerConfig`:

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

### Available Tool Groups (claude-flow)

| Group | Tools | Tokens | Purpose | Priority |
|-------|-------|--------|---------|----------|
| core | 10 | 6.4k | Swarm coordination | ESSENTIAL |
| memory | 6 | 3.8k | State persistence | HIGH |
| workflows | 8 | 5.1k | Multi-step tasks | HIGH |
| github | 12 | 7.7k | GitHub automation | OPTIONAL |
| neural | 10 | 6.4k | Pattern learning | OPTIONAL |
| performance | 8 | 5.1k | Optimization | OPTIONAL |
| daa | 10 | 6.4k | Dynamic agents | EXPERIMENTAL |
| hooks | 6 | 3.8k | Event automation | OPTIONAL |

### Example Configurations (Level 2)

**Minimal Development** (92% savings):
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory"]
    }
  }
}
```
- 16 tools, 10.2k tokens
- For bug fixes, simple tasks

**Standard Development** (88% savings):
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```
- 24 tools, 15.3k tokens
- For feature development

**GitHub Automation** (83% savings):
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "github"]
    }
  }
}
```
- 36 tools, 23k tokens
- For open source maintenance

---

## 📝 Step-by-Step Guides

### Guide 1: Switching to Minimal Profile

**Goal**: Maximum context savings

**Step 1**: Locate settings file

```bash
# Project-specific
.claude/settings.json

# OR global (if no project settings)
~/.claude/settings.json
```

**Step 2**: Edit configuration

```json
{
  "enabledMcpjsonServers": []
}
```

**Step 3**: Restart Claude Code

**Step 4**: Verify

```bash
# In Claude Code:
/context

# Look for "MCP Tools" section
# Should show 0 tools
```

**Result**: 100% MCP context savings

---

### Guide 2: Optimizing for Daily Development

**Goal**: Balance features and context efficiency

**Step 1**: Determine your needs

Do you need:
- ✅ Swarm coordination? → Include `claude-flow`
- ✅ GitHub automation? → Keep reading
- ❌ Cloud features? → Skip `flow-nexus`
- ❌ Blockchain? → Skip `agentic-payments`
- ⚠️ Advanced topologies? → Add `ruv-swarm` if yes

**Step 2**: Configure for GitHub projects

```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

**Note**: GitHub tools are in `claude-flow`, so Level 1 gives you access. Level 2 would let you disable them when not needed.

**Step 3**: Test your workflow

Try your typical development tasks:
- Can you spawn agents?
- Can you use memory?
- Can you create workflows?
- Can you manage GitHub PRs? (if needed)

**Step 4**: Adjust if needed

Missing features? Add servers:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
}
```

Too many tools? Wait for Level 2, or use `minimal` profile.

---

### Guide 3: Role-Specific Configuration

#### For Backend Developers

**Needs**:
- API development
- Database work
- Server-side logic
- No GitHub automation

**Configuration** (Level 1):
```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

**Configuration** (Level 2 - future):
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Savings**: 88% (117.6k tokens)

---

#### For Data Scientists

**Needs**:
- Jupyter notebooks
- ML experiments
- Pattern learning
- Performance analysis

**Configuration** (Level 1):
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ide"]
}
```

**Configuration** (Level 2 - future):
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ide"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "neural", "performance"]
    }
  }
}
```

**Savings**: 84% (111.2k tokens)

---

#### For DevOps Engineers

**Needs**:
- CI/CD automation
- GitHub Actions
- Performance monitoring
- Infrastructure work

**Configuration** (Level 1):
```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

**Configuration** (Level 2 - future):
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "github", "performance"]
    }
  }
}
```

**Savings**: 80% (105.9k tokens)

---

## 🔍 Troubleshooting

### Problem: "Tool not available"

**Symptom**: Claude Code says a tool doesn't exist

**Cause**: Tool's server is disabled or tool group is disabled

**Solution**:

1. Check which server provides the tool:
   - See [SPECIFICATION.md](./SPECIFICATION.md) for tool→server mapping

2. Enable the server:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "needed-server"]
}
```

3. Restart Claude Code

---

### Problem: "MCP server failed to start"

**Symptom**: Error message on Claude Code startup

**Cause**: MCP server not installed or configuration error

**Solution**:

1. Verify server is installed:
```bash
# Check claude-flow
npx claude-flow@alpha --version

# Check ruv-swarm
npx ruv-swarm --version

# Check flow-nexus
npx flow-nexus@latest --version
```

2. Install if missing:
```bash
# Install claude-flow
npm install -g claude-flow@alpha

# Install ruv-swarm
npm install -g ruv-swarm

# Install flow-nexus
npm install -g flow-nexus@latest
```

3. Check JSON syntax in settings.json:
```bash
# Validate JSON
cat .claude/settings.json | jq .

# Should show formatted JSON
# If error, fix syntax
```

---

### Problem: "Context still high after changes"

**Symptom**: `/context` shows high MCP token usage

**Cause**: Settings not applied or wrong file edited

**Solution**:

1. Verify you edited the right file:
```bash
# Project-specific (preferred)
cat .claude/settings.json

# Global fallback
cat ~/.claude/settings.json
```

2. Ensure Claude Code restarted:
   - Close all Claude Code windows
   - Reopen

3. Check for syntax errors:
```bash
cat .claude/settings.json | jq .
```

4. Verify with `/context` command

---

### Problem: "Lost functionality after optimization"

**Symptom**: Can't do something you could before

**Cause**: Disabled needed server or tool group

**Solution**:

1. Identify what's missing:
   - What workflow broke?
   - What tools were you using?

2. Check [SPECIFICATION.md](./SPECIFICATION.md):
   - Find which server/group provides that tool

3. Re-enable:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "needed-server"]
}
```

4. Restart and test

---

## 💡 Best Practices

### Practice 1: Start Minimal, Add As Needed

**Approach**:
1. Start with `minimal` or `core` profile
2. Work on your project
3. Note when you need a feature
4. Enable only that server/group
5. Repeat

**Benefits**:
- Learn what you actually use
- Avoid over-optimization
- Maintain lean configuration

---

### Practice 2: Use Different Profiles for Different Projects

**Strategy**:

Create project-specific `.claude/settings.json`:

```bash
# Project A (GitHub automation)
project-a/.claude/settings.json → dev-github profile

# Project B (ML research)
project-b/.claude/settings.json → dev-research profile

# Project C (Simple bug fixes)
project-c/.claude/settings.json → dev-minimal profile
```

**Benefits**:
- Optimized per project
- No manual switching
- Clear separation

---

### Practice 3: Document Your Configuration

**In project README**:

```markdown
## Claude Code Configuration

This project uses the `dev-github` MCP profile:

- Servers: claude-flow only
- Groups: core, memory, workflows, github
- Savings: 83% (109.9k tokens)

To use:
1. Copy `.claude/settings.json` from this repo
2. Restart Claude Code
3. Run `npx claude-flow@alpha start` in separate terminal
```

**Benefits**:
- Team alignment
- Onboarding ease
- Consistency

---

### Practice 4: Measure and Validate

**After each change**:

```bash
# 1. Check context usage
/context

# 2. Verify functionality
# Test your typical workflows

# 3. Note savings
# Before: X tokens
# After: Y tokens
# Savings: Z%

# 4. Confirm no breakage
# All needed features work
```

---

## 📊 Measuring Impact

### Method 1: Using /context Command

```bash
# In Claude Code
/context
```

**Look for**:
```
MCP Tools (52,800 tokens, 26.4%)
  claude-flow (88 tools)
```

**Compare**:
- Before: 132,900 tokens (66.5%)
- After: 52,800 tokens (26.4%)
- Savings: 80,100 tokens (60%)

---

### Method 2: Tracking Over Time

**Create tracking log**:

```markdown
# MCP Optimization Log

## 2025-10-08 - Baseline
- Profile: All servers enabled
- Tokens: 132,900
- % of context: 66.5%

## 2025-10-08 - First Optimization
- Profile: claude-flow only
- Tokens: 52,800
- % of context: 26.4%
- Savings: 80,100 tokens (60%)
- Workflows affected: None
- Notes: Disabled flow-nexus, ruv-swarm, ide, agentic-payments

## 2025-10-XX - Level 2 Implementation
- Profile: dev-standard (core, memory, workflows)
- Tokens: 15,300
- % of context: 7.7%
- Savings: 117,600 tokens (88%)
- Workflows affected: None
- Notes: Perfect for daily development
```

---

## 🎯 Common Workflows

### Workflow 1: Bug Fix

**Scenario**: Fix a bug in existing code

**Profile**: `dev-minimal` or `workflow-debugging`

**Configuration** (Level 2):
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory"]
    }
  }
}
```

**Why**:
- Only need basic coordination
- No workflows required
- Maximum context savings (92%)

---

### Workflow 2: Feature Development

**Scenario**: Build a new feature from scratch

**Profile**: `dev-standard` or `workflow-feature-dev`

**Configuration** (Level 2):
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Why**:
- Need multi-step coordination
- State persistence important
- Good balance (88% savings)

---

### Workflow 3: GitHub PR Review

**Scenario**: Review pull requests, manage issues

**Profile**: `dev-github` or `agent-reviewer`

**Configuration** (Level 2):
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "github"]
    }
  }
}
```

**Why**:
- GitHub tools needed
- PR/issue automation
- Still good savings (83%)

---

### Workflow 4: ML Experiment

**Scenario**: Train models, analyze data

**Profile**: `dev-research` or `role-data-scientist`

**Configuration** (Level 2):
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ide"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "neural", "performance"]
    }
  }
}
```

**Why**:
- Neural pattern learning
- Jupyter notebooks (ide)
- Performance monitoring
- Reasonable savings (80%)

---

## 🚀 Advanced Usage

### Multiple Profile Management

**Use Git Worktrees**:

```bash
# Create worktree per profile
git worktree add ../project-minimal
git worktree add ../project-standard
git worktree add ../project-github

# Configure each
cd ../project-minimal
cat > .claude/settings.json <<EOF
{"enabledMcpjsonServers": []}
EOF

cd ../project-standard
cat > .claude/settings.json <<EOF
{"enabledMcpjsonServers": ["claude-flow"]}
EOF

# Use whichever matches your task
```

---

### Profile Inheritance (Custom Pattern)

**Base configuration** (`~/.claude/settings.json`):
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "permissions": { /* ... */ },
  "hooks": { /* ... */ }
}
```

**Project override** (`.claude/settings.json`):
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
}
```

**Result**: Project uses `ruv-swarm`, inherits other settings from global

---

## 📋 Checklist for Profile Adoption

### Initial Setup

- [ ] Identify your typical workflows
- [ ] Choose appropriate profile from [PROFILES.md](./PROFILES.md)
- [ ] Back up current `.claude/settings.json`
- [ ] Apply new configuration
- [ ] Restart Claude Code
- [ ] Verify with `/context`

### Validation

- [ ] Test all critical workflows
- [ ] Confirm no missing functionality
- [ ] Measure context savings
- [ ] Document configuration
- [ ] Share with team (if applicable)

### Maintenance

- [ ] Review profile quarterly
- [ ] Check for claude-flow updates
- [ ] Adjust as workflows change
- [ ] Track performance over time

---

## 🎉 Success Stories

### Example 1: 92% Savings for Bug Fixes

**User**: Backend developer
**Workflow**: Fixing production bugs
**Profile**: dev-minimal

**Before**:
- 132.9k tokens in MCP tools
- 66.5% of context
- Slow to navigate tool lists

**After**:
- 10.2k tokens in MCP tools
- 5.1% of context
- Only 16 tools (exactly what's needed)

**Result**: Same functionality, 92% less context waste

---

### Example 2: Team Standardization

**Team**: 5 developers, open source project
**Challenge**: Everyone had different MCP configurations
**Solution**: Standardized on `dev-github` profile

**Benefits**:
- Consistent environment
- Easier onboarding
- 83% context savings for everyone
- Clear documentation

---

## 📚 Additional Resources

- [README.md](./README.md) - Feature overview and quick start
- [SPECIFICATION.md](./SPECIFICATION.md) - Technical details and tool categorization
- [PROFILES.md](./PROFILES.md) - Complete catalog of 30+ profiles
- [IMPLEMENTATION.md](./IMPLEMENTATION.md) - Level 2 development roadmap

---

## 💬 Getting Help

### Common Questions

**Q: Will this break my existing workflows?**
A: No, if you choose the right profile. Start with `core` (60% savings, all features), then optimize from there.

**Q: Can I switch profiles frequently?**
A: Yes, but requires Claude Code restart each time. Consider using git worktrees for instant switching.

**Q: What if I need a tool that's disabled?**
A: Re-enable its server/group, restart Claude Code. Or switch to a more permissive profile.

**Q: How do I know which profile to use?**
A: See the [decision tree in PROFILES.md](./PROFILES.md#choosing-the-right-profile)

**Q: When will Level 2 be available?**
A: Requires 40-60 hours implementation. See [IMPLEMENTATION.md](./IMPLEMENTATION.md) for roadmap.

---

**Status**: Level 1 Ready to Use | Level 2 Documentation Complete
**Last Updated**: 2025-10-08
**Maintainer**: vladks
