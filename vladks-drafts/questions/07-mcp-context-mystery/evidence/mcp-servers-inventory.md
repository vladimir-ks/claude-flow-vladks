# MCP Servers Inventory

**Investigation**: 07-mcp-context-mystery
**Date**: 2025-10-08
**Status**: 🟢 Complete

---

## 📊 Summary

**Total MCP Tools Reported**: 216 tools from 5 servers
**Context Cost**: 132.9k tokens (66.5% of 200k limit)

---

## 🔌 MCP Servers Loaded

### Server 1: claude-flow (EXPLICIT)
- **Source**: `.claude/settings.json:113` + global npm package
- **Status**: ✅ Explicitly enabled
- **Tools**: 88 tools
- **Est. Tokens**: ~52.8k tokens
- **Purpose**: Claude-Flow orchestration, swarm coordination, neural features

**Tool Categories**:
- Swarm coordination (swarm_init, agent_spawn, task_orchestrate)
- Neural AI (neural_train, neural_predict, neural_patterns)
- Memory management (memory_usage, memory_persist, memory_namespace)
- GitHub integration (github_repo_analyze, github_pr_manage)
- Performance monitoring (performance_report, bottleneck_analyze)
- DAA (Dynamic Agent Architecture)
- Workflows (workflow_create, workflow_execute)

---

### Server 2: ruv-swarm (EXPLICIT)
- **Source**: `.claude/settings.json:113` + global/local package
- **Status**: ✅ Explicitly enabled
- **Tools**: 24 tools
- **Est. Tokens**: ~15.4k tokens
- **Purpose**: Enhanced swarm coordination and distributed agent management

**Tool Categories**:
- Swarm initialization and monitoring
- Agent lifecycle management
- Task orchestration
- Benchmark and performance
- Neural training and patterns
- DAA (Dynamic Adaptive Agents)

---

### Server 3: flow-nexus (AUTO-DISCOVERED)
- **Source**: ❓ Auto-discovered (global install or dependency)
- **Status**: ⚠️ NOT explicitly enabled
- **Tools**: 92 tools
- **Est. Tokens**: ~57k tokens
- **Purpose**: Cloud-based orchestration platform

**Tool Categories**:
- Swarm management (cloud-based)
- Neural network training (distributed)
- GitHub repository analysis
- Workflow automation with message queues
- Sandbox execution (E2B integration)
- Template deployment
- App store and challenges
- Authentication and user management
- Real-time subscriptions
- Storage management
- Payment and credit systems

**Note**: Many flow-nexus features require API/cloud access and may not be usable offline.

---

### Server 4: ide (AUTO-DISCOVERED)
- **Source**: ❓ Built-in or auto-discovered
- **Status**: ⚠️ NOT explicitly enabled
- **Tools**: 2 tools
- **Est. Tokens**: ~1.3k tokens
- **Purpose**: IDE integration features

**Tools**:
1. `getDiagnostics` - Get language diagnostics from VS Code
2. `executeCode` - Execute python code in Jupyter kernel

**Note**: Useful for notebook-based development.

---

### Server 5: agentic-payments (AUTO-DISCOVERED)
- **Source**: ❓ Auto-discovered from global/local package
- **Status**: ⚠️ NOT explicitly enabled
- **Tools**: 10 tools
- **Est. Tokens**: ~6.6k tokens
- **Purpose**: Blockchain-based agent payment systems

**Tools**:
1. `create_active_mandate` - Create active payment mandate
2. `sign_mandate` - Sign payment mandate
3. `verify_mandate` - Verify mandate signatures
4. `revoke_mandate` - Revoke payment mandate
5. `list_revocations` - List revoked mandates
6. `generate_agent_identity` - Generate agent cryptographic identity
7. `create_intent_mandate` - Create intent-based mandate
8. `create_cart_mandate` - Create cart-based mandate
9. `verify_consensus` - Verify multi-agent consensus
10. `get_mandate_info` - Get mandate information

**Note**: Specialized for agent-to-agent payment scenarios.

---

## 🗂️ Additional MCP Config Sources

### .roo/mcp.json (Roo Code Editor)
- **Servers**: 25+ configured
- **Status**: ❓ Unknown if loaded by Claude Code
- **Servers Include**:
  - supabase
  - composio_search
  - mem0
  - perplexityai
  - codeinterpreter
  - gmail, youtube, linkedin
  - hackernews, notion, slack
  - asana, trello, jira, zendesk
  - dropbox, box, onedrive, google_drive
  - calendar, outlook
  - salesforce, hubspot, airtable
  - clickup, monday
  - ... and 50+ more

**Impact**: If Claude Code auto-discovers `.roo/mcp.json`, this could explain massive context usage.

---

## 📈 Tool Categorization

### By Usage Necessity

#### Always Needed (Core - ~10 tools)
- `swarm_init` (coordination setup)
- `agent_spawn` (agent creation)
- `task_orchestrate` (task management)
- Basic memory operations
- Health check tools

#### Sometimes Useful (Optional - ~50 tools)
- Neural training features
- GitHub integration
- Advanced swarm topologies
- Performance benchmarking
- Workflow automation

#### Rarely Used (Experimental - ~100 tools)
- Cloud-only features (flow-nexus)
- Payment systems (agentic-payments)
- Specialized integrations
- Advanced DAA features
- Template marketplaces

#### Never Used (Unknown - ~56 tools)
- Tools from .roo/ if loaded
- Duplicate functionality
- Deprecated features

### By API Dependency

#### API-Free (Local - ~80 tools)
- claude-flow core tools
- ruv-swarm tools
- ide tools (local Jupyter)
- Basic memory and coordination

#### API-Dependent (Cloud - ~136 tools)
- flow-nexus cloud features
- Neural distributed training
- Sandbox execution
- Real-time subscriptions
- Storage/file management
- Payment systems

---

## 🎯 Optimization Targets

### Immediate Wins
1. **Disable flow-nexus**: -92 tools, -57k tokens (if not needed)
2. **Disable agentic-payments**: -10 tools, -6.6k tokens (if not needed)
3. **Keep claude-flow**: 88 tools (required for features)
4. **Keep ruv-swarm**: 24 tools (enhanced coordination)
5. **Keep ide**: 2 tools (useful for notebooks)

**Potential Savings**: -102 tools, -63.6k tokens (47.8% reduction)

### Profile-Based Loading

#### Minimal Profile
- **Servers**: None
- **Tools**: 0
- **Tokens**: 0
- **Use Case**: Basic coding without MCP

#### Development Profile
- **Servers**: claude-flow only
- **Tools**: 88
- **Tokens**: ~52.8k
- **Use Case**: Local development with swarm features

#### Full Profile
- **Servers**: All 5
- **Tools**: 216
- **Tokens**: ~132.9k
- **Use Case**: Advanced features, cloud integration

---

## 🔍 Unanswered Questions

1. **Are .roo/ tools actually loaded?**
   - Need to test: rename .roo/ and check /context

2. **Where is flow-nexus loaded from?**
   - Check: `npm list -g flow-nexus`
   - Check: project dependencies

3. **Are tools lazy-loaded or all loaded at startup?**
   - Need to: analyze Claude Code source
   - Test: monitor memory usage

4. **Is /context reporting accurate?**
   - Shows 132.9k tokens but tool works fine
   - May be reporting "available" not "loaded"

---

## 📝 Next Steps

1. [ ] Test removing `.roo/` directory
2. [ ] Measure actual token impact
3. [ ] Find where flow-nexus is loaded
4. [ ] Create minimal MCP configuration
5. [ ] Test API-free profile
6. [ ] Document optimization recommendations

---

**Last Updated**: 2025-10-08
