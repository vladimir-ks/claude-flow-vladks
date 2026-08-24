# Architecture Overview: Swarm & Hive Systems

This document provides a comprehensive view of how claude-flow's swarm and hive systems are structured and how components interact.

---

## 🏗️ System Architecture

```mermaid
graph TB
    User[👤 User] -->|npx claude-flow swarm| CLI[📟 CLI Entry Point]
    User -->|npx claude-flow hive| CLI

    CLI --> SwarmCmd[🐝 Swarm Command Handler]
    CLI --> HiveCmd[🏛️ Hive Command Handler]

    SwarmCmd --> Coordinator[🎯 Swarm Coordinator]
    HiveCmd --> Queen[👑 Queen Genesis]

    Coordinator --> ClaudeCLI[🤖 Claude Code CLI]
    Queen --> ClaudeCLI

    ClaudeCLI --> MCP[📡 MCP Server]
    ClaudeCLI --> TaskTool[🔧 Task Tool]

    TaskTool --> Agent1[🤖 Agent 1: Researcher]
    TaskTool --> Agent2[🤖 Agent 2: Coder]
    TaskTool --> Agent3[🤖 Agent 3: Tester]

    MCP --> Memory[(💾 Memory Store)]
    MCP --> Hooks[🪝 Hooks System]

    Agent1 -.->|coordinate via| Memory
    Agent2 -.->|coordinate via| Memory
    Agent3 -.->|coordinate via| Memory

    Agent1 -.->|notify via| Hooks
    Agent2 -.->|notify via| Hooks
    Agent3 -.->|notify via| Hooks

    style ClaudeCLI fill:#90EE90,stroke:#228B22,stroke-width:3px
    style TaskTool fill:#90EE90,stroke:#228B22,stroke-width:3px
    style Agent1 fill:#87CEEB,stroke:#4682B4
    style Agent2 fill:#87CEEB,stroke:#4682B4
    style Agent3 fill:#87CEEB,stroke:#4682B4
    style Memory fill:#FFE4B5,stroke:#DAA520
```

### Legend
- 🟢 **Green** = Uses Claude Code CLI subscription
- 🔵 **Blue** = Agent instances (each using CLI)
- 🟡 **Yellow** = Storage/coordination (no AI)
- Solid arrows (→) = Direct calls
- Dotted arrows (⋯→) = Asynchronous coordination

---

## 📦 Core Components

### 1. CLI Entry Points

**Location**: `src/cli/simple-commands/swarm.js`, `src/cli/simple-commands/hive.js`

**Purpose**: Parse user commands and route to appropriate handlers

```mermaid
sequenceDiagram
    participant U as User
    participant CLI as CLI Parser
    participant SC as Swarm Command
    participant HC as Hive Command

    U->>CLI: npx claude-flow swarm "build API"
    CLI->>CLI: Parse args and flags
    CLI->>SC: swarmCommand(args, flags)
    SC->>SC: Validate inputs
    SC->>SC: Build configuration
    Note over SC: Objective: "build API"<br/>Strategy: auto<br/>Mode: centralized<br/>Max Agents: 5
```

**Key Functions**:
- Argument parsing
- Flag validation
- Strategy selection
- Mode configuration

---

### 2. Swarm Coordinator

**Location**: `src/cli/simple-commands/swarm-executor.js`, `src/swarm/coordinator.ts`

**Purpose**: Orchestrate swarm execution without making AI calls

```javascript
class SwarmCoordinator {
  constructor(config) {
    this.id = generateId('swarm');
    this.agents = [];
    this.tasks = [];
    this.status = 'initializing';
  }

  // Pure JavaScript logic - NO API calls
  async initialize() {
    // Create swarm directory
    // Save configuration
    // Set up coordination structures
  }

  async executeTask(task) {
    // Delegate to Claude Code CLI
    // Track progress
    // Aggregate results
  }
}
```

**Responsibilities**:
- ✅ Task decomposition (JavaScript logic)
- ✅ Agent tracking (metadata only)
- ✅ Progress monitoring (local state)
- ❌ **Does NOT make AI calls**

---

### 3. Queen Coordinator (Hive)

**Location**: `src/cli/simple-commands/hive-mind/queen.js`, `src/hive-mind/core/HiveMind.ts`

**Purpose**: Strategic decision-making and swarm coordination

```javascript
class QueenCoordinator extends EventEmitter {
  constructor(config) {
    this.type = config.type || 'strategic';
    this.strategies = {
      divide_and_conquer: this._divideAndConquerStrategy,
      parallel_execution: this._parallelExecutionStrategy,
      consensus_driven: this._consensusDrivenStrategy
    };
  }

  // Analyze objective using pattern matching - NO AI
  async analyzeObjective(objective) {
    const complexity = this._assessComplexity(objective);
    const capabilities = this._identifyRequiredCapabilities(objective);
    const strategy = this._selectStrategy(objective);

    return {
      complexity,
      capabilities,
      strategy,
      resourceRequirements: this._estimateResources(objective)
    };
  }

  // Create execution plan - pure JavaScript logic
  async createExecutionPlan(analysis, workers) {
    const strategy = this.strategies[analysis.recommendedStrategy];
    return await strategy(analysis, workers);
  }
}
```

**Queen Capabilities**:
- **Complexity Assessment**: Keyword analysis, component detection
- **Strategy Selection**: Pattern-based heuristics
- **Resource Estimation**: Mathematical calculations
- **Task Decomposition**: Rule-based breakdown
- **Consensus Building**: Vote aggregation

**Important**: Queen uses **pattern matching and rules**, not AI inference!

---

### 4. Claude Code CLI Integration

**Location**: Spawned by `child_process.spawn('claude', args)`

**Purpose**: Execute AI-powered agent tasks using your CLI subscription

```mermaid
graph LR
    Coord[Swarm Coordinator] -->|spawn| Claude[Claude Code CLI]
    Claude -->|reads| MCP[MCP Tools]
    Claude -->|uses| Task[Task Tool]

    Task -->|spawns| A1[Agent 1]
    Task -->|spawns| A2[Agent 2]
    Task -->|spawns| A3[Agent 3]

    A1 -->|reads/writes| Files[(Files)]
    A2 -->|reads/writes| Files
    A3 -->|reads/writes| Files

    A1 -.->|coordinates via| Mem[(Memory)]
    A2 -.->|coordinates via| Mem
    A3 -.->|coordinates via| Mem

    style Claude fill:#90EE90,stroke:#228B22,stroke-width:3px
    style Task fill:#90EE90,stroke:#228B22,stroke-width:2px
    style A1 fill:#87CEEB,stroke:#4682B4
    style A2 fill:#87CEEB,stroke:#4682B4
    style A3 fill:#87CEEB,stroke:#4682B4
```

**How It Works**:

1. **Swarm spawns Claude Code**:
   ```javascript
   const claudeProcess = spawn('claude', [
     '--dangerously-skip-permissions', // Auto-approve
     swarmPrompt                        // Comprehensive instructions
   ], {
     stdio: 'inherit',  // Show output
     shell: false
   });
   ```

2. **Claude Code reads MCP tools**:
   - Loads `claude-flow` MCP server
   - Discovers coordination tools
   - Sets up memory access

3. **Claude Code spawns agents**:
   ```javascript
   // Inside Claude Code session
   Task("Researcher", "Analyze API requirements...", "researcher")
   Task("Backend Dev", "Implement REST endpoints...", "coder")
   Task("QA Engineer", "Create test suite...", "tester")
   ```

4. **Agents coordinate**:
   - Use hooks for lifecycle events
   - Share memory via MCP tools
   - Update progress via TodoWrite

---

### 5. MCP Server

**Location**: `src/mcp/mcp-server.js`

**Purpose**: Provide coordination tools to Claude Code (metadata only)

```mermaid
graph TB
    subgraph "MCP Server (NO AI)"
        Tools[🔧 MCP Tools]
        Memory[(💾 Memory Store)]
        Tracker[📊 Agent Tracker]

        Tools --> Memory
        Tools --> Tracker
    end

    subgraph "Claude Code Session"
        Agent1[🤖 Agent 1]
        Agent2[🤖 Agent 2]
        Agent3[🤖 Agent 3]
    end

    Agent1 -->|mcp__claude-flow__memory_store| Tools
    Agent2 -->|mcp__claude-flow__memory_retrieve| Tools
    Agent3 -->|mcp__claude-flow__agent_spawn| Tools

    Agent1 -.->|actual AI work| Claude1[💚 Claude API<br/>via CLI subscription]
    Agent2 -.->|actual AI work| Claude2[💚 Claude API<br/>via CLI subscription]
    Agent3 -.->|actual AI work| Claude3[💚 Claude API<br/>via CLI subscription]

    style Tools fill:#FFE4B5,stroke:#DAA520
    style Memory fill:#FFE4B5,stroke:#DAA520
    style Tracker fill:#FFE4B5,stroke:#DAA520
    style Claude1 fill:#90EE90,stroke:#228B22,stroke-width:2px
    style Claude2 fill:#90EE90,stroke:#228B22,stroke-width:2px
    style Claude3 fill:#90EE90,stroke:#228B22,stroke-width:2px
```

**MCP Tools** (Coordination Only):

**Swarm Management**:
- `swarm_init` - Initialize swarm metadata
- `swarm_status` - Get swarm status (from local state)
- `swarm_monitor` - Real-time monitoring (local metrics)

**Agent Management**:
- `agent_spawn` - Track agent metadata (doesn't spawn actual agent!)
- `agent_list` - List tracked agents
- `task_orchestrate` - Task metadata management

**Memory & Coordination**:
- `memory_store` - Store data in SQLite/memory
- `memory_retrieve` - Retrieve stored data
- `memory_search` - Search memory patterns

**Neural/Performance** (Optional):
- `neural_train` - Train patterns (local ML)
- `neural_patterns` - Pattern recognition

**Important**: MCP tools **never make AI API calls** - they're pure data operations!

---

### 6. Memory Store

**Location**: `src/memory/fallback-store.js`, `src/memory/enhanced-memory.js`

**Storage Options**:
1. **SQLite** (preferred): `.claude-flow/memory.db`
2. **In-Memory** (fallback): JavaScript Map objects

```mermaid
graph LR
    A1[Agent 1] -->|store findings| M[(Memory Store)]
    A2[Agent 2] -->|retrieve context| M
    A3[Agent 3] -->|search patterns| M

    M -->|SQLite or| DB[(SQLite DB)]
    M -->|fallback to| RAM[(In-Memory Map)]

    style M fill:#FFE4B5,stroke:#DAA520
    style DB fill:#DEB887,stroke:#8B4513
    style RAM fill:#F0E68C,stroke:#BDB76B
```

**Memory Keys** (Hierarchical):
```
swarm/
├── objective          # Main goal
├── config             # Configuration
├── agents/
│   ├── agent-1        # Agent state
│   └── agent-2
├── tasks/
│   ├── task-1         # Task status
│   └── task-2
└── results/
    ├── research       # Agent outputs
    └── implementation
```

---

### 7. Hooks System

**Location**: `src/cli/simple-commands/hooks.js`

**Purpose**: Lifecycle event notifications and automation

```mermaid
sequenceDiagram
    participant A as Agent
    participant H as Hooks System
    participant M as Memory Store
    participant S as Scripts

    A->>H: pre-task hook
    H->>M: Store task metadata
    H->>S: Run pre-task scripts

    A->>A: Execute task

    A->>H: post-task hook
    H->>M: Store results
    H->>S: Run post-task scripts
    H->>M: Update metrics
```

**Hook Types**:
- `pre-task` - Before agent starts work
- `post-task` - After agent finishes
- `post-edit` - After file modifications
- `session-restore` - Load previous state
- `session-end` - Export metrics

---

## 🔄 Data Flow

### Swarm Execution Data Flow

```mermaid
flowchart TD
    Start([User Command]) --> Parse[Parse Objective]
    Parse --> Config[Create Configuration]
    Config --> Spawn[Spawn Claude Code CLI]

    Spawn --> Prompt[Send Comprehensive Prompt]
    Prompt --> Task[Claude Uses Task Tool]

    Task --> A1[Spawn Agent 1]
    Task --> A2[Spawn Agent 2]
    Task --> A3[Spawn Agent 3]

    A1 --> Work1[Do Research]
    A2 --> Work2[Write Code]
    A3 --> Work3[Run Tests]

    Work1 --> Mem1[Store in Memory]
    Work2 --> Mem2[Store in Memory]
    Work3 --> Mem3[Store in Memory]

    Mem1 --> Agg[Aggregate Results]
    Mem2 --> Agg
    Mem3 --> Agg

    Agg --> Report[Generate Report]
    Report --> End([Complete])

    style Spawn fill:#90EE90,stroke:#228B22,stroke-width:2px
    style Task fill:#90EE90,stroke:#228B22,stroke-width:2px
    style A1 fill:#87CEEB,stroke:#4682B4
    style A2 fill:#87CEEB,stroke:#4682B4
    style A3 fill:#87CEEB,stroke:#4682B4
    style Mem1 fill:#FFE4B5,stroke:#DAA520
    style Mem2 fill:#FFE4B5,stroke:#DAA520
    style Mem3 fill:#FFE4B5,stroke:#DAA520
```

---

## 📊 Component Responsibilities

| Component | Role | Uses AI? | Uses API? | Uses CLI? |
|-----------|------|----------|-----------|-----------|
| CLI Parser | Parse commands | ❌ | ❌ | ❌ |
| Swarm Coordinator | Orchestrate workflow | ❌ | ❌ | ❌ |
| Queen | Strategic planning | ❌ | ❌ | ❌ |
| MCP Server | Coordination tools | ❌ | ❌ | ❌ |
| Memory Store | Data persistence | ❌ | ❌ | ❌ |
| Hooks System | Event notifications | ❌ | ❌ | ❌ |
| Claude Code CLI | Spawn agents | ✅ | ❌ | ✅ |
| Agent Instances | Do actual work | ✅ | ❌ | ✅ |

**Key Insight**: Only Claude Code CLI and agents use AI, and they use your **CLI subscription**, not API!

---

## 🎯 Summary

**What claude-flow Actually Is**:

1. **JavaScript Orchestrator**: Manages workflow, no AI
2. **Claude Code Wrapper**: Spawns CLI sessions with prompts
3. **Coordination Layer**: MCP tools for agent memory/communication
4. **Storage System**: SQLite/in-memory for shared state

**What claude-flow Is NOT**:

1. ❌ Direct API consumer (no `@anthropic-ai/sdk` usage for swarms)
2. ❌ Agent runtime (Claude Code does the work)
3. ❌ AI model (uses pattern matching for coordination)
4. ❌ Separate API service (wraps your CLI)

**The Real Architecture**:
```
claude-flow = Orchestration Layer + Claude Code CLI Wrapper + Coordination Tools
```

Everything runs on your **Claude Code CLI subscription** - no additional API costs!

---

## 📚 Source File References

**Core Components**:
- CLI: `src/cli/simple-commands/swarm.js` (2,280 lines)
- Coordinator: `src/swarm/coordinator.ts` (200+ lines shown)
- Queen: `src/cli/simple-commands/hive-mind/queen.js` (300+ lines shown)
- MCP Server: `src/mcp/mcp-server.js` (200 lines shown)

**Supporting Systems**:
- Memory: `src/memory/fallback-store.js`, `src/memory/enhanced-memory.js`
- Hooks: `src/cli/simple-commands/hooks.js`
- Hive: `src/hive-mind/core/HiveMind.ts` (200 lines shown)

---

**Next**: See [swarm-flow.md](./swarm-flow.md) for step-by-step execution flow.
