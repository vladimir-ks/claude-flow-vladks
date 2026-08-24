# Command Registration Analysis

**Investigation**: 04-profile-system
**Date**: 2025-10-08
**Source**: `src/cli/command-registry.js`

---

## 🎯 Key Findings

### How Commands Are Registered

**1. Command Registry Pattern**
```javascript
// Map-based registry
export const commandRegistry = new Map();

// Registration function
export function registerCommand(name, command) {
  commandRegistry.set(name, {
    handler: command.handler,
    description: command.description || 'No description available',
    usage: command.usage || `${name} [options]`,
    examples: command.examples || [],
    hidden: command.hidden || false,
  });
}
```

**2. Core Commands Registration**
```javascript
export function registerCoreCommands() {
  commandRegistry.set('init', { handler: initCommand, ... });
  commandRegistry.set('start', { handler: startCommand, ... });
  commandRegistry.set('memory', { handler: memoryCommand, ... });
  commandRegistry.set('sparc', { handler: sparcCommand, ... });
  // ... 40+ commands
}

// Auto-registration on module load
registerCoreCommands();
```

### Command Count
**Total Commands Registered**: ~40 commands
- Core: init, start, memory, sparc, agent, task, config, status
- Advanced: swarm, hive-mind, github, mcp, monitor
- Neural: training, neural, goal, verify
- Specialized: hooks, automation, coordination

---

## 🔍 Command Context Impact

### Slash Commands in Claude Code

**Important Discovery**: These are NOT the slash commands in Claude Code!

**These are claude-flow CLI commands**:
```bash
npx claude-flow init
npx claude-flow start
npx claude-flow swarm "task"
```

**Slash commands are in .claude/commands/**:
```bash
.claude/commands/
├── commit.md
├── review.md
├── test.md
etc.
```

### Context Cost Analysis

**CLI commands** (command-registry.js):
- NOT loaded into Claude Code context
- Only available via `npx claude-flow <command>`
- Zero context impact

**Slash commands** (.claude/commands/*.md):
- Loaded by Claude Code
- Context cost: Unknown (need to check /context)
- Controlled by Claude Code, not claude-flow

---

## 📋 Slash Command System (Claude Code)

### Where Slash Commands Are Defined

**Location**: `.claude/commands/`
**Format**: Markdown files with frontmatter

Example:
```markdown
---
name: commit
description: Create a git commit with AI-generated message
---
# Commit Command

[Command implementation]
```

### How They're Loaded

**By Claude Code itself**, not claude-flow:
1. Claude Code scans `.claude/commands/` directory
2. Reads markdown files
3. Registers as slash commands (e.g., `/commit`)
4. Loads into context window

### Context Impact

From Investigation 07 findings:
- **Custom agents**: 2.8k tokens (includes .claude/agents/)
- **Slash commands**: Likely part of "Custom agents" or separate

**Need to verify**: Check if slash commands appear in `/context` output

---

## 🔧 Profile System Integration

### For CLI Commands (claude-flow)
**No action needed** - these don't affect context

### For Slash Commands (.claude/commands/)

**Option 1: Profile-Based Command Directory**
```bash
.claude/commands/              # Default commands
.claude/commands-minimal/      # Minimal profile
.claude/commands-full/         # Full profile

# Switch via symlink or config
```

**Option 2: Frontmatter Filtering**
```yaml
---
name: commit
profiles: [minimal, core, full]  # Available in these profiles
---
```

**Option 3: Environment Variable**
```bash
export CLAUDE_CODE_PROFILE=minimal
# Claude Code reads this and filters commands
```

---

## 🎯 Recommendations

### Investigation Findings

1. **CLI Command Registry** (command-registry.js)
   - ✅ No context impact
   - ✅ No profile filtering needed
   - ✅ Already well-organized

2. **Slash Commands** (.claude/commands/)
   - ⚠️ Context impact unknown
   - ⚠️ Controlled by Claude Code, not claude-flow
   - ⚠️ Need hands-on testing to verify cost

### For MCP Profile System

**Priority**: LOW
- MCP tools are 132.9k tokens (66.5%)
- Custom agents are 2.8k tokens (1.4%)
- Slash commands likely < 5k tokens

**Recommendation**:
1. Focus on MCP tool groups (Phase 1)
2. Test slash command context cost (Phase 3)
3. Add slash command filtering if needed (Phase 4)

### Implementation Approach

**If slash command filtering is needed**:
1. Create profile-specific `.claude/commands-{profile}/` directories
2. Symlink or copy commands based on active profile
3. Or: Modify Claude Code to read profile config (upstream contribution)

**For now**:
- Defer slash command optimization
- MCP tools are the real context hog

---

## 📊 Command Categories

### CLI Commands by Category

**Core Operations** (8 commands):
- init, start, status, config, mcp, monitor, memory, task

**Swarm Coordination** (5 commands):
- swarm, hive-mind, agent, coordination, swarm-metrics

**SPARC Methodology** (2 commands):
- sparc, maestro

**Neural & Training** (5 commands):
- neural, goal, training, verify-train, train-pipeline

**GitHub Integration** (1 command):
- github

**Specialized** (10 commands):
- hooks, automation, analysis, verify, truth, pair, stream-chain, hive, batch, hook-safety

**Optimization** (3 commands):
- memory-consolidate, hive-mind-optimize, fix-hook-variables

---

## ✅ Conclusions

### CLI Commands
- No context impact
- Well-organized registry pattern
- No profile filtering needed

### Slash Commands
- Separate from CLI commands
- Controlled by Claude Code
- Unknown context cost (need testing)
- Low priority for optimization

### Profile System
- Focus on MCP tools (primary)
- Slash commands are secondary
- Can be addressed in Phase 2-3

---

**Analysis Complete**: 2025-10-08
**Impact**: Zero for CLI, Unknown for slash commands
**Recommendation**: Defer until after MCP optimization
