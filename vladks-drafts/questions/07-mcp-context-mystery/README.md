# Investigation 07: MCP Context Mystery

**Status**: 🟢 Active Investigation
**Created**: 2025-10-08
**Priority**: High (Foundational Understanding)

---

## 🎯 Investigation Goal

**Primary Mystery**: The `/context` command reports MCP tools consuming 132.9k tokens (66.5% of 200k context), yet Claude Code works perfectly fine. Why?

**Secondary Questions**:
1. How are 5 MCP servers loading when only 2 are enabled in settings?
2. Which of the 216 MCP tools are actually necessary vs. nice-to-have?
3. Is context reporting accurate or misleading?
4. How does MCP tool loading actually work (eager vs. lazy)?
5. What's the real context cost of MCP servers?

---

## 🔍 The Mystery

### Evidence A: Context Report Shows High Usage
```
MCP tools: 132.9k tokens (66.5%)
- 216 total tools from 5 servers
- claude-flow: 88 tools
- flow-nexus: 92 tools
- ruv-swarm: 24 tools
- ide: 2 tools
- agentic-payments: 10 tools
```

### Evidence B: Tool Works Fine
- No performance degradation
- No context overflow errors
- Can still have long conversations
- 74.6k tokens available for messages

### Evidence C: Only 2 Servers Enabled
```json
// .claude/settings.json:113
"enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
```

But 5 servers are loading! Where do flow-nexus, ide, and agentic-payments come from?

---

## 📋 Investigation Plan

### Phase 1: Source Code Analysis
- [ ] Find MCP server loading code in Claude Code
- [ ] Understand how `/context` calculates token usage
- [ ] Locate tool enumeration logic
- [ ] Find context management and autocompact code
- [ ] Trace server auto-discovery mechanism

### Phase 2: Configuration Analysis
- [ ] Map all MCP server configurations
- [ ] Trace how each of 5 servers gets loaded
- [ ] Identify auto-discovery vs. explicit config
- [ ] Test disabling servers one by one

### Phase 3: Tool Inventory
- [ ] Categorize all 216 tools by purpose
- [ ] Identify which tools are actually called
- [ ] Separate "always needed" from "sometimes useful"
- [ ] Document dependencies between tools

### Phase 4: Context Testing
- [ ] Measure actual token costs
- [ ] Test with 0, 1, 2, 3, 4, 5 servers
- [ ] Monitor real context usage during session
- [ ] Validate `/context` reporting accuracy

### Phase 5: Optimization Design
- [ ] Create minimal viable configuration
- [ ] Design profile-based MCP loading
- [ ] Plan lazy-load mechanism if needed
- [ ] Document best practices

---

## 📁 Investigation Files

- `README.md` - This file (investigation charter)
- `questions.md` - All questions to answer
- `findings.md` - What we discover (updated as we learn)
- `experiments.md` - Tests and their results
- `evidence/` - Code snippets, outputs, screenshots

---

## 🎯 Success Criteria

**We'll know we succeeded when we can answer**:
1. ✅ Why context shows 132.9k but tool works fine
2. ✅ How 5 servers load when 2 are enabled
3. ✅ Which tools are actually needed
4. ✅ Real vs. reported context costs
5. ✅ How to optimize without breaking functionality

---

## 📊 Current Status

**Phase**: 5 - Optimization Design (In Progress)
**Completed**: 4/5 phases
**Findings**: ✅ Major mysteries SOLVED! See `findings.md`
**Experiments**: See `experiments.md`
**Recommendations**: ✅ See `RECOMMENDATIONS.md`

### Investigation Summary

✅ **Primary Mystery SOLVED**: Claude Code auto-discovers MCP configs from multiple editor sources (.roo/, .cursor/, etc.), loading 5 servers when only 2 explicitly enabled.

✅ **Secondary Mystery PARTIAL**: /context likely reports "available" tools vs. "loaded", explaining why tool works despite 66.5% reported usage.

✅ **Optimization Path CLEAR**: Can reduce 50-80% context by disabling unnecessary servers (flow-nexus, agentic-payments) via profile-based loading.

---

**Last Updated**: 2025-10-08
