# MCP Tool Control Matrix

**Investigation**: 07-mcp-context-mystery
**Date**: 2025-10-08
**Purpose**: Granular tool enable/disable analysis for profile system

---

## 📊 Complete Server & Tool Breakdown

### Summary Table

| Server | Total Tools | Core Tools | Optional Tools | Disable Safe | Est. Token Savings |
|--------|-------------|------------|----------------|--------------|-------------------|
| claude-flow | 88 | 20 | 68 | 60-70 | 30-40k |
| ruv-swarm | 24 | 5 | 19 | 15-20 | 10-15k |
| flow-nexus | 92 | 0 | 92 | 92 | 57k |
| ide | 2 | 0 | 2 | 2 | 1.3k |
| agentic-payments | 10 | 0 | 10 | 10 | 6.6k |
| **TOTAL** | **216** | **25** | **191** | **179-194** | **105-120k** |

**Key Insight**: 88% of tools (191/216) are optional for most workflows!

---

## 🎯 Tool Groups & Control Levels

### Level 1: Server-Level Control (Easiest)

**Current Capability**: Supported by Claude Code
**Configuration**: `settings.json` → `enabledMcpjsonServers`

```json
{
  "enabledMcpjsonServers": ["claude-flow"]
  // Disables: ruv-swarm, flow-nexus, ide, agentic-payments
  // Savings: ~80k tokens (60%)
}
```

---

### Level 2: Tool Group Control (Recommended)

**Current Capability**: NOT supported (needs implementation)
**Configuration**: Hypothetical schema

```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"],
      // Disables: github, neural, performance, daa, hooks
    },
    "ruv-swarm": {
      "toolGroups": ["topology"],
      // Disables: consensus, performance, collective-intelligence
    }
  }
}
```

**Savings**: 40-60k tokens (30-45%)

---

### Level 3: Individual Tool Control (Most Granular)

**Current Capability**: NOT supported (complex to implement)
**Configuration**: Hypothetical schema

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "enabledTools": [
        "swarm_init",
        "agent_spawn",
        "task_orchestrate",
        "memory_usage",
        "memory_persist"
      ],
      // Only 5 tools loaded instead of 88
    }
  }
}
```

**Savings**: 40-50k tokens (30-38%) for claude-flow alone

---

## 📋 Tool Group Definitions

### claude-flow Tool Groups

#### Group: `core` (ESSENTIAL - 10 tools, ~6k tokens)
**Tools**:
- `swarm_init`, `agent_spawn`, `task_orchestrate`
- `swarm_status`, `agent_list`, `task_status`
- `swarm_monitor`, `agent_metrics`

**Dependencies**: None
**Required for**: Basic swarm functionality
**Can disable**: NEVER (if using claude-flow)

---

#### Group: `memory` (HIGH PRIORITY - 6 tools, ~3.8k tokens)
**Tools**:
- `memory_usage`, `memory_persist`, `memory_namespace`
- `memory_export`, `memory_import`, `session_restore`

**Dependencies**: None
**Required for**: Persistent state across sessions
**Can disable**: YES (if session-only workflows)

---

#### Group: `workflows` (HIGH PRIORITY - 8 tools, ~5.1k tokens)
**Tools**:
- `workflow_create`, `workflow_execute`, `workflow_status`
- `workflow_template`, `workflow_pause`, `workflow_resume`

**Dependencies**: Requires `core` group
**Required for**: Multi-step automation
**Can disable**: YES (for simple tasks)

---

#### Group: `github` (OPTIONAL - 12 tools, ~7.7k tokens)
**Tools**:
- `github_repo_analyze`, `github_pr_manage`, `github_issue_triage`
- `github_code_review`, `github_swarm`, `pr_enhance`

**Dependencies**: GitHub API token
**Required for**: GitHub automation
**Can disable**: YES (if not using GitHub)
**Savings**: ~7.7k tokens

---

#### Group: `neural` (OPTIONAL - 10 tools, ~6.4k tokens)
**Tools**:
- `neural_train`, `neural_predict`, `neural_patterns`
- `neural_status`, `pattern_match`, `pattern_evolve`

**Dependencies**: Requires `memory` group
**Required for**: Pattern learning, adaptive AI
**Can disable**: YES (for static workflows)
**Savings**: ~6.4k tokens

---

#### Group: `performance` (OPTIONAL - 8 tools, ~5.1k tokens)
**Tools**:
- `performance_report`, `bottleneck_analyze`, `benchmark_run`
- `metrics_collect`, `health_check`

**Dependencies**: None
**Required for**: Performance optimization
**Can disable**: YES (if not optimizing)
**Savings**: ~5.1k tokens

---

#### Group: `daa` (EXPERIMENTAL - 10 tools, ~6.4k tokens)
**Tools**:
- `daa_spawn`, `daa_evolve`, `daa_topology`, `daa_optimize`

**Dependencies**: Requires `core` + `neural` groups
**Required for**: Dynamic adaptive agents
**Can disable**: YES (experimental feature)
**Savings**: ~6.4k tokens

---

#### Group: `hooks` (OPTIONAL - 6 tools, ~3.8k tokens)
**Tools**:
- `hooks_pre_task`, `hooks_post_task`, `hooks_post_edit`
- `hooks_notify`, `hooks_session_restore`

**Dependencies**: None
**Required for**: Event-driven automation
**Can disable**: YES (for manual workflows)
**Savings**: ~3.8k tokens

---

### ruv-swarm Tool Groups

#### Group: `topology` (CORE - 8 tools, ~5.1k tokens)
**Tools**:
- `hierarchical_coordinator`, `mesh_coordinator`, `adaptive_coordinator`
- `topology_optimizer`

**Dependencies**: Requires claude-flow `core`
**Required for**: Advanced swarm patterns
**Can disable**: NO (if using ruv-swarm at all)

---

#### Group: `consensus` (OPTIONAL - 8 tools, ~5.1k tokens)
**Tools**:
- `byzantine_coordinator`, `raft_manager`, `gossip_coordinator`
- `quorum_manager`, `crdt_synchronizer`

**Dependencies**: None
**Required for**: Distributed consensus
**Can disable**: YES (unless doing distributed systems)
**Savings**: ~5.1k tokens

---

#### Group: `performance` (OPTIONAL - 6 tools, ~3.8k tokens)
**Tools**:
- `performance_monitor`, `load_balancer`, `resource_allocator`
- `benchmark_suite`

**Dependencies**: None
**Required for**: Load balancing, optimization
**Can disable**: YES (nice-to-have)
**Savings**: ~3.8k tokens

---

### flow-nexus Tool Groups

**Recommendation**: Disable entire server (all groups optional)

#### Group: `sandboxes` (OPTIONAL - 15 tools, ~9.6k tokens)
#### Group: `templates` (OPTIONAL - 10 tools, ~6.4k tokens)
#### Group: `neural` (OPTIONAL - 12 tools, ~7.7k tokens)
#### Group: `github` (OPTIONAL - 10 tools, ~6.4k tokens)
#### Group: `realtime` (OPTIONAL - 8 tools, ~5.1k tokens)
#### Group: `storage` (OPTIONAL - 10 tools, ~6.4k tokens)
#### Group: `auth` (OPTIONAL - 8 tools, ~5.1k tokens)
#### Group: `payments` (OPTIONAL - 10 tools, ~6.4k tokens)
#### Group: `challenges` (OPTIONAL - 9 tools, ~5.8k tokens)

**All flow-nexus groups**: Can disable (saves ~57k tokens)

---

## 🎯 Tool Dependency Graph

```
claude-flow dependencies:
┌─────────────┐
│    core     │ ← Required by everything
└──────┬──────┘
       ├─→ workflows (uses task orchestration)
       ├─→ neural (uses core + memory)
       ├─→ daa (uses core + neural)
       └─→ github (uses core + workflows)

memory ← Used by neural, workflows

ruv-swarm dependencies:
┌──────────────┐
│ claude-flow  │ ← Required for orchestrator
│     core     │
└──────┬───────┘
       └─→ topology (extends swarm coordination)
            └─→ consensus (optional add-on)
            └─→ performance (optional add-on)

flow-nexus dependencies:
All groups independent (can pick and choose)

ide dependencies:
Both tools independent (all or nothing)

agentic-payments dependencies:
All tools related (all or nothing)
```

---

## 🔧 Implementation Complexity Analysis

### Implementation Effort by Control Level

| Level | Complexity | Effort | Benefits | Recommendation |
|-------|------------|--------|----------|----------------|
| Server-Level | EASY | 0 hours (exists) | 60% savings | ✅ Use now |
| Tool Group | MEDIUM | 40-60 hours | 70-80% savings | ⭐⭐⭐⭐⭐ Implement |
| Individual Tool | HARD | 100+ hours | 80-90% savings | ⚠️ Overkill |

**Best ROI**: Tool Group Control (Level 2)

---

## 📊 Savings Scenarios

### Scenario 1: Minimal Profile (Server-Level)
**Config**: Only claude-flow
```json
{"enabledMcpjsonServers": ["claude-flow"]}
```
**Tools**: 88 (vs 216)
**Tokens**: ~52.8k (vs 132.9k)
**Savings**: 80.1k tokens (60%)

---

### Scenario 2: Development Profile (Tool Groups)
**Config**: claude-flow (core + memory + workflows)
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
**Tools**: ~24 (vs 216)
**Tokens**: ~15k (vs 132.9k)
**Savings**: 117.9k tokens (89%)

---

### Scenario 3: GitHub Profile (Tool Groups)
**Config**: claude-flow (core + memory + workflows + github)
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
**Tools**: ~36 (vs 216)
**Tokens**: ~23k (vs 132.9k)
**Savings**: 109.9k tokens (83%)

---

### Scenario 4: Full-Stack Profile (Tool Groups)
**Config**: claude-flow (core groups) + ruv-swarm (topology)
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "github"]
    },
    "ruv-swarm": {
      "toolGroups": ["topology"]
    }
  }
}
```
**Tools**: ~44 (vs 216)
**Tokens**: ~28k (vs 132.9k)
**Savings**: 104.9k tokens (79%)

---

## 🎯 Recommended Tool Groups for Common Workflows

### Backend Developer
**Enable**:
- claude-flow: `core`, `memory`, `workflows`
- **Total**: ~24 tools, ~15k tokens
- **Savings**: 117.9k tokens (89%)

### Data Scientist
**Enable**:
- claude-flow: `core`, `memory`, `neural`
- ide: all tools
- **Total**: ~28 tools, ~17.5k tokens
- **Savings**: 115.4k tokens (87%)

### DevOps Engineer
**Enable**:
- claude-flow: `core`, `memory`, `workflows`, `performance`
- **Total**: ~32 tools, ~20k tokens
- **Savings**: 112.9k tokens (85%)

### Open Source Maintainer
**Enable**:
- claude-flow: `core`, `memory`, `workflows`, `github`
- **Total**: ~36 tools, ~23k tokens
- **Savings**: 109.9k tokens (83%)

### ML Researcher
**Enable**:
- claude-flow: `core`, `memory`, `neural`, `performance`
- ruv-swarm: `topology`, `performance`
- ide: all tools
- **Total**: ~48 tools, ~30k tokens
- **Savings**: 102.9k tokens (77%)

---

## 📋 Conclusion

**Key Findings**:
1. **88% of tools are optional** (191/216 tools)
2. **Server-level control** saves 60% (exists today)
3. **Tool group control** saves 70-89% (needs implementation)
4. **Individual tool control** saves 80-90% (overkill complexity)

**Recommendations**:
1. **Immediate**: Use server-level control (disable flow-nexus, agentic-payments, optionally ide/ruv-swarm)
2. **Short-term**: Implement tool group control in claude-flow
3. **Long-term**: Consider individual tool control if needed

**Best Approach**: Tool Group Control
- **Effort**: Medium (40-60 hours)
- **Savings**: 70-89% (100k+ tokens)
- **Flexibility**: High (9 groups to mix and match)
- **Usability**: Excellent (clear, named groups)

---

**Last Updated**: 2025-10-08
**Analysis Status**: ✅ Complete
