# Operational Guide: Running Swarms in Practice

This guide covers the practical aspects of running swarms: when they stop, handling quotas, running multiple coordinators, and working with specs.

---

## 🏃 How Swarms Run

### Execution Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Starting: npx claude-flow swarm
    Starting --> Spawning: Spawn Claude Code CLI
    Spawning --> Working: Agents start tasks
    Working --> Working: Agents coordinate
    Working --> Completing: All tasks done
    Working --> Paused: User interrupts (Ctrl+C)
    Working --> Failed: Error or quota exceeded
    Completing --> [*]: Success
    Paused --> [*]: Graceful shutdown
    Failed --> [*]: Error report
```

### What Happens During Execution

**1. Startup (0-30 seconds)**
```bash
$ npx claude-flow swarm "build REST API"

🐝 Launching Claude Flow Swarm System...
📋 Objective: build REST API
🎯 Strategy: auto
🤖 Max Agents: 5

✓ Swarm initialized
✓ Launching Claude Code CLI...
✓ Claude Code launched with coordination prompt
```

**2. Active Work (Variable duration)**
```
Claude Code CLI is now running with your prompt:
- Spawning agents via Task tool
- Each agent works independently
- Agents coordinate via memory
- Progress tracked via TodoWrite
```

**3. Completion or Interruption**
- **Success**: All agents finish, results aggregated, summary shown
- **Ctrl+C**: Graceful shutdown, partial results saved
- **Error**: Error logged, state preserved for resume
- **Quota**: Claude Code session pauses/fails (see quota section)

---

## ⏹️ When Swarms Stop

### Natural Completion

**Swarm stops when**:
1. ✅ All agents mark their tasks as completed
2. ✅ Coordinator verifies completion
3. ✅ Results are aggregated
4. ✅ Summary is generated

**Example completion**:
```bash
✅ Swarm completed successfully!
📊 Summary:
   • Swarm ID: swarm_abc123
   • Total Agents: 5
   • Tasks Completed: 12
   • Runtime: 8m 34s
   • Files Created: 15

📁 Results saved to: ./swarm-runs/swarm_abc123/
```

### Manual Interruption

**You press Ctrl+C**:
```bash
^C
🛑 Shutting down swarm gracefully...
  • Stopping agent spawning
  • Saving current state
  • Collecting partial results

✓ Swarm paused
📊 Progress saved:
   • Completed: 7/12 tasks
   • State: ./swarm-runs/swarm_abc123/state.json
   • Resume with: npx claude-flow swarm resume swarm_abc123
```

**What gets saved**:
- Agent states and assignments
- Completed task results
- Memory/knowledge accumulated
- Work in progress (partial)

### Timeout

**Default timeout: 60 minutes**

```bash
# Set custom timeout
npx claude-flow swarm "task" --timeout 120  # 120 minutes

# What happens at timeout
⏰ Swarm timeout reached (60 minutes)
🛑 Gracefully stopping agents...
📊 Saving progress and partial results...
```

**Configurable timeouts**:
```bash
--timeout <minutes>                # Overall swarm timeout (default: 60)
--task-timeout-minutes <minutes>   # Per-task timeout (default: 59)
```

### Error Conditions

**Swarm stops on**:

1. **Agent Failure**:
```bash
❌ Agent coder-1 failed: Unable to write file (permission denied)
🔄 Reassigning task to coder-2...
```

2. **Claude Code Crash**:
```bash
❌ Claude Code CLI process exited unexpectedly
💾 State saved to: ./swarm-runs/swarm_abc123/
🔄 You can resume with: npx claude-flow swarm resume swarm_abc123
```

3. **System Resource Issues**:
```bash
⚠️  High memory usage detected (95%)
🛑 Pausing agent spawning
💾 Saving current state...
```

---

## 🔄 Running Multiple Coordinators

### Yes, You Can Run Multiple Swarms!

**Concurrent execution**:
```bash
# Terminal 1
$ npx claude-flow swarm "build backend API" --background
✓ Swarm swarm_backend_abc123 started in background

# Terminal 2
$ npx claude-flow swarm "build frontend UI" --background
✓ Swarm swarm_frontend_xyz789 started in background

# Terminal 3
$ npx claude-flow swarm status
🐝 Active Swarms:
  1. swarm_backend_abc123 - Running (5 agents, 40% complete)
  2. swarm_frontend_xyz789 - Running (5 agents, 25% complete)
```

### Resource Considerations

```mermaid
graph TB
    You[Your Machine] -->|spawns| S1[Swarm 1]
    You -->|spawns| S2[Swarm 2]
    You -->|spawns| S3[Swarm 3]

    S1 -->|5 agents| CC1[5 Claude Code Sessions]
    S2 -->|5 agents| CC2[5 Claude Code Sessions]
    S3 -->|3 agents| CC3[3 Claude Code Sessions]

    CC1 -.->|shares| CPU[CPU/Memory]
    CC2 -.->|shares| CPU
    CC3 -.->|shares| CPU

    CPU -.->|limit| Quota[Claude Code Quota]

    style You fill:#87CEEB,stroke:#4682B4
    style CPU fill:#FFE4B5,stroke:#DAA520
    style Quota fill:#FFA07A,stroke:#FF6347,stroke-width:2px
```

**Practical limits**:
- **System resources**: Each Claude Code session uses ~200-500MB RAM
- **Claude Code quota**: All swarms share your subscription quota
- **File locks**: Multiple swarms in same directory can cause conflicts

**Best practices**:

✅ **Good**:
```bash
# Different projects, different directories
cd ~/projects/backend && npx claude-flow swarm "build API" --background
cd ~/projects/frontend && npx claude-flow swarm "build UI" --background
```

❌ **Bad**:
```bash
# Same directory, conflicting file operations
cd ~/project && npx claude-flow swarm "task 1" --background
cd ~/project && npx claude-flow swarm "task 2" --background  # May conflict!
```

### Monitoring Multiple Swarms

**Status command**:
```bash
$ npx claude-flow swarm status

🐝 Swarm Status Report
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 Summary:
  Active: 2 swarms
  Paused: 1 swarm
  Completed Today: 3 swarms

🔴 Active Swarms:
  1. swarm_abc123 (backend-api)
     Status: Running
     Progress: 7/12 tasks (58%)
     Agents: 5 active
     Runtime: 12m 34s

  2. swarm_xyz789 (frontend-ui)
     Status: Running
     Progress: 3/8 tasks (37%)
     Agents: 4 active
     Runtime: 8m 12s

⏸️  Paused Swarms:
  3. swarm_def456 (database-migration)
     Paused: 2h ago
     Progress: 5/10 tasks (50%)
     Resume: npx claude-flow swarm resume swarm_def456
```

---

## 📊 Quota Management

### Understanding Claude Code Quotas

**What counts against quota**:
- ✅ Each agent conversation message
- ✅ Each file read/write operation
- ✅ Each code generation request
- ✅ Token usage by all agents combined

**What doesn't count**:
- ❌ Swarm coordinator logic (JavaScript)
- ❌ MCP tool calls (metadata only)
- ❌ Memory storage operations
- ❌ Task decomposition/planning

### What Happens When You Hit Quota

```mermaid
sequenceDiagram
    participant S as Swarm
    participant CC as Claude Code CLI
    participant API as Claude API

    S->>CC: Agent requests work
    CC->>API: Make API request
    API-->>CC: ⚠️ Rate limit / Quota exceeded
    CC-->>S: Error: Rate limit
    S->>S: Handle gracefully

    alt Quota Type: Rate Limit
        S->>S: Wait and retry
        Note over S: Built-in backoff
    else Quota Type: Hard Limit
        S->>S: Pause swarm
        S->>S: Save state
        Note over S: User must upgrade
    end
```

### Scenario 1: Rate Limit (Temporary)

**What happens**:
```bash
⚠️  Rate limit reached
⏸️  Pausing agent spawning for 60s...
🔄 Retrying in: 59s... 58s... 57s...
✓ Rate limit cleared, resuming...
```

**Swarm behavior**:
- Automatically waits and retries
- Uses exponential backoff
- Continues when quota refreshes
- No manual intervention needed

**Duration**: Typically 1-5 minutes

### Scenario 2: Daily/Monthly Quota Exceeded

**What happens**:
```bash
❌ Claude Code quota exceeded
📊 Current usage:
   • Daily messages: 1000/1000 (100%)
   • Monthly tokens: 50M/50M (100%)

🛑 Swarm paused: swarm_abc123
💾 Progress saved: 8/12 tasks completed
📧 Action required: Upgrade plan or wait for reset

⏰ Quota resets:
   • Daily: in 4h 23m
   • Monthly: in 12d 8h
```

**Your options**:

1. **Wait for reset**:
```bash
# Resume after quota resets
$ npx claude-flow swarm resume swarm_abc123
```

2. **Upgrade subscription**:
```bash
# Then resume immediately
$ npx claude-flow swarm resume swarm_abc123
```

3. **Use --executor fallback** (no AI):
```bash
# Basic execution without Claude
$ npx claude-flow swarm "task" --executor
```

### Monitoring Quota Usage

**Check current usage**:
```bash
$ claude usage  # If Claude Code CLI supports it

# Or monitor swarm metrics
$ npx claude-flow swarm status --detailed

📊 Resource Usage (Current Session):
  Messages sent: 234
  Tokens used: ~450K
  Estimated quota: 45% of daily limit
```

### Quota-Aware Strategies

**1. Limit agent count**:
```bash
# Fewer agents = less quota usage
npx claude-flow swarm "task" --max-agents 3
```

**2. Use simpler strategies**:
```bash
# Sequential uses less parallel quota
npx claude-flow swarm "task" --mode centralized
```

**3. Set task timeouts**:
```bash
# Prevent runaway agent conversations
npx claude-flow swarm "task" --task-timeout-minutes 10
```

**4. Background execution with monitoring**:
```bash
# Start and monitor separately
npx claude-flow swarm "task" --background --monitor
```

---

## 📝 Working with Specs

### Do You Need Specs Ready?

**Short answer**: No, but it helps!

### Scenario 1: No Specs Yet (Discovery Mode)

**You can start with just an idea**:
```bash
cd ~/myproject
npx claude-flow swarm "I want to build a REST API for managing users"
```

**What happens**:
```
🔍 Researcher Agent: Analyzing requirements...
   • Researching REST API best practices
   • Identifying standard CRUD operations
   • Suggesting authentication approaches

📋 Specification Agent: Creating specs...
   • Generating API spec document
   • Creating data model
   • Documenting endpoints

💾 Saved to: ./specs/api-specification.md
```

**Swarm creates specs for you!**

### Scenario 2: Have Specs (Production Mode)

**Point to existing specs**:
```bash
cd ~/myproject
npx claude-flow swarm "Build the system according to ./docs/specs/api-spec.md"
```

**Or embed specs in prompt**:
```bash
npx claude-flow swarm "Build REST API with:
- User CRUD operations
- JWT authentication
- PostgreSQL database
- OpenAPI documentation
- 80% test coverage

See complete specs in: ./docs/requirements.md"
```

**Better**: Swarm prompt reads the file:
```
🐝 Swarm Coordinator analyzing objective...
📄 Reading: ./docs/requirements.md
📄 Reading: ./docs/api-spec.md
✓ Specs loaded, creating execution plan...
```

### Recommended Spec Structure

**Option A: Single comprehensive file**:
```
myproject/
├── SPECS.md          ← Point swarm here
├── src/
└── tests/
```

```bash
npx claude-flow swarm "Implement everything in SPECS.md"
```

**Option B: Modular specs** (better for large projects):
```
myproject/
├── docs/
│   ├── requirements.md
│   ├── architecture.md
│   ├── api-spec.md
│   └── test-plan.md
├── src/
└── tests/
```

```bash
npx claude-flow swarm "Build system per docs/ specifications"
```

**Option C: In-prompt specs** (small projects):
```bash
npx claude-flow swarm "
Build REST API with:

## Requirements
- User registration and login
- CRUD for blog posts
- Comments on posts

## Tech Stack
- Node.js + Express
- PostgreSQL
- JWT auth

## Success Criteria
- All endpoints working
- 80% test coverage
- API documentation
"
```

### How Swarm Uses Specs

```mermaid
sequenceDiagram
    participant U as User
    participant S as Swarm
    participant R as Researcher Agent
    participant A as Architect Agent
    participant C as Coder Agents

    U->>S: "Build per ./docs/spec.md"
    S->>S: Parse objective
    S->>R: Spawn researcher
    R->>R: Read ./docs/spec.md
    R->>R: Analyze requirements
    R->>Memory: Store findings

    S->>A: Spawn architect
    A->>Memory: Retrieve requirements
    A->>A: Design system
    A->>Memory: Store architecture

    S->>C: Spawn coders
    C->>Memory: Retrieve architecture
    C->>C: Implement features
    C->>Memory: Store results

    S->>U: Present completed system
```

### Iterative Development

**Start broad, refine with feedback**:

```bash
# Round 1: Explore and plan
$ npx claude-flow swarm "Design REST API for user management"
# Creates: ./specs/api-design.md

# Review specs, make changes
$ vim ./specs/api-design.md

# Round 2: Implementation
$ npx claude-flow swarm "Implement ./specs/api-design.md with tests"
# Creates: ./src/api/, ./tests/

# Round 3: Refinement
$ npx claude-flow swarm "Add rate limiting and caching to API"
# Updates existing code
```

### Memory-Based Context

**Swarm remembers previous work**:
```bash
# Session 1
$ npx claude-flow swarm "Research best practices for API auth"
💾 Findings saved to memory: swarm/auth-research

# Session 2 (same directory)
$ npx claude-flow swarm "Implement API auth"
🧠 Loading previous context: swarm/auth-research
✓ Using findings from previous session
```

**Memory persists in**: `.claude-flow/memory.db`

---

## 🎯 Best Practices

### 1. Directory Structure

**Recommended**:
```
project/
├── .claude-flow/          # Auto-created by swarm
│   ├── memory.db          # Shared memory
│   └── swarm-runs/        # Execution logs
├── docs/
│   ├── specs/             # Requirements & specs
│   └── architecture/      # Design docs
├── src/                   # Generated code
└── tests/                 # Generated tests
```

**Run swarm from project root**:
```bash
cd ~/project
npx claude-flow swarm "Build feature X"
```

### 2. Incremental Development

**Start small, build up**:
```bash
# Day 1: Foundation
npx claude-flow swarm "Set up project structure and basic API"

# Day 2: Core features
npx claude-flow swarm "Implement user CRUD operations"

# Day 3: Extensions
npx claude-flow swarm "Add authentication and authorization"

# Day 4: Quality
npx claude-flow swarm "Achieve 90% test coverage and add docs"
```

### 3. Monitoring Long-Running Swarms

**Terminal 1** (swarm):
```bash
npx claude-flow swarm "complex task" --monitor
```

**Terminal 2** (status):
```bash
watch -n 30 'npx claude-flow swarm status'
# Updates every 30 seconds
```

### 4. Resource Management

**Conservative** (low resources):
```bash
npx claude-flow swarm "task" \
  --max-agents 3 \
  --mode centralized \
  --task-timeout-minutes 15
```

**Aggressive** (plenty of resources):
```bash
npx claude-flow swarm "task" \
  --max-agents 8 \
  --mode distributed \
  --parallel \
  --timeout 180
```

---

## 🚨 Troubleshooting

### Swarm Won't Start

**Check Claude Code CLI**:
```bash
which claude
# Should return: /usr/local/bin/claude (or similar)

claude --version
# Should show version
```

**If not found**:
```bash
npm install -g @anthropic-ai/claude-code
```

### Swarm Hangs

**Check agent status**:
```bash
# See what agents are doing
npx claude-flow swarm status --detailed

# Check logs
cat .claude-flow/swarm-runs/swarm_*/swarm.log
```

**Force stop**:
```bash
# Graceful
Ctrl+C

# Force kill (last resort)
pkill -9 -f "claude-flow swarm"
```

### Out of Memory

**Reduce agent count**:
```bash
npx claude-flow swarm "task" --max-agents 2
```

**Monitor usage**:
```bash
# While swarm runs
ps aux | grep claude | awk '{sum+=$6} END {print sum/1024 " MB"}'
```

### Quota Issues

**Check usage**:
```bash
# See swarm impact
npx claude-flow swarm status --metrics

# Estimate quota usage
npx claude-flow swarm "task" --dry-run
```

---

## 📋 Quick Reference

### Common Commands

```bash
# Basic swarm
npx claude-flow swarm "objective"

# With specs
npx claude-flow swarm "Implement ./docs/spec.md"

# Background mode
npx claude-flow swarm "task" --background

# Limited resources
npx claude-flow swarm "task" --max-agents 3 --timeout 30

# Resume paused
npx claude-flow swarm resume swarm_abc123

# Check status
npx claude-flow swarm status

# Monitor active
npx claude-flow swarm monitor swarm_abc123

# List all
npx claude-flow swarm list
```

### Flags

```bash
--max-agents <n>         # Agent limit (default: 5)
--timeout <min>          # Overall timeout (default: 60)
--background             # Run in background
--monitor                # Real-time monitoring
--strategy <type>        # auto|development|research|etc
--mode <type>            # centralized|distributed|mesh|etc
--dry-run                # Show plan without executing
--verbose                # Detailed logging
```

---

## 🎓 Summary

**Key Takeaways**:

1. **Swarms run until completion or interruption**
   - Natural completion when all tasks done
   - Graceful shutdown on Ctrl+C
   - Timeout protection (default 60min)

2. **Multiple swarms can run concurrently**
   - Share system resources
   - Share Claude Code quota
   - Keep in separate directories

3. **Quota is shared across all agents**
   - Monitor usage carefully
   - Swarm pauses if quota exceeded
   - Can resume after reset

4. **Specs are optional but helpful**
   - Can start with just an idea
   - Swarm can create specs
   - Better results with upfront specs
   - Can iterate incrementally

**Next Steps**: Try a simple swarm in a test directory to see the full lifecycle!
