# Research Brief: claude-flow Context Optimization

**Investigation**: 07-mcp-context-mystery
**Date**: 2025-10-08
**Scope**: claude-flow v2.5.0-alpha.131 ONLY (not generic MCP)
**Priority**: First validate if problem exists, then find solutions

---

## 🚨 This is About claude-flow Specifically

**We are investigating claude-flow**, not generic MCP optimization.

**Focus ONLY on**:
- ruvnet/claude-flow repository and ecosystem
- claude-flow community solutions
- CLI tools that work with claude-flow
- claude-flow v2.5.0-alpha.131 compatibility

**Ignore**:
- Generic MCP optimization
- Other MCP servers' approaches
- Theoretical MCP protocol improvements

---

## 🎯 Research Objective

### Step 1: Validate the Problem (ANSWER FIRST!)

**Question**: Is this actually a problem for claude-flow users?

**Our situation**:
- `/context` reports 216 tools consuming 132.9k tokens (66.5%)
- But everything works perfectly fine
- No performance issues, no errors, long conversations work

**We need to confirm**:
1. Do claude-flow users report context issues in practice?
2. Is `/context` reporting accurate or misleading?
3. Is anyone in claude-flow community working around this?

**Search**:
```
repo:ruvnet/claude-flow is:issue "context"
repo:ruvnet/claude-flow is:issue "too many tools"
"claude-flow" "context overflow"
```

**Decision point**:
- ✅ Problem confirmed → Continue to Step 2
- ❌ No problem found → Stop, document findings

---

### Step 2: Find Solutions (ONLY if problem confirmed)

**What we're looking for**:

1. **CLI Tools** (HIGH PRIORITY)
   - Tools that switch claude-flow profiles
   - Scripts managing `.claude/settings.json`
   - Git worktree integration
   ```bash
   # Looking for commands like:
   claude-flow profile use minimal
   claude-flow profile use dev
   ```

2. **claude-flow Community Solutions**
   - Profile systems in claude-flow or forks
   - Configuration management approaches
   - Selective tool loading implementations

3. **Implementation Guidance**
   - How claude-flow loads tools (code analysis)
   - Where to add profile logic
   - Examples from claude-flow forks

---

## 📋 Our Current Setup

**Environment**:
- claude-flow v2.5.0-alpha.131
- Claude Code latest (2025-10-08)
- macOS, Node.js v24.7.0

**Configuration** (`.claude/settings.json`):
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
}
```

**What's loading**:
- claude-flow: 88 tools (~52.8k tokens)
- ruv-swarm: 24 tools (~15.4k tokens)
- flow-nexus: 92 tools (~57k tokens) - auto-discovered from `.roo/`
- ide: 2 tools (~1.3k tokens) - auto-discovered
- agentic-payments: 10 tools (~6.6k tokens) - auto-discovered

**Total**: 216 tools, 132.9k tokens (but only ~20-40 actually used)

**Key insight**: System works fine despite reported high usage

---

## 🔍 Search Strategy

### Priority Order

1. **ruvnet/claude-flow Issues** (validate problem)
   ```
   repo:ruvnet/claude-flow is:issue "context"
   repo:ruvnet/claude-flow is:issue "enabledMcpjsonServers"
   ```

2. **CLI Tools** (find existing solutions)
   ```
   "claude-flow" "cli" "profile"
   ".claude/settings.json" "management"
   npm search "claude-flow config"
   ```

3. **claude-flow Forks** (community enhancements)
   ```
   forks:ruvnet/claude-flow "profile"
   forks:ruvnet/claude-flow "optimization"
   ```

4. **claude-flow PRs** (proposed solutions)
   ```
   repo:ruvnet/claude-flow is:pr "profile"
   repo:ruvnet/claude-flow is:pr "selective"
   ```

---

## 📊 Desired Outputs

### Output 1: Problem Validation (REQUIRED FIRST)
**Verdict**: YES / NO / UNCLEAR
**Evidence**: Links to issues, user complaints, or absence thereof
**Decision**: Proceed with solutions OR Stop here

### Output 2: CLI Tools Catalog (if problem confirmed)
List of tools/scripts with:
- Name and installation
- Usage example
- claude-flow v2.5 compatibility
- Source/repository

### Output 3: Implementation Guide (if problem confirmed)
- Best solution for claude-flow v2.5
- Step-by-step implementation
- Code examples from claude-flow
- Testing strategy

### Output 4: Ready-to-Use Solution (if applicable)
- Working CLI tool or script
- Profile configurations
- Installation instructions

---

## 🎯 Success Criteria

**Critical**: Answer "Is this actually a problem?" with clear evidence

**If problem confirmed**, provide:
1. CLI tool for switching claude-flow profiles (preferred)
2. OR implementation guide for building one
3. Compatible with claude-flow v2.5.0-alpha.131
4. Usable with git worktrees

---

## 📁 Context Files (for reference)

Investigation files in `vladks-drafts/questions/07-mcp-context-mystery/`:
- `THE-REAL-TRUTH.md` - MCP architecture explained
- `CRITICAL-FINDINGS.md` - All tools require orchestrator
- `HOW-MCP-TOOLS-WORK.md` - Tool loading mechanics
- `evidence/mcp-servers-inventory.md` - Complete tool catalog

**Key insight**: MCP is already optimized for execution. Optimization target is reducing number of loaded tool SCHEMAS, not changing how they execute.

---

**Research Brief Prepared**: 2025-10-08
**For**: Research agent
**Estimated Research Time**: 2-4 hours

---

## Special Instructions

1. **Start with problem validation** - don't assume it's a problem
2. **Focus on claude-flow ecosystem only** - ignore generic MCP
3. **Prioritize CLI tools** - that's what we want most
4. **Check claude-flow forks** - community may have solved this
5. **Version compatibility** - must work with v2.5.0-alpha.131
6. **Provide links** - to all sources, issues, tools found

**END OF RESEARCH BRIEF**
