# Overnight Automation: Running Swarms While You Sleep

This guide shows you how to automate swarm/hive execution for overnight runs with automatic quota handling and task queuing.

---

## 🎯 Goal

Run multiple swarms overnight that:
- ✅ Process a queue of tasks with prepared specs
- ✅ Automatically pause when quota reached
- ✅ Auto-resume after quota resets (5 hours)
- ✅ Continue until all tasks complete
- ✅ Generate reports for morning review

---

## 🏗️ Architecture

```mermaid
graph TB
    User[👤 You go to sleep] -->|start| Orchestrator[🎭 Task Orchestrator]

    Orchestrator -->|reads| Queue[(📋 Task Queue<br/>tasks.json)]

    Orchestrator -->|spawns| Task1[Task 1: Swarm 1]
    Task1 -->|completes| Orchestrator

    Orchestrator -->|spawns| Task2[Task 2: Swarm 2]
    Task2 -.->|quota hit!| Pause[⏸️ Pause State]

    Pause -->|wait| Timer[⏰ 5-hour Timer]
    Timer -->|quota reset| Resume[🔄 Auto-Resume]

    Resume -->|continue| Task2
    Task2 -->|completes| Orchestrator

    Orchestrator -->|spawns| Task3[Task 3: Swarm 3]
    Task3 -->|completes| Orchestrator

    Orchestrator -->|all done| Report[📊 Generate Report]
    Report -->|email/save| Wake[☀️ You wake up]

    style Orchestrator fill:#FFD700,stroke:#FF8C00,stroke-width:2px
    style Pause fill:#FFA07A,stroke:#FF6347,stroke-width:2px
    style Timer fill:#FFE4B5,stroke:#DAA520
    style Resume fill:#90EE90,stroke:#228B22,stroke-width:2px
    style Report fill:#87CEEB,stroke:#4682B4
```

---

## 📋 Setup: Task Queue System

### 1. Create Task Queue File

**File**: `~/overnight-tasks/tasks.json`

```json
{
  "tasks": [
    {
      "id": "task-001",
      "name": "Build User API",
      "type": "swarm",
      "objective": "Implement user management API from specs/user-api.md",
      "specs": "./specs/user-api.md",
      "directory": "./projects/user-service",
      "priority": "high",
      "maxAgents": 5,
      "timeout": 60,
      "enabled": true
    },
    {
      "id": "task-002",
      "name": "Payment Integration",
      "type": "hive",
      "objective": "Design and implement payment processing from specs/payments.md",
      "specs": "./specs/payments.md",
      "directory": "./projects/payment-service",
      "priority": "high",
      "maxAgents": 8,
      "timeout": 90,
      "enabled": true
    },
    {
      "id": "task-003",
      "name": "Admin Dashboard",
      "type": "swarm",
      "objective": "Build React admin dashboard from specs/admin-ui.md",
      "specs": "./specs/admin-ui.md",
      "directory": "./projects/admin-dashboard",
      "priority": "medium",
      "maxAgents": 4,
      "timeout": 45,
      "enabled": true
    },
    {
      "id": "task-004",
      "name": "Database Migration",
      "type": "hive",
      "objective": "Plan and execute database migration per specs/db-migration.md",
      "specs": "./specs/db-migration.md",
      "directory": "./projects/database",
      "priority": "low",
      "maxAgents": 6,
      "timeout": 120,
      "enabled": false
    }
  ],
  "config": {
    "maxConcurrent": 1,
    "quotaCheckInterval": 300,
    "quotaWaitTime": 18000,
    "retryAttempts": 3,
    "notifyEmail": "you@example.com",
    "logDirectory": "./overnight-tasks/logs"
  }
}
```

### 2. Create Orchestrator Script

**File**: `~/overnight-tasks/orchestrator.js`

```javascript
#!/usr/bin/env node
/**
 * Overnight Task Orchestrator
 * Runs multiple swarm/hive tasks with automatic quota handling
 */

import { promises as fs } from 'fs';
import { spawn } from 'child_process';
import path from 'path';

class TaskOrchestrator {
  constructor(configPath) {
    this.configPath = configPath;
    this.config = null;
    this.tasks = [];
    this.currentTask = null;
    this.results = [];
    this.startTime = Date.now();
  }

  async initialize() {
    console.log('🎭 Initializing Task Orchestrator...\n');

    // Load config
    const configData = await fs.readFile(this.configPath, 'utf8');
    this.config = JSON.parse(configData);
    this.tasks = this.config.tasks.filter(t => t.enabled);

    // Create log directory
    await fs.mkdir(this.config.config.logDirectory, { recursive: true });

    console.log(`📋 Loaded ${this.tasks.length} tasks`);
    console.log(`⚙️  Max concurrent: ${this.config.config.maxConcurrent}`);
    console.log(`⏰ Quota wait time: ${this.config.config.quotaWaitTime / 3600}h\n`);
  }

  async executeTask(task) {
    console.log(`\n${'='.repeat(60)}`);
    console.log(`🚀 Starting Task: ${task.name}`);
    console.log(`   ID: ${task.id}`);
    console.log(`   Type: ${task.type}`);
    console.log(`   Directory: ${task.directory}`);
    console.log(`${'='.repeat(60)}\n`);

    this.currentTask = task;
    const startTime = Date.now();
    let attempts = 0;
    let success = false;

    while (attempts < this.config.config.retryAttempts && !success) {
      attempts++;
      console.log(`📊 Attempt ${attempts}/${this.config.config.retryAttempts}\n`);

      try {
        await this.runSwarm(task);
        success = true;
      } catch (error) {
        if (error.message.includes('quota') || error.message.includes('rate limit')) {
          console.log(`\n⚠️  Quota limit detected!`);
          await this.handleQuotaExceeded(task);
          // Will retry after quota reset
        } else if (attempts < this.config.config.retryAttempts) {
          console.log(`\n❌ Task failed: ${error.message}`);
          console.log(`   Retrying in 60 seconds...\n`);
          await this.sleep(60000);
        } else {
          throw error;
        }
      }
    }

    const duration = Math.floor((Date.now() - startTime) / 1000);

    this.results.push({
      task: task.name,
      id: task.id,
      success,
      attempts,
      duration,
      timestamp: new Date().toISOString()
    });

    if (success) {
      console.log(`\n✅ Task completed: ${task.name}`);
      console.log(`   Duration: ${this.formatDuration(duration)}`);
      console.log(`   Attempts: ${attempts}\n`);
    } else {
      console.log(`\n❌ Task failed after ${attempts} attempts: ${task.name}\n`);
    }
  }

  async runSwarm(task) {
    return new Promise((resolve, reject) => {
      const args = [
        'claude-flow',
        task.type, // swarm or hive
        task.objective,
        '--max-agents', String(task.maxAgents),
        '--timeout', String(task.timeout),
        '--background'
      ];

      // Change to task directory
      const cwd = path.resolve(task.directory);

      console.log(`💻 Command: npx ${args.join(' ')}`);
      console.log(`📁 Working directory: ${cwd}\n`);

      const process = spawn('npx', args, {
        cwd,
        stdio: ['ignore', 'pipe', 'pipe'],
        env: {
          ...process.env,
          CLAUDE_FLOW_AUTO_RESUME: 'true'
        }
      });

      let stdout = '';
      let stderr = '';

      process.stdout.on('data', (data) => {
        const text = data.toString();
        stdout += text;
        console.log(text);
      });

      process.stderr.on('data', (data) => {
        const text = data.toString();
        stderr += text;

        // Check for quota errors
        if (text.includes('quota') || text.includes('rate limit')) {
          process.kill();
          reject(new Error('Quota exceeded'));
        } else {
          console.error(text);
        }
      });

      process.on('close', (code) => {
        if (code === 0) {
          resolve({ stdout, stderr });
        } else {
          reject(new Error(`Process exited with code ${code}`));
        }
      });

      process.on('error', (error) => {
        reject(error);
      });
    });
  }

  async handleQuotaExceeded(task) {
    console.log(`\n${'='.repeat(60)}`);
    console.log(`⏸️  QUOTA EXCEEDED - Pausing Execution`);
    console.log(`${'='.repeat(60)}\n`);

    const waitSeconds = this.config.config.quotaWaitTime;
    const waitHours = waitSeconds / 3600;

    console.log(`⏰ Waiting ${waitHours} hours for quota reset...`);
    console.log(`   Current time: ${new Date().toLocaleTimeString()}`);
    console.log(`   Resume time: ${new Date(Date.now() + waitSeconds * 1000).toLocaleTimeString()}\n`);

    // Save state
    await this.saveState(task, 'paused_quota');

    // Wait for quota reset with progress updates
    const interval = 300000; // 5 minutes
    let elapsed = 0;

    while (elapsed < waitSeconds * 1000) {
      await this.sleep(interval);
      elapsed += interval;

      const remaining = (waitSeconds * 1000 - elapsed) / 3600000;
      console.log(`   ⏳ Remaining: ${remaining.toFixed(1)} hours`);
    }

    console.log(`\n✅ Quota should be reset now`);
    console.log(`🔄 Resuming task: ${task.name}\n`);
  }

  async saveState(task, status) {
    const statePath = path.join(this.config.config.logDirectory, 'orchestrator-state.json');
    const state = {
      currentTask: task,
      status,
      timestamp: new Date().toISOString(),
      results: this.results
    };

    await fs.writeFile(statePath, JSON.stringify(state, null, 2));
    console.log(`💾 State saved: ${statePath}\n`);
  }

  async run() {
    console.log(`\n🌙 Starting Overnight Task Execution`);
    console.log(`   Start time: ${new Date().toLocaleString()}`);
    console.log(`   Tasks queued: ${this.tasks.length}\n`);

    for (const task of this.tasks) {
      try {
        await this.executeTask(task);
      } catch (error) {
        console.error(`\n❌ Fatal error in task ${task.name}:`, error.message);
        console.log(`   Continuing to next task...\n`);
      }
    }

    await this.generateReport();
    console.log(`\n☀️  All tasks completed! Have a great morning!\n`);
  }

  async generateReport() {
    console.log(`\n${'='.repeat(60)}`);
    console.log(`📊 EXECUTION REPORT`);
    console.log(`${'='.repeat(60)}\n`);

    const duration = Date.now() - this.startTime;
    const successful = this.results.filter(r => r.success).length;
    const failed = this.results.length - successful;

    console.log(`⏱️  Total duration: ${this.formatDuration(duration / 1000)}`);
    console.log(`✅ Successful: ${successful}`);
    console.log(`❌ Failed: ${failed}`);
    console.log(`📋 Total tasks: ${this.results.length}\n`);

    console.log(`Individual Results:`);
    console.log(`${'─'.repeat(60)}`);

    this.results.forEach(result => {
      const status = result.success ? '✅' : '❌';
      console.log(`${status} ${result.task}`);
      console.log(`   Duration: ${this.formatDuration(result.duration)}`);
      console.log(`   Attempts: ${result.attempts}`);
      console.log(`   Time: ${result.timestamp}\n`);
    });

    // Save report to file
    const reportPath = path.join(
      this.config.config.logDirectory,
      `report-${Date.now()}.json`
    );

    const report = {
      summary: {
        totalDuration: duration,
        successful,
        failed,
        total: this.results.length,
        completedAt: new Date().toISOString()
      },
      results: this.results
    };

    await fs.writeFile(reportPath, JSON.stringify(report, null, 2));
    console.log(`📄 Report saved: ${reportPath}\n`);

    // Optional: Send email notification
    if (this.config.config.notifyEmail) {
      console.log(`📧 Email notification would be sent to: ${this.config.config.notifyEmail}`);
      console.log(`   (Email sending not implemented in this example)\n`);
    }
  }

  formatDuration(seconds) {
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const secs = Math.floor(seconds % 60);

    if (hours > 0) {
      return `${hours}h ${minutes}m ${secs}s`;
    } else if (minutes > 0) {
      return `${minutes}m ${secs}s`;
    } else {
      return `${secs}s`;
    }
  }

  sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}

// Main execution
const configPath = process.argv[2] || './tasks.json';

const orchestrator = new TaskOrchestrator(configPath);

orchestrator.initialize()
  .then(() => orchestrator.run())
  .catch(error => {
    console.error('\n❌ Fatal orchestrator error:', error);
    process.exit(1);
  });
```

---

## 🚀 Usage

### Setup

```bash
# 1. Create task directory
mkdir ~/overnight-tasks
cd ~/overnight-tasks

# 2. Create tasks.json (use template above)
nano tasks.json

# 3. Create orchestrator.js (use script above)
nano orchestrator.js
chmod +x orchestrator.js

# 4. Prepare all your specs
mkdir specs
# Copy your spec files here:
# - specs/user-api.md
# - specs/payments.md
# - specs/admin-ui.md
# etc.

# 5. Test one task first
npx claude-flow swarm "Test task" --dry-run
```

### Run Overnight

```bash
# Start before going to bed
cd ~/overnight-tasks
node orchestrator.js tasks.json > overnight.log 2>&1 &

# Save process ID
echo $! > orchestrator.pid

# Check status
tail -f overnight.log

# Or use nohup for even more reliability
nohup node orchestrator.js tasks.json > overnight.log 2>&1 &
```

### Morning Review

```bash
# Check if still running
ps aux | grep orchestrator

# View log
cat overnight.log

# View report
cat logs/report-*.json | jq '.'

# Get summary
cat logs/report-*.json | jq '.summary'
```

---

## 🔧 Advanced Features

### 1. Quota Monitoring Script

**File**: `quota-monitor.js`

```javascript
#!/usr/bin/env node
/**
 * Real-time quota monitoring
 */

import { spawn } from 'child_process';

function checkQuotaStatus() {
  // This is a placeholder - actual implementation depends on
  // how you can check Claude Code quota

  // Option 1: Parse Claude CLI output
  const claude = spawn('claude', ['usage']);

  // Option 2: Check for rate limit errors in recent logs
  // Option 3: Track request counts locally

  return {
    available: true,
    percentage: 45, // % of quota used
    resetTime: Date.now() + 3600000 // 1 hour
  };
}

function shouldPause(status) {
  return status.percentage > 90; // Pause if >90% used
}

// Run every 5 minutes
setInterval(() => {
  const status = checkQuotaStatus();
  console.log(`📊 Quota: ${status.percentage}% used`);

  if (shouldPause(status)) {
    console.log(`⚠️  Approaching quota limit!`);
    // Signal orchestrator to pause
  }
}, 300000);
```

### 2. Smart Scheduling

**File**: `smart-scheduler.js`

```javascript
/**
 * Schedules tasks based on complexity and quota
 */

function optimizeTaskOrder(tasks) {
  // Sort by priority and estimated resource usage
  return tasks.sort((a, b) => {
    // High priority first
    if (a.priority !== b.priority) {
      const priorityMap = { high: 3, medium: 2, low: 1 };
      return priorityMap[b.priority] - priorityMap[a.priority];
    }

    // Then by estimated agent*minutes (smaller first)
    const aLoad = a.maxAgents * a.timeout;
    const bLoad = b.maxAgents * b.timeout;
    return aLoad - bLoad;
  });
}

function estimateCompletionTime(tasks) {
  // Estimate total time including quota waits
  let totalMinutes = 0;
  let currentQuota = 0;
  const quotaLimit = 1000; // Adjust based on your plan

  for (const task of tasks) {
    const taskLoad = task.maxAgents * task.timeout;

    if (currentQuota + taskLoad > quotaLimit) {
      // Will hit quota, add wait time
      totalMinutes += 300; // 5 hour wait
      currentQuota = 0;
    }

    totalMinutes += task.timeout;
    currentQuota += taskLoad;
  }

  return totalMinutes;
}
```

### 3. Resume from Checkpoint

```javascript
/**
 * Resume orchestrator from saved state
 */

async function resumeFromCheckpoint(statePath) {
  const state = JSON.parse(await fs.readFile(statePath, 'utf8'));

  console.log(`🔄 Resuming from checkpoint...`);
  console.log(`   Last task: ${state.currentTask.name}`);
  console.log(`   Status: ${state.status}`);
  console.log(`   Completed: ${state.results.length} tasks\n`);

  // Find remaining tasks
  const completedIds = state.results.map(r => r.id);
  const remaining = allTasks.filter(t => !completedIds.includes(t.id));

  return remaining;
}
```

---

## 📊 Execution Strategies

### Strategy 1: Sequential (Safest)

```json
{
  "config": {
    "maxConcurrent": 1,
    "quotaCheckInterval": 300
  }
}
```

**Pros**:
- No resource conflicts
- Easy to track
- Simple quota management

**Cons**:
- Slowest
- Underutilizes resources

### Strategy 2: Batch Processing

```json
{
  "config": {
    "maxConcurrent": 3,
    "quotaCheckInterval": 180,
    "batchSize": 3
  }
}
```

**Pros**:
- Better resource utilization
- Faster completion

**Cons**:
- Complex quota management
- Higher RAM usage

### Strategy 3: Priority-Based

```json
{
  "tasks": [
    { "priority": "critical", "maxAgents": 8 },
    { "priority": "high", "maxAgents": 5 },
    { "priority": "medium", "maxAgents": 3 },
    { "priority": "low", "maxAgents": 2 }
  ]
}
```

**Behavior**:
- Critical tasks run first with max resources
- Lower priority tasks use fewer agents
- Optimizes for important work

---

## 🛡️ Error Handling

### Handling Different Failures

```javascript
class ErrorHandler {
  handleError(error, task) {
    if (error.message.includes('quota')) {
      return 'WAIT_AND_RETRY'; // 5-hour wait
    }

    if (error.message.includes('permission denied')) {
      return 'SKIP'; // Can't fix automatically
    }

    if (error.message.includes('module not found')) {
      return 'INSTALL_DEPS'; // npm install first
    }

    if (error.message.includes('timeout')) {
      return 'RETRY_WITH_MORE_TIME'; // Increase timeout
    }

    return 'RETRY_LATER'; // Generic retry
  }
}
```

### Notification System

```javascript
async function notifyOnCompletion(results) {
  const failed = results.filter(r => !r.success);

  if (failed.length > 0) {
    // Send urgent notification
    await sendEmail({
      subject: `⚠️ ${failed.length} tasks failed overnight`,
      body: formatFailureReport(failed)
    });
  } else {
    // Success notification
    await sendEmail({
      subject: `✅ All ${results.length} tasks completed!`,
      body: formatSuccessReport(results)
    });
  }
}
```

---

## 📈 Monitoring Dashboard

### Real-time Status Check

```bash
# Create monitoring script
cat > monitor.sh << 'EOF'
#!/bin/bash

while true; do
  clear
  echo "=== Overnight Tasks Monitor ==="
  echo "Time: $(date)"
  echo ""

  # Check if orchestrator running
  if pgrep -f "orchestrator.js" > /dev/null; then
    echo "Status: ✅ Running"

    # Show current task
    tail -20 overnight.log | grep -E "Starting Task|completed|failed"

    # Show progress
    completed=$(grep -c "✅ Task completed" overnight.log)
    total=$(jq '.tasks | length' tasks.json)
    echo ""
    echo "Progress: $completed/$total tasks"
  else
    echo "Status: ⏹️  Not running"
  fi

  echo ""
  echo "Recent activity:"
  tail -10 overnight.log

  sleep 30
done
EOF

chmod +x monitor.sh
./monitor.sh
```

---

## 🎯 Best Practices

### 1. Prepare Everything Before Sleep

```bash
# Pre-flight checklist
cd ~/overnight-tasks

# ✅ All specs ready?
ls -lh specs/

# ✅ Task queue valid?
jq '.' tasks.json

# ✅ Test one task?
node orchestrator.js test-tasks.json

# ✅ Enough disk space?
df -h .

# ✅ Good internet connection?
ping -c 3 api.anthropic.com

# ✅ Start orchestrator
nohup node orchestrator.js tasks.json > overnight.log 2>&1 &
```

### 2. Conservative Resource Estimates

```json
{
  "tasks": [
    {
      "timeout": 90,  // Add 50% buffer
      "maxAgents": 5  // Don't max out
    }
  ]
}
```

### 3. Checkpoint Frequently

Save state after each task so you can resume if something crashes.

### 4. Test During Day First

Run the orchestrator during the day with 2-3 small tasks to verify everything works.

---

## 🎓 Summary

**What You Get**:
- 🌙 Overnight task execution
- 🔄 Automatic quota handling
- 📋 Task queue management
- 📊 Morning reports
- ⏸️ Resume from interruption

**Setup Time**: ~30 minutes
**Benefit**: Wake up to completed work!

The orchestrator handles all the complexity of quota management, retries, and task coordination while you sleep. Just prepare your specs and task queue, start it before bed, and review results in the morning!

---

## 📚 Files Summary

Create these files:
1. `~/overnight-tasks/tasks.json` - Task queue
2. `~/overnight-tasks/orchestrator.js` - Main script
3. `~/overnight-tasks/specs/` - Directory with all spec files
4. `~/overnight-tasks/monitor.sh` - Optional monitoring

Run:
```bash
node orchestrator.js tasks.json
```

That's it! 🚀
