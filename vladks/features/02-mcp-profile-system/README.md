# MCP Profile System - Context Optimization for Claude Flow

**Feature Status**: 📋 Specification Complete
**Implementation Status**: ⏳ Ready for Development
**Investigation**: Based on [Investigation 07](../../../vladks-drafts/questions/07-mcp-context-mystery/)
**Date**: 2025-10-08

---

## 🎯 Overview

The MCP Profile System enables **60-89% context reduction** in claude-flow by providing pre-configured profiles tailored to specific workflows. This optimization maintains full functionality while dramatically reducing token usage.

### Current Problem
- **216 MCP tools** consuming **132.9k tokens** (66.5% of context window)
- Only **20-40 tools** actually used in typical workflows
- **140-180 tools wasted** (~80% of loaded tools)

### Solution
Profile-based MCP configuration with two control levels:
1. **Level 1** (Available Now): Server-level enable/disable → 60% savings
2. **Level 2** (Needs Implementation): Tool group control → 70-89% savings

---

## ⚡ Quick Start - Immediate Savings

### Action 1: Disable Unnecessary Servers (0 effort, 60% savings)

**Edit** `.claude/settings.json`:
```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

**Result**:
- ❌ Removes `ruv-swarm` (15.4k tokens)
- ❌ Removes `flow-nexus` (57k tokens) if enabled
- ❌ Removes `agentic-payments` (6.6k tokens) if enabled
- ✅ Keeps `claude-flow` (52.8k tokens - core functionality)
- **Total Savings**: 80.1k tokens (60%)

### Action 2: Use Recommended Profile

Most developers need only:
```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

This provides:
- ✅ Swarm coordination
- ✅ Memory persistence
- ✅ Workflows
- ✅ GitHub integration
- ✅ All core features

---

## 📊 Profile Categories

### 1. Task-Based Profiles
- **minimal** - No MCP (100% savings)
- **dev-minimal** - Core + memory (92% savings)
- **dev-standard** - Core + memory + workflows (88% savings)
- **dev-github** - Standard + GitHub tools (83% savings)
- **dev-full** - All claude-flow features (60% savings)

### 2. Role-Based Profiles
- **backend-dev** - API development focused
- **frontend-dev** - UI/UX focused
- **data-scientist** - ML/analytics focused
- **devops** - CI/CD and infrastructure

### 3. Workflow-Based Profiles
- **debugging** - Minimal tools for bug fixes
- **feature-dev** - Standard development
- **integration** - Multi-service coordination

### 4. API-Based Profiles
- **offline** - No API dependencies (60% savings)
- **api-enabled** - Local + cloud features
- **cloud-full** - All servers enabled

See **[PROFILES.md](./PROFILES.md)** for complete catalog (30+ profiles).

---

## 🚀 Key Features

### Server-Level Control (Available Now)

**5 MCP Servers Analyzed**:

| Server | Tokens | Recommended | Why |
|--------|--------|-------------|-----|
| claude-flow | 52.8k | ✅ Enable | Core orchestration (API-free) |
| ruv-swarm | 15.4k | ❌ Disable | Advanced topologies only |
| flow-nexus | 57k | ❌ Disable | 100% API-dependent |
| ide | 1.3k | ❌ Disable | Jupyter notebooks only |
| agentic-payments | 6.6k | ❌ Disable | Blockchain (<1% use case) |

### Tool Group Control (Future - 40-60 hours)

**Configuration Schema** (Proposed):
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

**Result**:
- Only load 24 tools (instead of 88)
- Save 37.5k tokens (71% of claude-flow)
- Total savings: 117.6k tokens (88% of all MCP)

---

## 📋 Implementation Status

### ✅ Complete (Level 1)
- Server analysis for all 5 MCP servers
- 30+ ready-to-use server-level profiles
- Documentation and usage guides
- Profile switching mechanism (cf-profile script)

### ⏳ Pending (Level 2)
- Tool group filtering implementation (40-60 hours)
- MCP server modification for group control
- Enhanced cf-profile script
- Tool group mapping maintenance

See **[IMPLEMENTATION.md](./IMPLEMENTATION.md)** for roadmap.

---

## 📈 Impact Analysis

### Current State
- Total Tools: 216
- Total Tokens: 132.9k (66.5% of context)
- Actually Used: 20-40 tools (~20%)
- Wasted: 140-180 tools (~80%)

### With Level 1 (Server Control)
- Total Tools: 88 (claude-flow only)
- Total Tokens: 52.8k (26.4% of context)
- **Savings**: 80.1k tokens (60%)
- **Effort**: 0 hours ✅

### With Level 2 (Tool Groups)
- Total Tools: 16-50 (depending on profile)
- Total Tokens: 10-32k (5-16% of context)
- **Savings**: 100-120k tokens (75-90%)
- **Effort**: 40-60 hours ⏳

---

## 🎯 Recommended Actions

### Immediate (Do Today)
1. **Disable unnecessary servers**
   - Edit `.claude/settings.json`
   - Set `"enabledMcpjsonServers": ["claude-flow"]`
   - Restart Claude Code
   - Verify with `/context` command

2. **Test your workflow**
   - Check if you need ruv-swarm (advanced topologies)
   - Verify all needed features work
   - Measure actual savings

### Short-Term (1-2 Weeks)
3. **Implement tool group control** (optional)
   - Allocate 40-60 hours development time
   - Follow implementation roadmap
   - Test with real workflows
   - **Result**: 70-89% savings

### Long-Term (Optional)
4. **Contribute upstream**
   - Create PR for ruvnet/claude-flow
   - Share with community
   - Benefit all users

---

## 📚 Documentation

- **[SPECIFICATION.md](./SPECIFICATION.md)** - Complete technical specification
  - Tool categorization (216 tools analyzed)
  - Dependency mapping
  - Configuration schemas
  - Server analysis details

- **[PROFILES.md](./PROFILES.md)** - 30+ ready-to-use profiles
  - Task-based profiles
  - Role-based profiles
  - Workflow-based profiles
  - API-based profiles

- **[IMPLEMENTATION.md](./IMPLEMENTATION.md)** - Development roadmap
  - 3 implementation options analyzed
  - 40-60 hour roadmap (Level 2)
  - cf-profile script enhancements
  - Maintenance strategies

- **[USAGE.md](./USAGE.md)** - User guide with examples
  - Profile switching
  - Custom profile creation
  - Troubleshooting
  - Best practices

---

## 💡 Success Metrics

### Metrics to Track
1. **Token Usage**: Before vs After comparison
2. **Workflow Impact**: Functionality verification
3. **Startup Time**: MCP server initialization
4. **User Adoption**: Profile usage statistics

### Expected Outcomes
- ✅ 60-90% token reduction
- ✅ No loss of required functionality
- ✅ Faster MCP server startup
- ✅ Improved context efficiency

---

## 🔗 Related Resources

### Investigation Files
- [Investigation 07](../../../vladks-drafts/questions/07-mcp-context-mystery/) - Complete analysis
- [Investigation 05](../../../vladks-drafts/questions/05-mcp-server-analysis/) - API requirements

### Upstream Documentation
- [claude-flow GitHub](https://github.com/ruvnet/claude-flow)
- [MCP Protocol](https://modelcontextprotocol.io/)
- [Claude Code Documentation](https://docs.claude.com/claude-code)

---

## 🤝 Contributing

This is part of the vladks fork enhancements. To contribute:

1. Test profiles with your workflows
2. Report issues or suggestions
3. Share custom profile configurations
4. Contribute to Level 2 implementation

---

**Status**: ✅ Level 1 Ready for Use | ⏳ Level 2 Ready for Development
**Maintainer**: vladks
**Based on**: claude-flow by [rUv](https://github.com/ruvnet)
**Last Updated**: 2025-10-08
