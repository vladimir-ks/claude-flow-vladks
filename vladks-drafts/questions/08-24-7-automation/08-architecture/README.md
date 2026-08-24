# Architecture Design

**Part of**: Investigation 08 - 24/7 Automation
**Status**: 🔴 Not Started
**Priority**: Critical (Final Design)

---

## 🎯 Objective

Design the complete architecture for the 24/7 automation system based on all research:
- System components and their interactions
- Integration points with claude-flow
- Data architecture and schemas
- API design (CLI and webhook)
- Deployment strategy

**Why Critical**: This is the blueprint for implementation.

---

## 🔍 Key Questions

1. **System Components**:
   - What are the major components?
   - How do they communicate?
   - What are the boundaries?
   - How do they scale?

2. **Integration Strategy**:
   - How does it extend claude-flow?
   - Where do hooks connect?
   - How do MCP tools integrate?
   - What modifications are needed?

3. **Data Architecture**:
   - What databases/storage do we need?
   - What are the schemas?
   - How is state managed?
   - How is data synchronized?

4. **Deployment**:
   - How is it packaged?
   - How is it installed?
   - How is it upgraded?
   - How does it coexist with upstream?

---

## 📋 Synthesis Tasks

- [ ] Synthesize all research findings
- [ ] Design system architecture
- [ ] Design component interactions
- [ ] Design integration points
- [ ] Design data schemas
- [ ] Design CLI interface
- [ ] Design webhook API
- [ ] Design deployment strategy
- [ ] Validate design against requirements

---

## 📄 Deliverables

1. **system-architecture.md** - High-level system design
2. **component-design.md** - Detailed component specifications
3. **integration-points.md** - Hooks + MCP integration design
4. **data-architecture.md** - Database schemas and data flow
5. **api-design.md** - CLI and REST API specifications
6. **deployment-strategy.md** - Installation and upgrade process

---

## 🏗️ System Architecture Overview

### Layer Model
```
┌─────────────────────────────────────────────────┐
│              User Interface Layer               │
│  ┌──────────────┐  ┌──────────────┐  ┌────────┐│
│  │  CLI (ccs)   │  │  Dashboard   │  │ Webhook││
│  │   Commands   │  │  (blessed)   │  │   API  ││
│  └──────┬───────┘  └──────┬───────┘  └───┬────┘│
└─────────┼─────────────────┼──────────────┼─────┘
          │                 │              │
┌─────────┼─────────────────┼──────────────┼─────┐
│         │   Orchestrator Core             │     │
│  ┌──────▼──────────────────▼──────────────▼───┐ │
│  │      Task Scheduler & Queue Manager        │ │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐ │ │
│  │  │ Queue DB │  │  State   │  │  Quota   │ │ │
│  │  │(SQLite)  │  │ Manager  │  │ Manager  │ │ │
│  │  └──────────┘  └──────────┘  └──────────┘ │ │
│  └──────┬────────────────┬──────────┬─────────┘ │
└─────────┼────────────────┼──────────┼───────────┘
          │                │          │
┌─────────┼────────────────┼──────────┼───────────┐
│         │  Integration Layer          │         │
│  ┌──────▼────────┐  ┌────▼──────┐  ┌▼─────────┐│
│  │  Hook System  │  │    MCP    │  │ Watcher  ││
│  │  (Pre/Post)   │  │   Tools   │  │  Agent   ││
│  └───────────────┘  └───────────┘  └──────────┘│
└─────────┼────────────────┼──────────────────────┘
          │                │
┌─────────▼────────────────▼──────────────────────┐
│            Claude Flow (Upstream)               │
│  ┌───────────────────────────────────────────┐  │
│  │    Swarm/Hive Execution Engine            │  │
│  └───────────────────────────────────────────┘  │
└─────────────────────────────────────────────────┘
```

### Key Components

1. **Task Queue Manager**:
   - SQLite-based persistent queue
   - Priority scheduling
   - Dependency resolution
   - CRUD operations

2. **Quota Manager**:
   - Error pattern detection
   - Wait time calculation
   - Resume scheduling
   - Predictive tracking

3. **State Manager**:
   - Checkpoint creation
   - Resume from checkpoint
   - State persistence
   - Recovery on crash

4. **Hook Integration**:
   - PostToolUse for error detection
   - SessionEnd for state persistence
   - Custom hooks for orchestration

5. **Watcher Agent**:
   - Status scanning
   - Health monitoring
   - Webhook notifications
   - Auto-launching

6. **Webhook Service**:
   - Send notifications
   - Receive control commands
   - CRUD on queue
   - Configuration updates

---

## 🔌 Integration Points

### Minimal Upstream Modifications
**ONLY modify**: `.claude/settings.json` (add hooks)

### Hook Integration
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash(npx claude-flow swarm|hive)",
        "hooks": [{
          "type": "command",
          "command": "~/vladks/features/24-7-automation/hooks/quota-detector.sh"
        }]
      }
    ],
    "Stop": [
      {
        "hooks": [{
          "type": "command",
          "command": "~/vladks/features/24-7-automation/hooks/state-checkpoint.sh"
        }]
      }
    ]
  }
}
```

### MCP Tool Usage
- `mcp__claude-flow__query_control` - pause/resume
- `mcp__claude-flow__memory_usage` - persist state
- `mcp__claude-flow__swarm_status` - monitor execution
- `mcp__claude-flow__task_orchestrate` - coordinate tasks

---

## 💾 Data Architecture

### Queue Database (SQLite)
Located: `~/.orchestrator/queue.db`

**Schema** (from requirements-24-7-system.md):
- tasks table
- execution_log table
- quota_usage table
- checkpoints table

### State Files
```
~/.orchestrator/
├── queue.db                 # Task queue
├── state.json              # Current orchestrator state
├── events.jsonl            # Event log
├── checkpoints/            # State snapshots
└── logs/                   # Execution logs
```

---

## 📁 vladks Directory Structure

```
vladks/features/24-7-automation/
├── orchestrator/
│   ├── task-queue.ts          # Queue management
│   ├── quota-manager.ts        # Quota detection/handling
│   ├── state-manager.ts        # Checkpointing
│   ├── scheduler.ts            # Task scheduling
│   └── orchestrator.ts         # Main loop
├── hooks/
│   ├── quota-detector.sh       # Detect quota errors
│   ├── state-checkpoint.sh     # Save state
│   └── task-monitor.sh         # Track progress
├── watcher/
│   ├── watcher-agent.ts        # Status scanner
│   └── health-check.ts         # Health monitoring
├── webhook/
│   ├── webhook-server.ts       # Webhook endpoint
│   └── command-executor.ts     # Execute commands
├── cli/
│   ├── queue-commands.ts       # ccs queue *
│   ├── status-commands.ts      # ccs status/logs
│   └── config-commands.ts      # ccs config *
├── config/
│   └── schema.json             # Config schema
└── README.md
```

---

## 🔗 Dependencies

**Depends On**: ALL previous investigations

**Synthesizes**:
- 02-event-system (hook integration)
- 03-webhook-integration (webhook design)
- 04-status-scanning (watcher design)
- 05-configuration (config system)
- 06-recurring-tasks (scheduler)
- 07-upstream-research (best practices)

**Enables**:
- 09-implementation-plan (implementation roadmap)

---

## ✅ Success Criteria

- [ ] Architecture addresses all requirements
- [ ] Integration strategy minimizes upstream changes
- [ ] Data architecture supports all features
- [ ] API design is intuitive and complete
- [ ] Deployment strategy is practical
- [ ] Design is validated against use cases

---

## 📊 Progress

**Started**: Not started
**Target Completion**: Week 4 (by 2025-11-05)
**Status**: Pending all research investigations

---

## 📝 Notes

- This synthesizes ALL research into concrete design
- Must validate against requirements-24-7-system.md
- Focus on minimal upstream modifications
- Keep architecture simple and maintainable
- Document all design decisions (ADRs)
