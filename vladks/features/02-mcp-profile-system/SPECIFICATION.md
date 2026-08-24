# MCP Profile System - Technical Specification

**Feature**: MCP Profile System
**Version**: 1.0
**Status**: Level 1 Complete, Level 2 Specification
**Date**: 2025-10-08

---

## 📋 Executive Summary

This specification defines a profile-based MCP configuration system for claude-flow that enables 60-89% context reduction through selective tool loading.

### Key Metrics
- **Total Tools Analyzed**: 216 tools across 5 MCP servers
- **Servers Analyzed**: claude-flow, ruv-swarm, flow-nexus, ide, agentic-payments
- **Optional Tools**: 88% (191/216 tools)
- **Savings Potential**: 60-89% (80-120k tokens)

---

## 🎯 System Architecture

### Control Levels

#### Level 1: Server-Level Control (Current)
**Status**: ✅ Supported by Claude Code
**Configuration**: `.claude/settings.json`
**Granularity**: All-or-nothing per server
**Savings**: 60% (80k tokens)

```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

#### Level 2: Tool Group Control (Proposed)
**Status**: ⏳ Requires Implementation
**Configuration**: Extended `.claude/settings.json` schema
**Granularity**: Logical groups of related tools
**Savings**: 70-89% (93-118k tokens)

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

#### Level 3: Individual Tool Control (Future)
**Status**: 🔮 Future Consideration
**Granularity**: Per-tool enable/disable
**Savings**: 80-90% (maximum precision)
**Complexity**: High, likely overkill

---

## 📊 MCP Server Analysis

### Server 1: claude-flow (Core Orchestration)

**Token Cost**: 52.8k tokens (26.4% of context)
**Total Tools**: 88 tools
**Purpose**: Core swarm orchestration, local API-free
**Recommendation**: ✅ Essential - always enable

#### Tool Groups (8 groups)

| Group | Tools | Tokens | Priority | Usage |
|-------|-------|--------|----------|-------|
| core | 10 | 6.4k | ESSENTIAL | 100% |
| memory | 6 | 3.8k | HIGH | 80% |
| workflows | 8 | 5.1k | HIGH | 70% |
| github | 12 | 7.7k | OPTIONAL | 40% |
| neural | 10 | 6.4k | OPTIONAL | 20% |
| performance | 8 | 5.1k | OPTIONAL | 15% |
| daa | 10 | 6.4k | EXPERIMENTAL | 5% |
| hooks | 6 | 3.8k | OPTIONAL | 30% |

**Tool Group Details**:

**`core` (Essential - Never Disable)**
```javascript
// Swarm Coordination
swarm_init           // Initialize swarm topology
agent_spawn          // Spawn specialized agents
task_orchestrate     // Coordinate multi-agent tasks
swarm_status         // Monitor swarm health
agent_list           // List active agents
agent_metrics        // Agent performance metrics
task_status          // Task progress tracking
task_results         // Retrieve task outcomes
swarm_monitor        // Real-time monitoring
benchmark_run        // Performance benchmarking
```

**`memory` (High Priority - 80% of workflows)**
```javascript
memory_usage         // Query memory state
memory_persist       // Save data to memory
memory_namespace     // Organize memory by namespace
memory_export        // Export memory for backup
memory_import        // Import memory from file
session_restore      // Restore previous session
```

**`workflows` (High Priority - 70% of workflows)**
```javascript
workflow_create      // Define multi-step workflows
workflow_execute     // Run workflow
workflow_status      // Check workflow progress
workflow_template    // Save reusable workflows
workflow_pause       // Pause long-running workflow
workflow_resume      // Resume paused workflow
workflow_cancel      // Cancel workflow
workflow_list        // List all workflows
```

**`github` (Optional - GitHub projects only)**
```javascript
github_repo_analyze  // Analyze repository structure
github_pr_manage     // Create and manage PRs
github_issue_triage  // Auto-triage issues
github_code_review   // AI code review
github_swarm         // Coordinate GitHub workflows
pr_enhance           // Improve PR descriptions
issue_tracker        // Track issue progress
project_board_sync   // Sync with GitHub Projects
release_manager      // Manage releases
workflow_automation  // GitHub Actions integration
multi_repo_swarm     // Cross-repo coordination
repo_architect       // Repository structure optimization
```

**`neural` (Optional - Pattern learning)**
```javascript
neural_train         // Train pattern recognition
neural_predict       // Predict based on patterns
neural_patterns      // View learned patterns
neural_status        // Neural network status
pattern_match        // Match against patterns
pattern_evolve       // Evolve patterns over time
pattern_export       // Export trained patterns
pattern_import       // Import pattern library
neural_reset         // Reset neural state
neural_config        // Configure neural parameters
```

**`performance` (Optional - Optimization tasks)**
```javascript
performance_report   // Generate performance report
bottleneck_analyze   // Identify bottlenecks
benchmark_run        // Run benchmarks
metrics_collect      // Collect system metrics
health_check         // System health status
resource_monitor     // Monitor resource usage
optimization_suggest // Suggest optimizations
performance_compare  // Compare metrics over time
```

**`daa` (Experimental - Dynamic agents)**
```javascript
daa_spawn           // Spawn dynamic adaptive agent
daa_evolve          // Evolve agent capabilities
daa_topology        // Optimize agent topology
daa_optimize        // Self-optimization
daa_learn           // Learn from outcomes
daa_adapt           // Adapt to context
daa_status          // Dynamic agent status
daa_reset           // Reset adaptive state
daa_export          // Export learned behaviors
daa_import          // Import behaviors
```

**`hooks` (Optional - Event automation)**
```javascript
hooks_pre_task      // Pre-task hook execution
hooks_post_task     // Post-task hook execution
hooks_post_edit     // Post-edit hook execution
hooks_notify        // Notification hook
hooks_session_restore // Session restore hook
hooks_custom        // Custom hook execution
```

#### Dependencies
- **Orchestrator**: Requires `npx claude-flow@alpha start` running
- **API**: None (100% local)
- **External Services**: None

#### Optimization Potential
- **Minimum**: 24 tools (core + memory + workflows) → 15.3k tokens
- **Maximum**: 88 tools (all groups) → 52.8k tokens
- **Savings**: 37.5k tokens (71% of claude-flow)

---

### Server 2: ruv-swarm (Advanced Coordination)

**Token Cost**: 15.4k tokens (7.7% of context)
**Total Tools**: 24 tools
**Purpose**: Advanced swarm topologies and consensus
**Recommendation**: ❌ Disable by default (re-enable for complex systems)

#### Tool Groups (4 groups)

| Group | Tools | Tokens | Priority | Usage |
|-------|-------|--------|----------|-------|
| topology | 8 | 5.1k | CORE* | 100%** |
| consensus | 8 | 5.1k | OPTIONAL | 20% |
| performance | 6 | 3.8k | OPTIONAL | 15% |
| collective-intelligence | 2 | 1.3k | OPTIONAL | 10% |

\* Core if using ruv-swarm
\*\* Of ruv-swarm users

**Tool Group Details**:

**`topology` (Core for ruv-swarm users)**
```javascript
hierarchical_coordinator  // Queen-led hierarchical pattern
mesh_coordinator         // Peer-to-peer mesh network
adaptive_coordinator     // Dynamic topology switching
topology_optimizer       // Optimize swarm topology
byzantine_coordinator    // Byzantine fault tolerance
gossip_coordinator       // Gossip-based consensus
performance_benchmarker  // Benchmark topologies
collective_intelligence_coordinator // Hive mind coordination
```

**`consensus` (Advanced coordination)**
```javascript
raft_manager            // Raft consensus algorithm
crdt_synchronizer       // Conflict-free replicated data
quorum_manager          // Dynamic quorum management
security_manager        // Consensus security
consensus_monitor       // Monitor consensus health
fault_detection         // Detect Byzantine faults
leader_election         // Leader election protocols
state_synchronization   // Synchronize distributed state
```

**`performance` (Optimization)**
```javascript
performance_monitor     // Real-time performance tracking
topology_optimizer      // Optimize communication patterns
load_balancing         // Dynamic load balancing
resource_allocator     // Adaptive resource allocation
bottleneck_detector    // Identify coordination bottlenecks
benchmark_suite        // Comprehensive benchmarking
```

**`collective-intelligence` (Experimental)**
```javascript
swarm_memory_manager    // Distributed memory across hive
collective_decision     // Consensus-based decisions
```

#### Dependencies
- **claude-flow**: Extends claude-flow (requires it)
- **API**: None (100% local)

#### When to Enable
- Complex multi-agent systems
- Distributed consensus needed
- Byzantine fault tolerance required
- Advanced topology patterns

#### Optimization Potential
- **Minimum**: 8 tools (topology only) → 5.1k tokens
- **Maximum**: 24 tools (all groups) → 15.4k tokens
- **Savings**: 10.3k tokens (67% of ruv-swarm)

---

### Server 3: flow-nexus (Cloud Platform)

**Token Cost**: 57k tokens (28.5% of context)
**Total Tools**: 92 tools
**Purpose**: Cloud-based sandboxes, neural training, distributed features
**Recommendation**: ❌ Disable by default (100% API-dependent)

#### Tool Groups (9 groups)

| Group | Tools | Tokens | All Optional |
|-------|-------|--------|--------------|
| user-tools | 12 | 7.7k | YES (auth, storage) |
| swarm | 10 | 6.4k | YES (duplicates local) |
| sandboxes | 15 | 9.6k | YES (E2B cloud) |
| templates | 8 | 5.1k | YES (app store) |
| neural | 12 | 7.7k | YES (cloud training) |
| github | 10 | 6.4k | YES (duplicates local) |
| workflows | 8 | 5.1k | YES (duplicates local) |
| challenges | 10 | 6.4k | YES (gamification) |
| payments | 7 | 4.5k | YES (credit system) |

**Key Characteristics**:
- **100% API-dependent** (requires Flow Nexus account)
- **Duplicates local features** (swarm, github, workflows)
- **Cloud execution** (E2B sandboxes)
- **Paid features** (credits, neural training)

#### When to Enable
- Using Flow Nexus cloud platform
- Need cloud sandbox execution
- Distributed neural training
- Team collaboration features

#### Cost Analysis
- **Registration**: Required (`flow-nexus register`)
- **Login**: Required (`flow-nexus login`)
- **Credits**: Pay-as-you-go pricing
- **Free Tier**: Unknown

**Recommendation**: Disable unless actively using Flow Nexus platform.

---

### Server 4: ide (Jupyter Integration)

**Token Cost**: 1.3k tokens (0.7% of context)
**Total Tools**: 2 tools
**Purpose**: Jupyter notebook integration
**Recommendation**: ❌ Disable unless using notebooks

#### Tools

```javascript
getDiagnostics       // Get notebook diagnostics
executeCode          // Execute notebook code cells
```

#### When to Enable
- Data science workflows
- Jupyter notebook development
- Interactive Python/R coding

#### Optimization
- **Minimal impact** (only 1.3k tokens)
- Enable/disable based on need

---

### Server 5: agentic-payments (Blockchain)

**Token Cost**: 6.6k tokens (3.3% of context)
**Total Tools**: 10 tools
**Purpose**: Agent-to-agent cryptocurrency payments
**Recommendation**: ❌ Disable by default (<1% use case)

#### Tool Groups

**`payments` (Blockchain transactions)**
```javascript
wallet_create        // Create crypto wallet
wallet_balance       // Check wallet balance
payment_send         // Send payment
payment_receive      // Receive payment
payment_escrow       // Escrow smart contract
payment_release      // Release escrowed payment
payment_history      // Transaction history
gas_estimate         // Estimate gas fees
chain_status         // Blockchain status
market_price         // Cryptocurrency prices
```

#### When to Enable
- Agent-to-agent payments
- Blockchain integration
- Cryptocurrency workflows
- Decentralized coordination

#### Dependencies
- **Blockchain**: Ethereum, Polygon, or similar
- **Wallet**: Web3 wallet required
- **Gas Fees**: ETH/MATIC for transactions

**Recommendation**: Very niche use case - disable unless specifically needed.

---

## 🔧 Configuration Schema

### Level 1 Schema (Current)

```typescript
interface ClaudeSettings {
  // Server-level control
  enabledMcpjsonServers: string[];

  // Other settings...
  permissions?: {
    allow: string[];
    deny: string[];
  };
  hooks?: HooksConfig;
  env?: Record<string, string>;
}
```

**Example**:
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "permissions": {
    "allow": ["Bash", "Edit", "Write"],
    "deny": ["Bash(rm:*)"]
  }
}
```

---

### Level 2 Schema (Proposed)

```typescript
interface ClaudeSettings {
  // Level 1: Server-level control
  enabledMcpjsonServers: string[];

  // Level 2: Tool group control (NEW)
  mcpServerConfig?: {
    [serverName: string]: {
      // Inclusive approach (whitelist)
      toolGroups?: string[];

      // Exclusive approach (blacklist)
      disabledToolGroups?: string[];

      // Server-specific options
      serverOptions?: Record<string, any>;
    };
  };

  // Other settings...
  permissions?: PermissionsConfig;
  hooks?: HooksConfig;
  env?: Record<string, string>;
}
```

**Example**:
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"],
      "serverOptions": {
        "autoStart": true,
        "logLevel": "info"
      }
    }
  }
}
```

---

### Level 3 Schema (Future)

```typescript
interface MCPServerConfig {
  // Level 2: Tool groups
  toolGroups?: string[];
  disabledToolGroups?: string[];

  // Level 3: Individual tools (NEW)
  enabledTools?: string[];
  disabledTools?: string[];

  // Server options
  serverOptions?: {
    autoStart?: boolean;
    logLevel?: 'debug' | 'info' | 'warn' | 'error';
    timeout?: number;
  };
}
```

---

## 📈 Token Savings Analysis

### Baseline (All Servers Enabled)
```
claude-flow:         52.8k tokens (39.7%)
ruv-swarm:          15.4k tokens (11.6%)
flow-nexus:         57.0k tokens (42.9%)
ide:                 1.3k tokens (1.0%)
agentic-payments:    6.6k tokens (5.0%)
────────────────────────────────────
TOTAL:             132.9k tokens (100%)
```

### Level 1: Server Control

**Profile: minimal**
```json
{"enabledMcpjsonServers": []}
```
- Tools: 0
- Tokens: 0
- Savings: 132.9k (100%)

**Profile: core**
```json
{"enabledMcpjsonServers": ["claude-flow"]}
```
- Tools: 88
- Tokens: 52.8k
- Savings: 80.1k (60%)

**Profile: enhanced**
```json
{"enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]}
```
- Tools: 112
- Tokens: 68.2k
- Savings: 64.7k (49%)

**Profile: notebooks**
```json
{"enabledMcpjsonServers": ["claude-flow", "ide"]}
```
- Tools: 90
- Tokens: 54.1k
- Savings: 78.8k (59%)

---

### Level 2: Tool Group Control

**Profile: dev-minimal**
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory"]
    }
  }
}
```
- Tools: 16
- Tokens: 10.2k
- Savings: 122.7k (92%)

**Profile: dev-standard**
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
- Tools: 24
- Tokens: 15.3k
- Savings: 117.6k (88%)

**Profile: dev-github**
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
- Tools: 36
- Tokens: 23.0k
- Savings: 109.9k (83%)

**Profile: dev-ml**
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "neural", "performance"]
    }
  }
}
```
- Tools: 34
- Tokens: 21.7k
- Savings: 111.2k (84%)

---

## 🏗️ Implementation Requirements

### Phase 1: Server-Side Modification (Level 2)

**Location**: `claude-flow/src/mcp/server.ts`

**Required Changes**:

1. **Configuration Interface**
```typescript
interface MCPServerConfig {
  toolGroups?: string[];
  disabledToolGroups?: string[];
  serverOptions?: Record<string, any>;
}
```

2. **Tool Group Mapping**
```typescript
// tool-groups.json
{
  "core": ["swarm_init", "agent_spawn", "task_orchestrate", ...],
  "memory": ["memory_usage", "memory_persist", ...],
  "workflows": ["workflow_create", "workflow_execute", ...],
  // ... etc
}
```

3. **Filtering Logic**
```typescript
class MCPServer {
  private config: MCPServerConfig;
  private toolGroups: Record<string, string[]>;

  async registerTools() {
    const allTools = this.getAllToolDefinitions();
    let toolsToRegister = allTools;

    if (this.config.toolGroups) {
      toolsToRegister = allTools.filter(tool =>
        this.isToolInGroup(tool, this.config.toolGroups!)
      );
    }

    for (const tool of toolsToRegister) {
      this.toolRegistry.registerTool(tool);
    }
  }

  private isToolInGroup(tool: Tool, groups: string[]): boolean {
    for (const group of groups) {
      if (this.toolGroups[group]?.includes(tool.name)) {
        return true;
      }
    }
    return false;
  }
}
```

4. **Configuration Passing**
```bash
# Option A: Environment variable
CLAUDE_FLOW_TOOL_GROUPS="core,memory,workflows" npx claude-flow mcp start

# Option B: Config file
# .claude/claude-flow-config.json
{"toolGroups": ["core", "memory", "workflows"]}
```

**Effort Estimate**: 40-60 hours
- Design: 8 hours
- Implementation: 20-30 hours
- Testing: 8-12 hours
- Documentation: 4-8 hours

---

## 📋 Tool Dependency Graph

### Core Dependencies
```
core (required for everything)
  ├─→ workflows (depends on core)
  ├─→ github (depends on core)
  └─→ daa (depends on core + neural)

memory (independent)
  └─→ neural (depends on memory)

hooks (independent)
performance (independent)
```

### Cross-Server Dependencies
```
ruv-swarm
  └─→ requires claude-flow (core group minimum)

flow-nexus
  └─→ duplicates claude-flow features (can replace or supplement)

ide
  └─→ independent

agentic-payments
  └─→ independent
```

---

## 🎯 Profile Recommendations by Use Case

### Simple Bug Fix
**Profile**: `dev-minimal`
**Servers**: claude-flow
**Groups**: core, memory
**Tools**: 16
**Tokens**: 10.2k

### Feature Development
**Profile**: `dev-standard`
**Servers**: claude-flow
**Groups**: core, memory, workflows
**Tools**: 24
**Tokens**: 15.3k

### GitHub Automation
**Profile**: `dev-github`
**Servers**: claude-flow
**Groups**: core, memory, workflows, github
**Tools**: 36
**Tokens**: 23k

### ML/Data Science
**Profile**: `dev-ml`
**Servers**: claude-flow, ide
**Groups**: core, memory, neural, performance
**Tools**: 36
**Tokens**: 23k

### Complex Multi-Agent Systems
**Profile**: `advanced-swarm`
**Servers**: claude-flow, ruv-swarm
**Groups**: all claude-flow, topology + consensus
**Tools**: 104
**Tokens**: 63k

---

## ✅ Validation Criteria

### Implementation Success
- ✅ Tool groups can be configured via settings
- ✅ Only specified tools load into context
- ✅ Token reduction matches predictions
- ✅ No functionality loss for enabled tools
- ✅ MCP server starts faster with fewer tools

### Performance Metrics
- Token usage reduction: 60-89%
- MCP server startup time: 20-40% faster
- Context window freed: 80-120k tokens

---

**Specification Version**: 1.0
**Status**: Level 1 Complete, Level 2 Detailed
**Next Steps**: See [IMPLEMENTATION.md](./IMPLEMENTATION.md)
