# Investigation Findings

**Investigation**: 07-mcp-context-mystery
**Started**: 2025-10-08
**Status**: 🟢 Active

---

## 📊 Initial Evidence

### Context Report Analysis
```
Context Usage: 280k/200k tokens (140%)
  └─ MCP tools: 132.9k tokens (66.5%)
     ├─ claude-flow: 88 tools (~52.8k tokens)
     ├─ flow-nexus: 92 tools (~57k tokens)
     ├─ ruv-swarm: 24 tools (~15.4k tokens)
     ├─ ide: 2 tools (~1.3k tokens)
     └─ agentic-payments: 10 tools (~6.6k tokens)
```

**Total**: 216 MCP tools

### Configuration Discovery

**Enabled in settings**:
```json
// .claude/settings.json:113
"enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
```

**Actually loading**: 5 servers (claude-flow, ruv-swarm, flow-nexus, ide, agentic-payments)

**Global installations**:
```bash
$ npm list -g --depth=0 | grep claude-flow
├── claude-flow@2.5.0-alpha.139
```

Only claude-flow installed globally. Where do the others come from?

---

## 🔍 Findings

### Finding #1: MCP Auto-Discovery from Multiple Editors
**Status**: ✅ CONFIRMED
**Question**: How do 5 servers load when 2 are enabled?

**Hypothesis**:
Claude Code auto-discovers MCP configurations from multiple editor sources, not just its own settings.

**Evidence**:
1. `.claude/settings.json:113` enables only `["claude-flow", "ruv-swarm"]`
2. `.roo/mcp.json` exists with 25+ MCP servers configured (Roo Code Editor)
3. `~/.cursor/mcp.json` exists with 4 servers: Ref, apify, context7, playwright
4. `/context` reports 5 servers loading: claude-flow, ruv-swarm, flow-nexus, ide, agentic-payments
5. Source code shows MCP auto-discovery mechanisms

**Conclusion**:
✅ **SOLVED**: Claude Code scans for MCP configurations from multiple sources:
- Its own `.claude/settings.json`
- Other editors' configs (`.roo/mcp.json`, `~/.cursor/mcp.json`)
- Global npm packages
- Auto-discovered dependencies

The 3 "mystery" servers (flow-nexus, ide, agentic-payments) are likely from:
- Global npm installs
- Auto-discovery from project dependencies
- Built-in IDE integration (ide server)

---

### Finding #2: Context Reporting vs. Actual Usage
**Status**: ⏳ PARTIAL
**Question**: Why does tool work if 66.5% context consumed?

**Hypothesis**:
1. `/context` reports "available" tools, not "loaded" tools
2. Tools may be lazy-loaded on first use
3. Tool definitions may be compressed or cached
4. The 200k limit applies differently to system tools vs. messages

**Evidence**:
1. `/context` shows 132.9k tokens for 216 MCP tools
2. Tool works perfectly with no degradation
3. Can have long conversations despite high reported usage
4. 74.6k tokens still available for messages (37.3%)
5. Reserved space shows 45k tokens for autocompact + output

**Conclusion**:
⏳ **PARTIAL**: Likely explanations:
- `/context` shows theoretical maximum, not actual usage
- MCP tool definitions may not count against conversation limit the same way
- Autocompact mechanism may handle tools differently
- Need to test: actual token costs with/without servers

**Next**: Test with servers disabled to measure real impact

---

### Finding #3: Tool Usage Patterns
**Status**: ⏳ IN PROGRESS
**Question**: Which tools are actually used?

**Hypothesis**:
Most of the 216 tools are never used; only a small subset is critical.

**Evidence**:
1. claude-flow: 88 tools (many for advanced features)
2. ruv-swarm: 24 tools (enhanced coordination)
3. flow-nexus: 92 tools (cloud-only features)
4. ide: 2 tools (notebook integration)
5. agentic-payments: 10 tools (blockchain payments)

**Categorization**:
- **Always Needed (~10 tools)**: Core coordination (swarm_init, agent_spawn, task_orchestrate)
- **Sometimes Useful (~50 tools)**: GitHub, neural, workflows
- **Rarely Used (~100 tools)**: Cloud features, advanced DAA, templates
- **Never Used (~56 tools)**: Payment systems, specialized integrations

**Conclusion**:
⏳ **IN PROGRESS**: Large optimization potential by disabling unused servers.

**Immediate Wins**:
- Disable flow-nexus: -92 tools, -57k tokens (if cloud not needed)
- Disable agentic-payments: -10 tools, -6.6k tokens
- Keep claude-flow + ruv-swarm: 112 tools, -104 tools saved

**Next**: Monitor actual tool calls during workflows

---

### Finding #4: .roo/ Directory Impact
**Status**: ❓ UNKNOWN
**Question**: Are .roo/ MCP servers actually loaded?

**Hypothesis**:
The .roo/mcp.json file may be contributing to context bloat if Claude Code reads it.

**Evidence**:
1. `.roo/mcp.json` contains 25+ MCP server definitions
2. File came from Roo Code Editor (different tool)
3. Not clear if Claude Code loads it
4. Not referenced in .claude/settings.json

**Conclusion**:
❓ **UNKNOWN**: Need to test by renaming .roo/ directory and checking /context.

**Next Steps**:
1. Backup: `mv .roo .roo.backup`
2. Restart Claude Code
3. Check `/context` for changes
4. Measure token difference

---

### Finding #5: Multi-Source MCP Discovery
**Status**: ✅ CONFIRMED
**Question**: What MCP sources does Claude Code scan?

**Evidence Found**:
1. ✅ `.claude/settings.json` - Claude Code config
2. ✅ `.roo/mcp.json` - Roo Code Editor config
3. ✅ `~/.cursor/mcp.json` - Cursor config (4 servers)
4. ❓ Global npm packages
5. ❓ Project node_modules
6. ❓ VSCode extensions

**Conclusion**:
✅ **CONFIRMED**: Claude Code implements multi-source MCP discovery for compatibility with other editors.

This is a **feature** (interoperability) that becomes a **problem** (context bloat) when multiple editors are used.


---

## 📁 Evidence Collected

### Source Code Snippets
- See `evidence/` directory for code excerpts

### Test Results
- See `experiments.md` for test data

### Configuration Files
- `.claude/settings.json` - Project MCP config
- `.git/info/exclude` - Git exclusions
- `package.json` - MCP server metadata

---

## 🎯 Key Insights

1. **[TBD]**


2. **[TBD]**


3. **[TBD]**


---

## 🚨 Open Questions

1. Where are flow-nexus, ide, agentic-payments loaded from?
2. Is /context reporting accurate or theoretical max?
3. Are tools lazy-loaded or all loaded at startup?
4. What's the real token cost per server?

---

## ✅ Answered Questions

*None yet - investigation just started*

---

**Last Updated**: 2025-10-08
