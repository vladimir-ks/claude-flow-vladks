# API vs CLI: What Uses What?

This document clarifies exactly where Anthropic API is used versus Claude Code CLI subscription in claude-flow.

---

## 🎯 The TL;DR

**99% of claude-flow uses your Claude Code CLI subscription, NOT the Anthropic API!**

The only time you'd use API directly:
- If you explicitly configure API providers in settings
- If you use optional third-party integrations
- If you bypass Claude Code and call Anthropic SDK directly

---

## 💚 Uses Claude Code CLI Subscription

### Core Swarm/Hive Functionality

```mermaid
graph TB
    User[👤 User] -->|npx claude-flow swarm| Swarm[🐝 Swarm Command]
    Swarm -->|spawn| CLI[💚 Claude Code CLI]
    CLI -->|Task tool| A1[💚 Agent 1]
    CLI -->|Task tool| A2[💚 Agent 2]
    CLI -->|Task tool| A3[💚 Agent 3]

    A1 -->|work| Sub1[💚 CLI Subscription]
    A2 -->|work| Sub2[💚 CLI Subscription]
    A3 -->|work| Sub3[💚 CLI Subscription]

    style CLI fill:#90EE90,stroke:#228B22,stroke-width:3px
    style A1 fill:#87CEEB,stroke:#4682B4
    style A2 fill:#87CEEB,stroke:#4682B4
    style A3 fill:#87CEEB,stroke:#4682B4
    style Sub1 fill:#90EE90,stroke:#228B22,stroke-width:2px
    style Sub2 fill:#90EE90,stroke:#228B22,stroke-width:2px
    style Sub3 fill:#90EE90,stroke:#228B22,stroke-width:2px
```

**What Uses CLI**:
- ✅ Spawning agents via Task tool
- ✅ Agent conversations and thinking
- ✅ File operations (Read, Write, Edit)
- ✅ Code generation
- ✅ Research and analysis
- ✅ Testing and validation
- ✅ All agent-to-agent coordination

**Source Evidence**:
```javascript
// src/cli/simple-commands/swarm.js:971
const claudeProcess = spawn('claude', claudeArgs, {
  stdio: 'inherit',
  shell: false,
});
```

This spawns **Claude Code CLI**, not API!

---

## ❌ Does NOT Use Anthropic API

### Coordination & Orchestration

```mermaid
graph TB
    subgraph "NO API - Pure JavaScript"
        Coord[🎯 Swarm Coordinator]
        Queen[👑 Queen Genesis]
        MCP[📡 MCP Server]
        Memory[(💾 Memory Store)]
        Hooks[🪝 Hooks System]
    end

    Coord -.->|metadata only| MCP
    Queen -.->|pattern matching| Memory
    MCP -.->|data ops| Memory
    Hooks -.->|events| Memory

    style Coord fill:#FFE4B5,stroke:#DAA520
    style Queen fill:#FFE4B5,stroke:#DAA520
    style MCP fill:#FFE4B5,stroke:#DAA520
    style Memory fill:#FFE4B5,stroke:#DAA520
    style Hooks fill:#FFE4B5,stroke:#DAA520
```

**What Doesn't Use API**:
- ❌ Swarm coordinator (pure JavaScript)
- ❌ Queen decision-making (pattern matching)
- ❌ MCP tools (metadata operations)
- ❌ Memory storage (SQLite/in-memory)
- ❌ Hooks system (event notifications)
- ❌ Task decomposition (algorithms)
- ❌ Progress monitoring (local state)

**Source Evidence**:
```javascript
// src/cli/simple-commands/hive-mind/queen.js:100
_assessComplexity(objective) {
  // Pure JavaScript pattern matching - NO API
  const complexityFactors = {
    length: objective.length > 100 ? 2 : 1,
    keywords: this._countComplexityKeywords(objective),
    components: this._identifyComponents(objective).length,
  };
  // ...
}
```

```javascript
// src/mcp/mcp-server.js:85
async initializeMemory() {
  // Uses local SQLite or in-memory - NO API
  await this.memoryStore.initialize();
}
```

---

## 🔍 Decision Tree: Will This Use API?

```mermaid
flowchart TD
    Start{What are you doing?}

    Start -->|Running swarm/hive| Swarm{How?}
    Start -->|Using MCP tools| No1[❌ NO - Metadata only]
    Start -->|Storing in memory| No2[❌ NO - Local DB]
    Start -->|Hooks/events| No3[❌ NO - Local events]

    Swarm -->|Default behavior| CLI[✅ YES - Via Claude Code CLI]
    Swarm -->|With --executor flag| Exec{Has Claude Code?}

    Exec -->|Yes| CLI
    Exec -->|No| Fallback[Uses basic executor<br/>❌ NO API]

    CLI --> Agents[Spawning agents?]
    Agents -->|Task tool| CLI2[✅ YES - Each agent uses CLI]
    Agents -->|MCP spawn| No4[❌ NO - Just tracking]

    CLI2 --> Work[Agent doing work?]
    Work -->|Reading/writing files| CLI3[✅ YES - Via CLI tools]
    Work -->|Generating code| CLI4[✅ YES - Via CLI]
    Work -->|Thinking/planning| CLI5[✅ YES - Via CLI]

    style CLI fill:#90EE90,stroke:#228B22,stroke-width:2px
    style CLI2 fill:#90EE90,stroke:#228B22,stroke-width:2px
    style CLI3 fill:#90EE90,stroke:#228B22,stroke-width:2px
    style CLI4 fill:#90EE90,stroke:#228B22,stroke-width:2px
    style CLI5 fill:#90EE90,stroke:#228B22,stroke-width:2px
    style No1 fill:#FFE4B5,stroke:#DAA520
    style No2 fill:#FFE4B5,stroke:#DAA520
    style No3 fill:#FFE4B5,stroke:#DAA520
    style No4 fill:#FFE4B5,stroke:#DAA520
    style Fallback fill:#FFE4B5,stroke:#DAA520
```

---

## 📊 Component Breakdown

| Component | API? | CLI? | Neither? | Notes |
|-----------|------|------|----------|-------|
| **Swarm Coordinator** | ❌ | ❌ | ✅ | Pure JavaScript orchestration |
| **Queen Genesis** | ❌ | ❌ | ✅ | Pattern matching & rules |
| **MCP Server** | ❌ | ❌ | ✅ | Metadata & coordination |
| **Memory Store** | ❌ | ❌ | ✅ | SQLite or in-memory |
| **Hooks System** | ❌ | ❌ | ✅ | Event notifications |
| **Claude Code Spawn** | ❌ | ✅ | ❌ | Launches CLI session |
| **Agent Tasks** | ❌ | ✅ | ❌ | Each agent = CLI session |
| **File Operations** | ❌ | ✅ | ❌ | Via Claude Code tools |
| **Code Generation** | ❌ | ✅ | ❌ | Agent work via CLI |

---

## 💰 Cost Implications

### What You Pay For

**Claude Code CLI Subscription**:
- Monthly subscription fee
- Covers ALL agent conversations
- Covers ALL file operations
- Covers ALL coordination messages
- No per-request charges

### What You DON'T Pay For (Beyond Subscription)

- ❌ Swarm coordination overhead
- ❌ MCP tool calls
- ❌ Memory storage
- ❌ Hook execution
- ❌ Queen analysis
- ❌ Task decomposition

### Example Cost Calculation

**Scenario**: Run swarm with 5 agents, each doing 20 minutes of work

**Without API Understanding** (Wrong):
```
5 agents × API calls × token costs = 💸💸💸 (Worried about costs!)
```

**With Correct Understanding**:
```
Your normal Claude Code CLI subscription = ✅ Already covered!
```

**Actual Cost**: **$0 extra** beyond your CLI subscription!

---

## 🔐 API Key Requirements

### ✅ Claude Code CLI Only (Default)

**Requirements**:
- Claude Code CLI installed
- Active Claude Code subscription
- No environment variables needed

**Command**:
```bash
npx claude-flow swarm "build API"
# Uses Claude Code CLI automatically
```

### ⚠️ Direct API Usage (Optional)

**Only if**:
- You explicitly configure API providers
- You use `--api-provider` flag (not default)
- You bypass Claude Code entirely

**Requirements**:
```bash
export ANTHROPIC_API_KEY="sk-ant-..."
npx claude-flow swarm "task" --api-provider anthropic
```

**Note**: This is NOT the default behavior!

---

## 🔍 How to Verify

### Check What's Being Used

**Look for Claude Code spawn**:
```bash
# Run swarm
npx claude-flow swarm "test task"

# You should see:
# ✓ Launching Claude Flow Swarm System...
# ✓ Claude Code launched with swarm coordination prompt!
```

**Monitor processes**:
```bash
# In another terminal
ps aux | grep claude
# You'll see: claude [args]  ← Claude Code CLI process
```

**Check for API calls** (there shouldn't be any):
```bash
# Enable debug logging
DEBUG=* npx claude-flow swarm "test"
# Look for HTTP requests - you WON'T see api.anthropic.com calls
```

---

## 📋 Common Scenarios

### Scenario 1: Basic Swarm

```bash
npx claude-flow swarm "create REST API"
```

**Uses**:
- ✅ Claude Code CLI for agents
- ✅ CLI subscription for work
- ❌ NO additional API costs

---

### Scenario 2: Hive with Queen

```bash
npx claude-flow hive "build microservices" --max-agents 8
```

**Uses**:
- ✅ Claude Code CLI for all 8 agents
- ❌ Queen analysis (JavaScript only)
- ❌ NO additional API costs

---

### Scenario 3: With Executor Flag

```bash
npx claude-flow swarm "simple task" --executor
```

**Uses**:
- ❌ Doesn't even spawn Claude Code
- ❌ Basic JavaScript executor only
- ❌ NO API, NO CLI costs

---

### Scenario 4: JSON Output

```bash
npx claude-flow swarm "task" --output-format json
```

**Uses**:
- ✅ Claude Code CLI for agents (stream-json mode)
- ❌ NO additional API beyond CLI

---

## 🎓 Summary

### The Golden Rules

1. **Default behavior = Claude Code CLI subscription**
   - No API keys needed
   - No extra costs
   - Just your normal subscription

2. **Coordination layer = Free**
   - JavaScript orchestration
   - Pattern matching
   - Local storage

3. **MCP tools = Metadata only**
   - No AI inference
   - No API calls
   - Just data operations

4. **Each agent = One Claude Code session**
   - Uses your subscription
   - Same as manual usage
   - Just automated and parallel

### The Reality

```
claude-flow = Smart Wrapper + Your Claude Code CLI

NOT: API Consumer
NOT: Separate Service
NOT: Additional Cost

IS: Automation Layer
IS: CLI Orchestrator
IS: Coordination System
```

---

## ❓ FAQ

**Q: Do I need an Anthropic API key?**
A: No, not for swarm/hive functionality. Only for optional API provider configurations.

**Q: Will swarm cost more than regular Claude Code use?**
A: No, it's the same subscription. Just automates what you'd do manually.

**Q: Can I use swarm offline?**
A: No, agents need Claude Code CLI which requires internet. But coordination happens locally.

**Q: Why does the code import `@anthropic-ai/sdk`?**
A: For optional API provider features, not used by default swarm/hive.

**Q: How can I be sure it's not using API?**
A: Check process list - you'll see `claude` CLI process, not API HTTP requests.

---

**Conclusion**: claude-flow leverages your existing Claude Code CLI subscription through intelligent automation. No hidden API costs, no surprises - just your normal subscription working smarter!
