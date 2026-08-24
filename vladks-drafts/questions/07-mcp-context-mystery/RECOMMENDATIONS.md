# MCP Context Optimization Recommendations

**Investigation**: 07-mcp-context-mystery
**Date**: 2025-10-08
**Status**: ✅ Ready for Implementation

---

## 🎯 Executive Summary

**Problem**: 216 MCP tools consuming 132.9k tokens (66.5% of context)
**Root Cause**: Auto-discovery from multiple editor sources + unnecessary servers
**Solution**: Disable unused servers, create profile-based loading
**Impact**: Potential 50-80% context reduction without losing functionality

---

## 📊 Current State

```
Context Usage: 280k/200k tokens (140%)
├─ System prompt: 2.8k (1.4%)
├─ System tools: 16.4k (8.2%)
├─ Reserved: 45k (22.5%)
├─ MCP tools: 132.9k (66.5%) ⚠️ TARGET FOR OPTIMIZATION
├─ Custom agents: 2.8k (1.4%)
├─ Memory files: 5.4k (2.7%)
└─ Messages: 74.6k (37.3%)

MCP Servers:
├─ claude-flow: 88 tools (~52.8k tokens) ✅ KEEP
├─ ruv-swarm: 24 tools (~15.4k tokens) ✅ KEEP
├─ flow-nexus: 92 tools (~57k tokens) ⚠️ REVIEW
├─ ide: 2 tools (~1.3k tokens) ✅ KEEP
└─ agentic-payments: 10 tools (~6.6k tokens) ❌ DISABLE
```

---

## 🚀 Immediate Actions (Quick Wins)

### Action 1: Disable Unnecessary Servers

**Edit `.claude/settings.json:113`**:

```json
// BEFORE (current)
"enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]

// AFTER (optimized)
"enabledMcpjsonServers": ["claude-flow"]
```

**Expected Savings**:
- Removes ruv-swarm: -24 tools, -15.4k tokens
- But ruv-swarm is useful, so only disable if not needed

**Better Option - Disable flow-nexus and agentic-payments**:
Problem: These aren't in enabledMcpjsonServers, so they're auto-discovered.
Solution: Find their source and disable.

---

### Action 2: Investigate Auto-Discovered Servers

**Check where flow-nexus comes from**:
```bash
# Check global installs
npm list -g flow-nexus

# Check project dependencies
npm list flow-nexus

# Check for auto-discovery config
find ~ -name "*flow-nexus*" -o -name ".flow-nexus*" 2>/dev/null
```

**Check where agentic-payments comes from**:
```bash
npm list -g agentic-payments
npm list agentic-payments
```

**Disable them** once found.

---

### Action 3: Test .roo/ Directory Impact

**Experiment**:
```bash
# 1. Backup
mv .roo .roo.backup

# 2. Restart Claude Code
# (or just start new session)

# 3. Check context
/context

# 4. Compare MCP tools count
# Expected: Same 5 servers (not from .roo)

# 5. If no change, restore
mv .roo.backup .roo
```

**Goal**: Determine if .roo/mcp.json is loaded by Claude Code.

---

### Action 4: Add .roo/ to .gitignore

**Rationale**: .roo/ is editor-specific (Roo Code Editor), not project-specific.

**Edit `.gitignore`**:
```bash
echo ".roo/" >> .gitignore
echo ".cursor/" >> .gitignore  # While we're at it
```

---

## 🎨 Profile-Based MCP Configuration

### Create 3 Profiles

#### Profile 1: Minimal (No MCP)
**File**: `vladks/profiles/minimal.json`

```json
{
  "enabledMcpjsonServers": [],
  "description": "Minimal - No MCP servers, maximum context for conversations"
}
```

**Use Case**: Simple coding tasks, maximum conversation space
**Tokens**: 0 MCP tools
**Savings**: -132.9k tokens (100% reduction)

---

#### Profile 2: Development (claude-flow only)
**File**: `vladks/profiles/development.json`

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "description": "Development - Core claude-flow features for local work"
}
```

**Use Case**: Standard development with swarm features
**Tokens**: ~52.8k tokens (88 tools)
**Savings**: -80.1k tokens (60% reduction)

---

#### Profile 3: Full (All Useful Servers)
**File**: `vladks/profiles/full.json`

```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"],
  "description": "Full - All useful servers for advanced workflows"
}
```

**Use Case**: Complex projects, swarm coordination, advanced features
**Tokens**: ~68.2k tokens (112 tools)
**Savings**: -64.7k tokens (49% reduction)

**Note**: Still excludes flow-nexus (cloud), agentic-payments (blockchain)

---

## 🔧 Implementation Plan

### Phase 1: Investigation & Testing (1 hour)
1. ✅ Investigate MCP loading sources (DONE)
2. [ ] Test removing .roo/ directory
3. [ ] Find where flow-nexus is loaded
4. [ ] Find where agentic-payments is loaded
5. [ ] Measure actual token impact

### Phase 2: Quick Wins (30 minutes)
1. [ ] Add .roo/ to .gitignore
2. [ ] Disable flow-nexus (once found)
3. [ ] Disable agentic-payments (once found)
4. [ ] Test with minimal MCP config
5. [ ] Verify features still work

### Phase 3: Profile System (2-3 hours)
1. [ ] Create profile JSON schema
2. [ ] Implement profile loader
3. [ ] Create 3 profile presets
4. [ ] Add profile switcher command
5. [ ] Document usage

### Phase 4: Validation (1 hour)
1. [ ] Test each profile
2. [ ] Measure context savings
3. [ ] Verify no feature breakage
4. [ ] Document edge cases

---

## 📋 Testing Checklist

### Test 1: Baseline (Current State)
```bash
/context
# Note: MCP tools count and token usage
```

### Test 2: Minimal Config (No MCP)
```json
"enabledMcpjsonServers": []
```
```bash
/context
# Expected: 0 MCP tools, -132.9k tokens
```

### Test 3: Development Config (claude-flow only)
```json
"enabledMcpjsonServers": ["claude-flow"]
```
```bash
/context
# Expected: ~88 tools, ~52.8k tokens
# Savings: -80.1k tokens
```

### Test 4: Verify Features Work
- [ ] Spawn an agent with Task tool
- [ ] Test memory operations
- [ ] Test GitHub integration (if using)
- [ ] Test neural features (if using)

---

## 🎯 Expected Results

### Optimization Targets

| Configuration | MCP Tools | Token Usage | Savings | Features |
|--------------|-----------|-------------|---------|----------|
| Current | 216 | 132.9k | 0% | All |
| Minimal | 0 | 0k | 100% | Basic coding |
| Development | 88 | 52.8k | 60% | Full claude-flow |
| Full | 112 | 68.2k | 49% | Advanced swarm |
| Custom | Variable | Variable | Custom | Per-project |

---

## ⚠️ Risks & Mitigation

### Risk 1: Breaking Features
**Mitigation**: Test each profile, document what breaks

### Risk 2: Auto-Discovery Still Loading Servers
**Mitigation**: Find and disable auto-discovery mechanism

### Risk 3: Profile Switching Complexity
**Mitigation**: Create simple CLI command, clear documentation

---

## 📚 Documentation Needed

### For Users
1. **Profile Guide**: How to choose and switch profiles
2. **Feature Matrix**: What works with each profile
3. **Troubleshooting**: Common issues and fixes

### For Developers
1. **MCP Architecture**: How auto-discovery works
2. **Profile Schema**: How to create custom profiles
3. **Testing Guide**: How to validate configurations

---

## 🚦 Success Criteria

1. ✅ Context usage reduced by at least 50%
2. ✅ All essential features still work
3. ✅ Easy profile switching mechanism
4. ✅ Clear documentation
5. ✅ No performance degradation

---

## 📝 Next Steps

### Immediate (Do Now)
1. [ ] Test removing .roo/ directory
2. [ ] Find and disable flow-nexus, agentic-payments
3. [ ] Add .roo/ to .gitignore
4. [ ] Test minimal MCP configuration

### Short-Term (This Week)
1. [ ] Create profile system design
2. [ ] Implement profile loader
3. [ ] Create 3 profile presets
4. [ ] Document and test

### Long-Term (Future)
1. [ ] Contribute profile system upstream
2. [ ] Create profile marketplace
3. [ ] Auto-detection of needed MCP features
4. [ ] Lazy-loading MCP tools

---

**Conclusion**: We can achieve 50-60% context reduction by disabling unnecessary MCP servers without losing core functionality. Profile-based loading will provide flexibility for different use cases.

**Last Updated**: 2025-10-08
