# MCP Profile System - Quick Start Guide

**Feature**: 02-mcp-profile-system
**Status**: Level 1 Ready (Server-level profiles)
**Date**: 2025-10-08

---

## 🚀 30-Second Quick Start

### Current State Check
```bash
# Check your current MCP configuration
cat .claude/settings.json | grep enabledMcpjsonServers
```

### Switch to Core Profile (Recommended)
```bash
# Use the switcher script
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh core

# Or manually edit .claude/settings.json
# Change line 110 to:
"enabledMcpjsonServers": ["claude-flow"]
```

### Restart Claude Code
```
Cmd+Q (quit completely)
Reopen Claude Code
```

### Verify Savings
```
Run /context in Claude Code
Check "MCP tools" line
```

**Expected**: ~52.8k tokens (vs 132.9k before) = 60% savings ✅

---

## 📊 Your Current Configuration

### What You Have Now
**File**: `.claude/settings.json:110`
```json
"enabledMcpjsonServers": ["claude-flow"]
```

**Analysis**:
- ✅ Already optimized!
- ✅ Only claude-flow enabled
- ✅ ~60% context savings vs. full configuration
- ⚠️ But if `/context` shows 5 servers, investigate why

### Why You Might See 5 Servers

**Possible causes**:
1. **Auto-discovery from .roo/**: Roo Code Editor MCP configs
2. **Auto-discovery from .cursor/**: Cursor IDE MCP configs
3. **Global Claude Code configs**: ~/.config/claude-code/
4. **npm global installs**: flow-nexus, agentic-payments

**Action**: Check for auto-discovered configs (see hands-on test guide)

---

## 🎯 Choose Your Profile

### Profile 1: minimal (100% savings)
**Best for**: Simple tasks, maximum conversation space

```bash
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh minimal
```

**Pros**: Zero MCP tools, fastest startup
**Cons**: No swarm coordination, no memory persistence

---

### Profile 2: core (60% savings) ⭐ Recommended
**Best for**: Standard development, local-only features

```bash
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh core
```

**Pros**: All core features, API-free, 88 tools
**Cons**: No advanced topologies, no Jupyter

---

### Profile 3: enhanced (49% savings)
**Best for**: Complex systems, advanced topologies

```bash
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh enhanced
```

**Pros**: 112 tools, mesh/hierarchical topologies, consensus
**Cons**: Slightly slower startup

---

### Profile 4: notebooks (59% savings)
**Best for**: Data science, Jupyter workflows

```bash
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh notebooks
```

**Pros**: Jupyter integration, neural features
**Cons**: Requires Jupyter kernel running

---

### Profile 5: offline (85% savings)
**Best for**: No API access, maximum cost control

```bash
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh offline
```

**Pros**: 100% offline, zero API costs
**Cons**: Level 2 profile (requires future implementation)

---

## 🔧 Manual Profile Switching

### Method 1: Use the Script (Easiest)
```bash
# List available profiles
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh list

# Switch to a profile
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh core

# Show current config
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh current
```

### Method 2: Manual Edit
```bash
# Edit settings.json
vim .claude/settings.json

# Change line 110:
"enabledMcpjsonServers": ["claude-flow"]  # for core profile
"enabledMcpjsonServers": []               # for minimal profile
"enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]  # for enhanced

# Save and restart Claude Code
```

---

## ✅ Verification Steps

### Step 1: Check Current Profile
```bash
# Show current MCP configuration
jq '.enabledMcpjsonServers' .claude/settings.json
```

### Step 2: Restart Claude Code
```
Quit Claude Code completely (Cmd+Q on macOS)
Reopen Claude Code
```

### Step 3: Verify in Claude Code
```
Run: /context
Look for: "MCP tools: X tokens"
Compare to expectations
```

### Step 4: Test Functionality
```
Try spawning an agent (if using core/enhanced profile)
Verify file operations still work
Check that expected features are available
```

---

## 📊 Expected Results by Profile

### Minimal Profile
```
MCP servers: 0
MCP tools: 0 tools
Token usage: 0 tokens
Savings: 100% (132.9k tokens freed)
```

### Core Profile (Current Recommended)
```
MCP servers: 1 (claude-flow)
MCP tools: 88 tools
Token usage: ~52.8k tokens
Savings: 60% (80.1k tokens freed)
```

### Enhanced Profile
```
MCP servers: 2 (claude-flow, ruv-swarm)
MCP tools: 112 tools
Token usage: ~68.2k tokens
Savings: 49% (64.7k tokens freed)
```

### Notebooks Profile
```
MCP servers: 2 (claude-flow, ide)
MCP tools: 90 tools
Token usage: ~54.1k tokens
Savings: 59% (78.8k tokens freed)
```

---

## ⚠️ Troubleshooting

### Problem: /context still shows 5 servers after switching
**Cause**: Auto-discovery from other editor configs

**Solution**:
```bash
# Check for .roo/ directory
ls -la .roo/
# If exists: mv .roo/ .roo.backup

# Check for .cursor/ directory
ls -la .cursor/
# If exists and has MCP configs, review and remove

# Restart Claude Code
```

### Problem: Features missing after switching to minimal
**Expected**: Minimal profile has NO MCP features

**Solution**: Switch to core profile for basic swarm features:
```bash
./vladks/features/02-mcp-profile-system/bin/switch-profile.sh core
```

### Problem: Script says "jq not found"
**Cause**: jq JSON processor not installed

**Solution**:
```bash
# macOS
brew install jq

# Linux (Ubuntu/Debian)
sudo apt install jq

# Linux (Fedora/RHEL)
sudo dnf install jq
```

---

## 🎯 Recommended Workflow

### For Most Users (Start Here)
1. Use **core** profile by default
2. Switch to **minimal** for simple tasks
3. Switch to **enhanced** only when needed

### For Data Scientists
1. Use **notebooks** profile
2. Keep Jupyter kernel running
3. Switch to **core** for non-notebook work

### For Cost-Conscious Users
1. Use **minimal** by default
2. Switch to **core** only when swarm needed
3. Monitor actual savings with `/context`

---

## 📚 Next Steps

### After Switching Profiles
1. Run `/context` to verify savings
2. Test your typical workflow
3. Document any issues in `hands-on-test-results.md`

### For Level 2 (Tool Groups)
- See SPECIFICATION.md for tool group details
- See IMPLEMENTATION.md for development plan
- Estimated: 40-60 hours implementation
- Expected: 70-89% savings (vs 60% now)

---

## 💡 Pro Tips

### Tip 1: Profile Per Project
Create `.claude/settings.local.json` per project:
```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

### Tip 2: Git Worktree Integration
Auto-switch profiles based on branch (see profile-configurations.md)

### Tip 3: Monitor Savings
Keep a log of `/context` output before/after profile changes

### Tip 4: Start Minimal
Begin with minimal profile, add servers only as needed

---

## 🆘 Getting Help

### Documentation
- Full spec: `SPECIFICATION.md`
- All profiles: `profile-configurations.md`
- Implementation plan: `IMPLEMENTATION.md`

### Investigation Files
- MCP analysis: `../../vladks-drafts/questions/07-mcp-context-mystery/`
- Profile research: `../../vladks-drafts/questions/04-profile-system/`

### Testing
- Hands-on guide: `../../vladks-drafts/questions/07-mcp-context-mystery/hands-on-test-results.md`

---

**Quick Start Complete!** 🎉

You should now have:
- ✅ Current configuration understood
- ✅ Profile selected and switched
- ✅ Claude Code restarted
- ✅ Savings verified

**Recommended**: Run `/context` now and compare to expected results!
