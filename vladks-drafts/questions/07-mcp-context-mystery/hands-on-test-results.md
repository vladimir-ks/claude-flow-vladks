# Hands-On Test Results: /mcp Command Testing

**Date**: 2025-10-08 23:35
**Tester**: User (vladks)
**Method**: Interactive `/mcp` command in Claude Code
**Result**: ✅ Successful - Server disable/enable mechanism discovered

---

## 🧪 Test Summary

**What Happened**: User disabled `flow-nexus` and `agentic-payments` via `/mcp` command UI

**Key Discovery**: Modifies `~/.claude.json` by adding servers to `disabledMcpServers` array

**Result**: `.claude/settings.json` setting `enabledMcpjsonServers` is INEFFECTIVE - the real control is in `~/.claude.json`

---

## 📊 Configuration State After Test

```json
{
  "disabledMcpServers": ["agentic-payments", "flow-nexus"],
  "enabledMcpjsonServers": [],
  "mcpServers": {
    "claude-flow": {...},
    "ruv-swarm": {...},
    "flow-nexus": {...},
    "agentic-payments": {...}
  }
}
```

**Servers Now Loading**:
- ✅ claude-flow (52.8k tokens)
- ✅ ruv-swarm (15.4k tokens) ← Still loading despite not in .claude/settings.json!
- ❌ flow-nexus (disabled)
- ❌ agentic-payments (disabled)

**Total**: 68.2k tokens (112 tools) - **49% savings** from 132.9k

---

## 🔥 Critical Finding

**The `.claude/settings.json` "enabledMcpjsonServers" setting doesn't work!**

Evidence:
- Settings file says: `"enabledMcpjsonServers": ["claude-flow"]`
- But ruv-swarm loads anyway (not in disabled list)
- Real control: `disabledMcpServers` in `~/.claude.json`

---

See BREAKTHROUGH-DISCOVERY.md for full analysis and implications.
