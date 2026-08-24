# Status Scanning Investigation

**Part of**: Investigation 08 - 24/7 Automation
**Status**: 🔴 Not Started
**Priority**: High

---

## 🎯 Objective

Design an automated watcher agent that:
- Continuously scans system status
- Detects running tasks and their health
- Sends status to webhooks for analysis
- Notifies users of system state
- Launches automatically and runs in background

**Why Important**: Enables monitoring, health checks, and proactive issue detection.

---

## 🔍 Key Questions

1. **Status Sources**:
   - What MCP tools provide status information?
   - What file system locations contain state?
   - How do we detect running processes?
   - What metrics should we track?

2. **Watcher Agent**:
   - How does it launch automatically?
   - How often should it scan?
   - What triggers immediate scans vs scheduled?
   - How does it persist its own state?

3. **Health Assessment**:
   - What defines "healthy" vs "unhealthy"?
   - When to alert vs when to wait?
   - How to detect hung processes?
   - What are early warning signs?

4. **Dashboard Design**:
   - What information to display?
   - Real-time vs historical views?
   - Mobile-friendly format?
   - Integration with statusline?

---

## 📋 Research Tasks

- [ ] Identify all MCP tools for status checking
- [ ] Map file system locations for state/logs
- [ ] Research process monitoring techniques
- [ ] Design watcher agent architecture
- [ ] Design health check algorithm
- [ ] Design alert rules (when to notify)
- [ ] Design real-time dashboard
- [ ] Create status scanning examples

---

## 📄 Deliverables

1. **status-sources.md** - All sources of status information
2. **scan-agent-design.md** - Watcher agent specification
3. **health-check-design.md** - Health assessment algorithm
4. **alert-rules.md** - When to alert vs wait
5. **dashboard-design.md** - Real-time status dashboard

---

## 📊 Status Sources to Map

### MCP Tools
```typescript
// From claude-flow MCP server
mcp__claude-flow__swarm_status      // Current swarm state
mcp__claude-flow__agent_metrics     // Agent performance
mcp__claude-flow__task_status       // Task progress
mcp__claude-flow__memory_usage      // Memory state
mcp__claude-flow__health_check      // System health
```

### File System
```
.claude-flow/
├── memory.db           // SQLite state
├── checkpoints/        // Saved states
└── logs/              // Execution logs

~/.orchestrator/
├── queue.db           // Task queue
├── state.json         // Current state
└── events.jsonl       // Event log
```

### Process Information
```bash
# Running swarms
ps aux | grep "claude-flow swarm"

# Resource usage
top, htop equivalent in Node.js

# Network activity (if needed)
```

---

## 🤖 Watcher Agent Design

### Core Loop
```typescript
while (true) {
  // 1. Scan all status sources
  const status = await scanStatus();

  // 2. Assess health
  const health = assessHealth(status);

  // 3. Send to webhook (if configured)
  await notifyWebhook({ status, health });

  // 4. Check for control commands
  const commands = await webhookResponse();

  // 5. Execute commands
  await executeCommands(commands);

  // 6. Wait for next scan
  await sleep(config.watcherInterval);
}
```

### Auto-Launch
- Launch on orchestrator start
- Run as separate process
- Restart on crash
- Graceful shutdown on orchestrator stop

---

## 🏥 Health Check Design

### Health Metrics
```typescript
interface HealthReport {
  overall: 'healthy' | 'warning' | 'critical';

  orchestrator: {
    status: 'running' | 'stopped' | 'crashed';
    uptime: number;
    lastActivity: Date;
  };

  queue: {
    pending: number;
    running: number;
    completed: number;
    failed: number;
  };

  quota: {
    estimated: number; // 0.0-1.0
    status: 'available' | 'warning' | 'exceeded';
  };

  tasks: {
    activeCount: number;
    hungTasks: string[]; // Tasks running too long
    errorRate: number;
  };

  resources: {
    cpu: number;
    memory: number;
    disk: number;
  };
}
```

### Alert Rules
- **Immediate Alert**: orchestrator crashed, quota exceeded unexpected
- **Warning**: high error rate, hung task, quota approaching limit
- **Info**: task completed, orchestrator idle
- **No Alert**: normal operations

---

## 📱 Dashboard Design

### Real-Time View
```
╔════════════════════════════════════════╗
║ 24/7 Automation Status                 ║
╠════════════════════════════════════════╣
║ Orchestrator: ● Running (2h 15m)       ║
║ Queue: 3 pending, 1 running, 12 done   ║
║ Quota: ████████░░ 85% used             ║
║ Health: ✓ All systems healthy          ║
╠════════════════════════════════════════╣
║ Current Task:                          ║
║   • build-user-api (25m elapsed)       ║
║   • Progress: 60%                      ║
║   • Agents: 5 active                   ║
╠════════════════════════════════════════╣
║ Recent Activity:                       ║
║   ✓ admin-dashboard completed          ║
║   ✓ payment-service completed          ║
║   ⚠ db-migration failed (retrying)     ║
╚════════════════════════════════════════╝
```

---

## 🔗 Dependencies

**Depends On**:
- 02-event-system (what events to monitor)
- 03-webhook-integration (where to send status)

**Enables**:
- 08-architecture (how watcher integrates)
- 09-implementation-plan (Phase 5 implementation)

---

## ✅ Success Criteria

- [ ] All status sources documented
- [ ] Watcher agent design complete
- [ ] Health check algorithm validated
- [ ] Alert rules are clear and actionable
- [ ] Dashboard design is user-friendly
- [ ] Can detect all critical conditions

---

## 📊 Progress

**Started**: Not started
**Target Completion**: Week 3 (by 2025-10-29)
**Status**: Pending completion of 02-event-system

---

## 📝 Notes

- Watcher should have minimal overhead
- Don't spam alerts - be intelligent
- Dashboard should work in terminal (blessed, ink)
- Consider integration with enhanced statusline
- Webhook status can be analyzed by external AI
