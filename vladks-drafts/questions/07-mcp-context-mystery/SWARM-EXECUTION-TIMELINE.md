# Swarm & Hive-Mind Execution - Complete Timeline & Mechanics

**Date**: 2025-10-20
**Audience**: Non-technical explanation
**Purpose**: Understand exactly what happens when you run swarm commands

---

## Table of Contents

1. [The Big Picture](#the-big-picture)
2. [What Actually Happens](#what-actually-happens)
3. [Timeline: User Runs `swarm` Command](#timeline-user-runs-swarm-command)
4. [Timeline: User Runs `hive-mind` Command](#timeline-user-runs-hive-mind-command)
5. [How Agents Are "Launched"](#how-agents-are-launched)
6. [How Memory Context is Fed](#how-memory-context-is-fed)
7. [Complete Execution Flows](#complete-execution-flows)
8. [Context Optimization Analysis](#context-optimization-analysis)

---

## The Big Picture

### 🎭 **The Shocking Truth: Agents Aren't Separate Programs!**

**What users think happens**:
```
User runs: claude-flow swarm "Build API"
    ↓
System spawns 5 separate AI processes
    ↓
Each AI runs independently
    ↓
They communicate via messages
```

**What ACTUALLY happens**:
```
User runs: claude-flow swarm "Build API"
    ↓
System builds a GIANT PROMPT with instructions
    ↓
Launches ONE Claude Code instance with that prompt
    ↓
Claude Code ACTS AS multiple agents by following instructions
    ↓
Uses hooks to coordinate via shared memory
```

### Analogy: Theater Play vs. Multiple Actors

**Not like this** (separate actors):
```
Director: "We need 5 actors!"
    ↓
Hires: Actor A, Actor B, Actor C, Actor D, Actor E
    ↓
Each actor reads their own script
    ↓
They perform simultaneously
```

**Actually like this** (one actor, multiple roles):
```
Director: "We have 1 actor!"
    ↓
Gives actor: "You'll play 5 different characters"
    ↓
Actor reads ONE master script with instructions:
  - "When playing Coordinator, think about strategy"
  - "When playing Coder, write code"
  - "When playing Reviewer, check code"
    ↓
Actor switches between roles as needed
```

---

## What Actually Happens

### Mode 1: Default (Claude Code Integration)

```mermaid
sequenceDiagram
    participant User
    participant CLI as claude-flow CLI
    participant Prompt as Prompt Builder
    participant CC as Claude Code (Single Instance)
    participant Hooks as Hook System
    participant Memory as Shared Memory DB

    User->>CLI: claude-flow swarm "Build API"
    CLI->>Prompt: Build comprehensive prompt
    Note over Prompt: Creates 2500+ line instruction document
    Prompt-->>CLI: Complete prompt with:<br/>- Agent roles<br/>- Coordination patterns<br/>- MCP tool usage<br/>- Memory instructions

    CLI->>CC: spawn('claude', [prompt, '-p'])
    Note over CC: -p flag = print mode<br/>(non-interactive)

    CC->>CC: Reads entire prompt
    Note over CC: Claude Code now knows:<br/>1. Act as Coordinator<br/>2. Act as Coder<br/>3. Act as Tester<br/>4. Use hooks for coordination<br/>5. Use memory for sharing

    loop Agent Simulation
        CC->>CC: "Switch to Coordinator role"
        CC->>Hooks: Pre-task hook: Starting task
        Hooks->>Memory: Store: task:123 started

        CC->>CC: "Switch to Coder role"
        CC->>CC: Write code files
        CC->>Hooks: Post-edit hook: File created
        Hooks->>Memory: Store: file:api.js created

        CC->>CC: "Switch to Reviewer role"
        CC->>Memory: Read: What needs review?
        Memory-->>CC: file:api.js ready
        CC->>CC: Review code
        CC->>Hooks: Post-task hook: Review complete
        Hooks->>Memory: Store: review:api.js approved
    end

    CC-->>User: Output: Task completed!
```

### Mode 2: Executor (Fallback)

```mermaid
sequenceDiagram
    participant User
    participant CLI as claude-flow CLI
    participant Exec as Swarm Executor
    participant Memory as Memory DB

    User->>CLI: claude-flow swarm "Build API" --executor
    CLI->>Exec: executeSwarm(objective, flags)

    Exec->>Exec: Create SwarmCoordinator instance
    Note over Exec: Coordinator = JavaScript object<br/>(not a separate process!)

    Exec->>Exec: coordinator.addAgent('coder')
    Note over Exec: Just adds to array:<br/>agents = [{id, type, name}]

    Exec->>Exec: coordinator.executeTask(objective)
    Note over Exec: Simulated work:<br/>- Create files<br/>- Wait 1 second<br/>- Mark complete

    Exec->>Memory: Save summary
    Exec-->>User: Output: Summary report
```

---

## Timeline: User Runs `swarm` Command

### Detailed Step-by-Step

**T+0ms**: User types command
```bash
$ claude-flow swarm "Build REST API with authentication"
```

**T+10ms**: CLI parses command
```javascript
// bin/swarm.js:253-294
args = ["Build REST API with authentication"]
flags = {
  strategy: undefined,    // Will default to 'auto'
  mode: undefined,        // Will default to 'centralized'
  maxAgents: undefined,   // Will default to 5
  executor: undefined     // Will default to false (use Claude)
}
```

**T+20ms**: Check for `--executor` flag
```javascript
// bin/swarm.js:352-354
if (flags && flags.executor) {
  // Use built-in executor (Mode 2)
} else {
  // Use Claude Code integration (Mode 1) ← DEFAULT!
}
```

**T+30ms**: Build comprehensive prompt
```javascript
// bin/swarm.js:373-785
const swarmPrompt = `You are orchestrating a Claude Flow Swarm...

🎯 OBJECTIVE: Build REST API with authentication

🐝 SWARM CONFIGURATION:
- Strategy: auto
- Mode: centralized
- Max Agents: 5

🚨 CRITICAL: Use Claude Code's Task Tool!

Step 1: Spawn ALL agents in ONE message:
  Task("Coordinator", "Lead coordination...", "coordinator")
  Task("Backend Dev", "Implement API...", "coder")
  Task("Security Dev", "Add authentication...", "coder")
  Task("Tester", "Create tests...", "tester")
  Task("Reviewer", "Review code...", "reviewer")

  TodoWrite { todos: [8-10 todos] }

Step 2: Each agent uses hooks:
  npx claude-flow@alpha hooks pre-task
  npx claude-flow@alpha hooks post-edit --memory-key "swarm/..."
  npx claude-flow@alpha hooks post-task

... (2500 more lines of instructions)
`;
```

**T+40ms**: Check if Claude Code CLI exists
```javascript
// bin/swarm.js:881-905
try {
  execSync('which claude', { stdio: 'ignore' });
  claudeAvailable = true;
} catch {
  console.log('Claude Code CLI not found');
  return; // Exit
}
```

**T+50ms**: Build Claude Code command arguments
```javascript
// bin/swarm.js:927-947
const claudeArgs = [];

// For non-interactive mode:
if (isNonInteractive) {
  claudeArgs.push('-p');                    // Print mode
  claudeArgs.push('--output-format', 'stream-json');
  claudeArgs.push('--verbose');
}

// Add permission flag
claudeArgs.push('--dangerously-skip-permissions');

// Add the prompt LAST
claudeArgs.push(swarmPrompt);

// Final command:
// claude -p --output-format stream-json --dangerously-skip-permissions "[2500 line prompt]"
```

**T+60ms**: Spawn Claude Code process
```javascript
// bin/swarm.js:950-953
const claudeProcess = spawn('claude', claudeArgs, {
  stdio: 'inherit',  // User sees Claude's output
  shell: false
});
```

**T+100ms**: Claude Code starts
```
Claude Code receives:
- Prompt: 2500 lines of instructions
- Mode: -p (non-interactive, print results)
- Permissions: Skip permission checks
```

**T+200ms**: Claude Code reads prompt
```
Claude Code now understands:
1. I need to ACT AS 5 different agents
2. Each agent has specific responsibilities
3. I should spawn agents using Task tool
4. I should use hooks for coordination
5. I should use memory for sharing state
```

**T+1000ms**: Claude Code executes (as multiple agents)
```
Claude Code thinking:
"I'm the Coordinator agent now. Let me plan the work..."
    ↓ Writes TodoWrite with 10 tasks

"I'm the Backend Developer. Let me implement the API..."
    ↓ Writes src/api/auth.js
    ↓ Runs: npx claude-flow@alpha hooks post-edit --file src/api/auth.js

"I'm the Tester. Let me check what's ready..."
    ↓ Runs: npx claude-flow@alpha hooks session-restore
    ↓ Memory returns: auth.js ready for testing
    ↓ Writes tests/auth.test.js
```

**T+30000ms**: Claude Code completes
```
Claude Code outputs:
✅ REST API with authentication implemented
📁 Files created:
  - src/api/auth.js
  - src/api/users.js
  - tests/auth.test.js
  - tests/users.test.js
  - README.md
```

**T+30100ms**: Process exits
```
claudeProcess.on('exit', (code) => {
  console.log('Swarm execution completed');
  process.exit(code);
});
```

---

## Timeline: User Runs `hive-mind` Command

### Detailed Step-by-Step

**T+0ms**: User types command
```bash
$ claude-flow hive-mind spawn "Research AI trends" --queen-type strategic
```

**T+10ms**: CLI parses command
```javascript
// bin/hive-mind.js:426-441
objective = "Research AI trends"
flags = {
  queenType: "strategic",
  maxWorkers: 8,  // Default
  consensusAlgorithm: "majority"  // Default
}
```

**T+20ms**: Validate parameters
```javascript
// bin/hive-mind.js:455-475
// Check queen type is valid
if (!['strategic', 'tactical', 'adaptive'].includes(queenType)) {
  console.error('Invalid queen type');
  return;
}

// Check max workers range
if (maxWorkers < 1 || maxWorkers > 20) {
  console.error('max-workers must be 1-20');
  return;
}
```

**T+30ms**: Initialize HiveMindCore
```javascript
// bin/hive-mind.js:484-497
const hiveMind = new HiveMindCore({
  objective: "Research AI trends",
  name: "hive-1729445000000",
  queenType: "strategic",
  maxWorkers: 8,
  consensusAlgorithm: "majority",
  autoScale: true,
  namespace: "default",
  encryption: false
});
```

**T+40ms**: Connect to SQLite database
```javascript
// bin/hive-mind.js:121-200
const dbPath = '.hive-mind/hive.db';
const db = new Database(dbPath);

// Database structure:
// - swarms table (swarm metadata)
// - agents table (agent registry)
// - tasks table (task assignments)
// - collective_memory table (shared knowledge)
// - consensus_decisions table (voting results)
```

**T+50ms**: Create Queen Coordinator
```javascript
// Conceptual - actual implementation in HiveMindCore
hiveMind.createQueen({
  type: "strategic",
  capabilities: ["planning", "coordination", "decision-making"],
  objective: "Research AI trends"
});

// Stores in database:
INSERT INTO agents (id, swarm_id, name, type, role, status)
VALUES ('queen-123', 'hive-1729445000000', 'StrategicQueen', 'queen', 'coordinator', 'active');
```

**T+60ms**: Spawn Worker Agents
```javascript
// Each worker is a database entry + prompt instruction
for (let i = 0; i < 8; i++) {
  const worker = {
    id: `worker-${i}`,
    type: detectType(objective), // e.g., 'researcher', 'analyst'
    status: 'idle'
  };

  // Store in database
  INSERT INTO agents (id, swarm_id, name, type, status)
  VALUES ('worker-0', 'hive-1729445000000', 'Researcher-1', 'researcher', 'idle');
}
```

**T+100ms**: Build Hive Mind Prompt
```javascript
// Conceptual representation
const hiveMindPrompt = `You are a Hive Mind with distributed intelligence.

HIERARCHY:
1. Queen (Strategic): ${queenData}
   - Role: High-level planning and coordination
   - Capabilities: ${queenCapabilities}

2. Workers (8 total):
   ${workers.map(w => `
   - ${w.name} (${w.type}): ${w.capabilities}
   `).join('\n')}

OBJECTIVE: ${objective}

COORDINATION PROTOCOL:
1. Queen assigns tasks to workers
2. Workers execute and report to Queen
3. Queen builds consensus for decisions
4. All agents share collective memory

COMMUNICATION:
- Store decisions: INSERT INTO consensus_decisions
- Share knowledge: INSERT INTO collective_memory
- Coordinate tasks: UPDATE tasks SET status

DATABASE: .hive-mind/hive.db
TABLES: swarms, agents, tasks, collective_memory, consensus_decisions

BEGIN COORDINATION...
`;
```

**T+200ms**: Launch Claude Code (if --claude flag)
```javascript
// Same as swarm command
if (flags.claude || flags.spawn) {
  spawn('claude', [hiveMindPrompt, '-p', '--dangerously-skip-permissions']);
} else {
  // Run internal executor
  await hiveMind.execute();
}
```

**T+1000ms**: Execution begins
```
If using Claude Code:
  Claude Code reads prompt and simulates hive mind

If using internal executor:
  JavaScript code simulates coordination:
  - Queen creates task plan
  - Workers get assigned tasks
  - Results stored in database
  - Consensus calculated from votes
```

---

## How Agents Are "Launched"

### The Truth: Agents Are Prompt Instructions, Not Processes

```mermaid
flowchart TB
    subgraph "MISCONCEPTION"
        U1[User Command] --> S1[Spawn 5 Processes]
        S1 --> A1[Agent Process 1]
        S1 --> A2[Agent Process 2]
        S1 --> A3[Agent Process 3]
        S1 --> A4[Agent Process 4]
        S1 --> A5[Agent Process 5]
    end

    subgraph "REALITY"
        U2[User Command] --> P[Build Master Prompt]
        P --> I[Include Agent Instructions:<br/>- Role definitions<br/>- Capabilities<br/>- Coordination rules<br/>- Memory access patterns]
        I --> C[Single Claude Code Instance]
        C --> R["Claude reads prompt and<br/>SIMULATES multiple agents by:<br/>1. Switching mental contexts<br/>2. Following role-specific rules<br/>3. Using hooks for coordination"]
    end

    style U1 fill:#f9f
    style S1 fill:#f99
    style A1 fill:#f99
    style A2 fill:#f99
    style A3 fill:#f99
    style A4 fill:#f99
    style A5 fill:#f99

    style U2 fill:#9f9
    style P fill:#9f9
    style I fill:#9f9
    style C fill:#9f9
    style R fill:#9f9
```

### How "Agent Spawning" Actually Works

**Step 1: Build Agent Definitions**
```javascript
// bin/swarm.js:2054-2073
const agentRecommendations = `
🤖 RECOMMENDED AGENT COMPOSITION:

[BatchTool - Single Message]:
  // NOT spawning processes - just instructions!
  Task("Coordinator", "Lead swarm coordination. Use hooks...", "coordinator")
  Task("Researcher", "Analyze requirements...", "researcher")
  Task("Backend Dev", "Implement features...", "coder")
  Task("Frontend Dev", "Build UI...", "coder")
  Task("QA Engineer", "Create tests...", "tester")
`;
```

**Step 2: Claude Code Interprets Instructions**
```
Claude Code receives prompt and thinks:

"I see instructions for 5 agents. I'll simulate them by:
1. Keeping track of each agent's assigned work
2. Switching contexts when working on different tasks
3. Using TodoWrite to track which agent is doing what
4. Using hooks to coordinate via shared memory"
```

**Step 3: Claude Code Acts As Multiple Agents**
```
Claude Code execution flow:

[As Coordinator]:
  "I'm the coordinator. Let me plan the work..."
  → Creates 10 todos
  → Stores plan in memory

[As Backend Dev]:
  "I'm the backend dev. Coordinator wants me to build auth..."
  → Checks memory for requirements
  → Writes src/auth.js
  → Runs post-edit hook (stores completion in memory)

[As Tester]:
  "I'm the tester. Let me check what's ready..."
  → Checks memory for completed work
  → Finds: auth.js ready
  → Writes tests/auth.test.js
```

### Proof: Looking at Claude Code's Task Tool

**From CLAUDE.md instructions**:
```markdown
Claude Code's Task tool = Spawns agents that DO the actual work
MCP tools = Only for coordination setup, NOT for execution

Example:
  Task("Backend Dev", "Build API", "backend-dev")
  ↓
  This spawns a NEW Claude Code instance!
  Each Task tool call = Separate Claude Code execution
```

**But wait - even Task tool doesn't spawn system processes!**
```
Task tool = Claude Code's internal agent system
  ↓
  Each Task() call creates a "sub-agent" context
  ↓
  Claude switches between contexts
  ↓
  Still ONE Claude Code process
  ↓
  Just better organized prompt following
```

---

## How Memory Context is Fed

### The Hook → Memory → Agent Loop

```mermaid
sequenceDiagram
    participant A1 as Agent 1<br/>(Claude simulating)
    participant H as Hooks System
    participant M as Memory DB<br/>(.swarm/memory.db)
    participant A2 as Agent 2<br/>(Claude simulating)

    Note over A1: "I'm the Coder agent"

    A1->>A1: Write src/api.js

    A1->>H: bash: npx claude-flow@alpha hooks post-edit --file src/api.js
    Note over H: Hook intercepts

    H->>H: Execute post-edit logic:<br/>1. Format code<br/>2. Update history<br/>3. Store in coordination

    H->>M: INSERT INTO memory_store<br/>key: "coordination:api-ready"<br/>value: {"file": "src/api.js", "status": "ready"}

    Note over A2: "I'm the Tester agent"

    A2->>H: bash: npx claude-flow@alpha hooks session-restore
    Note over H: Hook loads context

    H->>M: SELECT * FROM memory_store<br/>WHERE namespace = 'coordination'
    M-->>H: Returns: api-ready, login-ready, ...

    H-->>A2: Context loaded:<br/>- api.js is ready<br/>- login.js is ready<br/>- Tests needed

    A2->>A2: "I see api.js is ready. I'll test it!"
    A2->>A2: Write tests/api.test.js

    A2->>H: bash: npx claude-flow@alpha hooks post-edit --file tests/api.test.js
    H->>M: INSERT INTO memory_store<br/>key: "coordination:tests-complete"
```

### Memory Access Patterns

**1. Pre-Task Hook (Getting Context)**
```bash
# Claude runs this BEFORE starting work
$ npx claude-flow@alpha hooks pre-task --description "Build API"

Hook reads from memory:
  SELECT * FROM memory_store WHERE namespace IN (
    'coordination',
    'swarm:agents',
    'swarm:tasks'
  );

Returns context:
  {
    "currentTasks": ["task-123", "task-124"],
    "assignedAgents": {"task-123": "coder-1"},
    "dependencies": {"task-124": ["task-123"]},
    "sharedState": {"phase": "implementation"}
  }

Claude now knows:
  - What others are working on
  - What's completed
  - What I should work on next
```

**2. Post-Edit Hook (Sharing Results)**
```bash
# Claude runs this AFTER file changes
$ npx claude-flow@alpha hooks post-edit \\
    --file src/api.js \\
    --memory-key "swarm/coder-1/api-complete"

Hook writes to memory:
  INSERT INTO memory_store (
    key, namespace, value
  ) VALUES (
    'swarm/coder-1/api-complete',
    'coordination',
    '{"file": "src/api.js", "status": "ready", "timestamp": "..."}'
  );

Other agents can now see:
  - api.js is complete
  - Ready for review
  - Ready for testing
```

**3. Session Restore Hook (Resuming Work)**
```bash
# Claude runs this when resuming
$ npx claude-flow@alpha hooks session-restore --session-id "swarm-123"

Hook loads ALL relevant memory:
  SELECT * FROM memory_store WHERE swarmId = 'swarm-123';
  SELECT * FROM task_index WHERE swarmId = 'swarm-123';
  SELECT * FROM file_history WHERE swarmId = 'swarm-123';

Returns complete state:
  {
    "completedTasks": [list of finished tasks],
    "pendingTasks": [list of pending tasks],
    "fileHistory": [all file changes],
    "agentStatus": [who's working on what],
    "decisions": [past decisions made]
  }

Claude resumes with full context!
```

### Memory Namespace Organization

```
memory_store table:
├─ namespace: "swarm:agents"
│  ├─ key: "agent:coder-1" → {id, type, status, currentTask}
│  ├─ key: "agent:tester-1" → {id, type, status, currentTask}
│  └─ key: "agent:reviewer-1" → {id, type, status, currentTask}
│
├─ namespace: "swarm:tasks"
│  ├─ key: "task:123" → {id, description, status, assignedTo}
│  ├─ key: "task:124" → {id, description, status, assignedTo}
│  └─ key: "task:125" → {id, description, status, assignedTo}
│
├─ namespace: "coordination" ← SHARED BOARD!
│  ├─ key: "api-ready" → {file: "src/api.js", status: "ready"}
│  ├─ key: "tests-needed" → {files: ["api.js"], priority: "high"}
│  └─ key: "review-complete" → {file: "api.js", approved: true}
│
├─ namespace: "hooks:post-edit"
│  ├─ key: "edit:12345" → {file, timestamp, formatted}
│  └─ key: "edit:12346" → {file, timestamp, formatted}
│
└─ namespace: "file-history"
   ├─ key: "file-history:api.js:1" → {action: "created", size: 3425}
   └─ key: "file-history:api.js:2" → {action: "modified", size: 3680}
```

---

## Complete Execution Flows

### Flow 1: Default Swarm (Claude Code Mode)

```mermaid
flowchart TD
    Start[User: claude-flow swarm 'Build API'] --> Parse[Parse Command]
    Parse --> CheckExec{--executor flag?}

    CheckExec -->|No| BuildPrompt[Build 2500-line prompt<br/>with agent instructions]
    CheckExec -->|Yes| Executor[Use JS executor]

    BuildPrompt --> CheckClaude{Claude CLI<br/>available?}
    CheckClaude -->|No| Error[Show error:<br/>Install Claude Code]
    CheckClaude -->|Yes| SpawnClaude[spawn('claude', [prompt, '-p'])]

    SpawnClaude --> ClaudeReads[Claude Code reads prompt]
    ClaudeReads --> ClaudeUnderstands[Claude understands:<br/>Act as 5 agents<br/>Use hooks<br/>Use memory]

    ClaudeUnderstands --> Loop{More work?}

    Loop -->|Yes| SwitchRole[Switch agent role]
    SwitchRole --> DoWork[Do agent-specific work]
    DoWork --> RunHook[Run coordination hooks]
    RunHook --> UpdateMemory[Update shared memory]
    UpdateMemory --> Loop

    Loop -->|No| Complete[Output results]
    Complete --> Exit[Process exits]

    Executor --> SimExec[JavaScript simulation:<br/>Create mock agents<br/>Execute sequentially]
    SimExec --> Complete

    style Start fill:#e1f5ff
    style SpawnClaude fill:#d4edda
    style ClaudeReads fill:#fff3cd
    style Loop fill:#f8d7da
    style Complete fill:#d4edda
```

### Flow 2: Hive-Mind (Database + Claude Code)

```mermaid
flowchart TD
    Start[User: claude-flow hive-mind spawn 'Research AI'] --> Parse[Parse command + flags]
    Parse --> Validate[Validate parameters:<br/>queen-type, max-workers, etc.]

    Validate --> InitCore[Create HiveMindCore instance]
    InitCore --> ConnectDB[Connect to SQLite:<br/>.hive-mind/hive.db]

    ConnectDB --> CreateQueen[INSERT INTO agents:<br/>Queen coordinator record]
    CreateQueen --> CreateWorkers[INSERT INTO agents:<br/>8 worker records]

    CreateWorkers --> CheckMode{--claude flag?}

    CheckMode -->|Yes| BuildHivePrompt[Build hive mind prompt:<br/>- Queen hierarchy<br/>- Worker capabilities<br/>- DB instructions]
    CheckMode -->|No| JSExec[JavaScript executor:<br/>Simulate hive mind]

    BuildHivePrompt --> SpawnClaude[spawn('claude', [prompt])]
    SpawnClaude --> ClaudeReads[Claude Code reads hive prompt]

    ClaudeReads --> QueenLoop{Queen:<br/>More tasks?}

    QueenLoop -->|Yes| PlanTask[Queen plans task]
    PlanTask --> AssignWorker[Assign to worker<br/>UPDATE tasks]
    AssignWorker --> WorkerExec[Worker executes]
    WorkerExec --> StoreResult[Store in collective_memory]
    StoreResult --> ConsensusCheck{Need<br/>consensus?}

    ConsensusCheck -->|Yes| Vote[Workers vote<br/>INSERT consensus_decisions]
    ConsensusCheck -->|No| QueenLoop
    Vote --> QueenLoop

    QueenLoop -->|No| Summary[Generate summary]
    Summary --> Exit[Output results]

    JSExec --> SimLoop[Simulate coordination<br/>in JavaScript]
    SimLoop --> Summary

    style Start fill:#e1f5ff
    style ConnectDB fill:#fff3cd
    style CreateQueen fill:#d4edda
    style QueenLoop fill:#f8d7da
    style Exit fill:#d4edda
```

### Flow 3: Agent Coordination via Hooks & Memory

```mermaid
sequenceDiagram
    autonumber
    participant User
    participant CLI as Claude Flow CLI
    participant Claude as Claude Code<br/>(Single Process)
    participant Hooks as Hook System
    participant Memory as SQLite Memory

    User->>CLI: swarm "Build API"
    CLI->>CLI: Build prompt (2500 lines)
    CLI->>Claude: spawn('claude', [prompt, '-p'])

    Note over Claude: Claude reads prompt and<br/>begins "multi-agent" simulation

    Claude->>Claude: "I'm Coordinator agent now"
    Claude->>Hooks: bash: hooks pre-task --task-id task-1
    Hooks->>Memory: INSERT task:task-1 started

    Claude->>Claude: "I'm Backend Dev now"
    Claude->>Claude: Write src/api.js
    Claude->>Hooks: bash: hooks post-edit --file src/api.js
    Hooks->>Memory: INSERT coordination:api-ready

    Claude->>Claude: "I'm Tester now"
    Claude->>Hooks: bash: hooks session-restore
    Hooks->>Memory: SELECT * FROM coordination
    Memory-->>Hooks: api-ready, login-ready
    Hooks-->>Claude: Context: 2 files ready for test

    Claude->>Claude: Write tests/api.test.js
    Claude->>Hooks: bash: hooks post-edit
    Hooks->>Memory: INSERT coordination:tests-complete

    Claude->>Claude: "I'm Reviewer now"
    Claude->>Memory: SELECT coordination:tests-complete
    Memory-->>Claude: Tests exist and pass
    Claude->>Hooks: bash: hooks post-task --task-id task-1
    Hooks->>Memory: UPDATE task:task-1 completed

    Claude-->>User: Output: API complete with tests!
```

---

## Context Optimization Analysis

### How Much Context Does This Use?

**For a typical swarm command:**

```
Initial Prompt: ~2500 lines
├─ Agent definitions: 500 lines (5 agents × 100 lines each)
├─ Coordination patterns: 300 lines
├─ MCP tool descriptions: 400 lines
├─ Examples: 800 lines
└─ Workflow instructions: 500 lines

Total initial context: ~12,500 tokens (Claude Code input)
```

**During execution (memory reads):**

```
Per hook execution:
├─ Read coordination namespace: ~500 bytes (5-10 entries)
├─ Read task index: ~200 bytes (2-3 tasks)
├─ Read file history: ~300 bytes (3-5 files)
└─ Read agent status: ~400 bytes (4-5 agents)

Total per query: ~1,400 bytes = ~350 tokens
Queries per agent: ~3-5 times
Total for 5 agents: ~1,750 tokens
```

**Total context for full swarm:**
```
Initial prompt: 12,500 tokens
Memory queries: 1,750 tokens
Output generation: ~2,000 tokens
Total: ~16,250 tokens per swarm execution
```

### Is This Efficient?

**Compared to alternatives:**

**Alternative 1: No coordination (each agent separate)**
```
5 separate Claude Code instances:
├─ Each needs full codebase context: 50,000 tokens × 5 = 250,000 tokens
├─ No memory sharing (duplicate reads)
└─ No coordination (repeated planning)

Total: 250,000+ tokens (15x more expensive!)
```

**Alternative 2: Manual coordination (human manages)**
```
Human coordinates 5 agents:
├─ Agent 1 completes
├─ Human reads output
├─ Human writes instructions for Agent 2
├─ Agent 2 completes
└─ ... repeat

Total time: 5× longer (but similar token usage)
```

**Alternative 3: Single agent (no swarm)**
```
One Claude Code instance does everything:
├─ No agent simulation overhead
├─ No coordination prompts
├─ Just codebase + task

Total: ~50,000 tokens for codebase + ~2,000 for task = 52,000 tokens

BUT: No parallel thinking, no role specialization
```

### Verdict: **Efficient for Complex Tasks**

| Approach | Token Cost | Time | Quality | Best For |
|----------|-----------|------|---------|----------|
| **Swarm** | ~16k | Medium | **High** | Complex multi-phase projects |
| Separate agents | ~250k | Fast | Medium | Unlimited budget |
| Manual coord. | ~16k | **Slow** | High | Learning/tutorial |
| Single agent | ~52k | Fast | Medium | Simple tasks |

**Why swarm is efficient:**
1. **One process** (not 5 separate instances)
2. **Shared memory** (no duplicate context)
3. **Role switching** (agent simulation is just prompt following)
4. **Incremental context** (hooks only read what's needed)

**When to use swarm:**
- ✅ Complex projects (multiple phases)
- ✅ Need role specialization (architect, coder, tester)
- ✅ Want parallel thinking (consider multiple approaches)
- ✅ Large codebases (shared context helps)

**When NOT to use swarm:**
- ❌ Simple one-file changes
- ❌ Well-defined single task
- ❌ Time-sensitive (small overhead)
- ❌ Learning/experimenting (complexity obscures basics)

---

## Summary: The Real Magic

### What Claude Flow Actually Does

**Not**: Spawns 5 separate AI processes that run in parallel
**Actually**: Builds a comprehensive prompt that tells ONE Claude Code instance to ACT AS multiple agents

**How it works:**
1. **Prompt Engineering**: Creates detailed role definitions for each "agent"
2. **Context Switching**: Claude mentally switches between roles as it works
3. **Memory Coordination**: Uses SQLite database to share state between "agents"
4. **Hook Integration**: Bash hooks provide coordination checkpoints

**Why it works:**
- Claude is good at role-playing (following instructions for different personas)
- Memory provides explicit coordination (no implicit "mind reading" needed)
- Hooks make coordination explicit (clear handoff points)
- Single process = shared context (efficient)

**The brilliant part:**
Users get the BENEFITS of multi-agent coordination (role specialization, parallel thinking, consensus building) without the COSTS of actually running multiple AI instances (duplicate context, expensive, complex networking).

It's like a theater actor playing multiple roles in a one-person show - incredibly efficient and effective when done well!

---

**Questions?**
- Want to understand the hook system in detail? See `HOOKS-AND-MEMORY-EXPLAINED.md`
- Want to understand the MCP tools? See `HOW-MCP-TOOLS-WORK.md`
- Want to optimize context usage? See `HOOKS-MEMORY-SIMPLE-EXPLANATION.md`
