# Claude Flow Hooks & Memory System - Complete Technical Explanation

**Date**: 2025-10-20
**Status**: Comprehensive Analysis
**Purpose**: Detailed explanation of hook mechanics and memory coordination

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [How Hooks Work Mechanically](#how-hooks-work-mechanically)
3. [Memory System Architecture](#memory-system-architecture)
4. [Data Written to Memory](#data-written-to-memory)
5. [Agent Coordination Dynamics](#agent-coordination-dynamics)
6. [Information Filtering](#information-filtering)
7. [Complete Hook Execution Flow](#complete-hook-execution-flow)
8. [Practical Examples](#practical-examples)

---

## Executive Summary

**Claude Flow uses a 3-layer coordination system:**

1. **Hooks Layer**: Intercepts operations (pre/post) and triggers actions
2. **Memory Layer**: SQLite database (`.swarm/memory.db`) for persistent storage
3. **Coordination Layer**: Namespaced data organization with filtering

**Key Insight**: Agents don't "share everything" - they write to **namespaced memory** with **metadata filters**, and other agents read only what's **relevant to their namespace/tags**.

---

## How Hooks Work Mechanically

### 1. Hook Registration & Priority

```typescript
// From: src/services/agentic-flow-hooks/hook-manager.ts

class AgenticHookManager {
  private hooks: Map<AgenticHookType, HookRegistration[]>

  register(registration: HookRegistration): void {
    // Hooks are sorted by priority (higher = earlier execution)
    const insertIndex = hookList.findIndex(h => h.priority < registration.priority)

    // Example priorities:
    // - pre-memory-store: 100 (runs first)
    // - memory-persist: 90 (runs after)
  }
}
```

**14 Hook Types Available**:

**Pre-Operation Hooks** (run BEFORE):
- `pre-task` - Before task starts
- `pre-edit` - Before file modification
- `pre-bash` - Before command execution

**Post-Operation Hooks** (run AFTER):
- `post-task` - After task completes
- `post-edit` - After file modification
- `post-bash` - After command execution
- `post-search` - After search operation

**Memory Hooks**:
- `pre-memory-store` - Before storing data
- `post-memory-store` - After storing data
- `pre-memory-retrieve` - Before retrieving data
- `post-memory-retrieve` - After retrieving data
- `memory-sync` - Synchronize memory across providers
- `memory-persist` - Create memory backups

**MCP Integration Hooks**:
- `mcp-initialized` - When MCP server starts
- `agent-spawned` - When agent is created
- `task-orchestrated` - When task is assigned
- `neural-trained` - When patterns are learned

**Session Hooks**:
- `session-end` - When session completes
- `session-restore` - When session is loaded
- `notify` - Custom notifications

### 2. Hook Execution Pipeline

```
User Action (e.g., file edit)
    ↓
[1] Hook Manager: Match applicable hooks
    ↓
[2] Filter by context (file type, namespace, agent)
    ↓
[3] Execute in priority order
    ↓
[4] Process side effects (memory writes, metrics, notifications)
    ↓
[5] Return result to operation
```

### 3. Hook Matcher (Smart Filtering)

```typescript
// From: src/services/agentic-flow-hooks/hook-manager.ts:148-161

// NOT all hooks run! Only MATCHED hooks
const matchedHooks: HookRegistration[] = [];
for (const hook of allHooks) {
  const matchResult = await this.hookMatcher.match(hook, context, payload);
  if (matchResult.matched) {
    matchedHooks.push(hook);
  }
}

// Example: 50 total hooks, only 3 match for "edit .js file"
// Matcher uses cache for 2-3x performance improvement
```

**Hook Matching Criteria**:
- File type/extension
- Namespace
- Agent type
- Operation type
- Custom conditions

### 4. Side Effects System

Hooks don't directly modify memory - they generate **side effects**:

```typescript
// From: src/services/agentic-flow-hooks/memory-hooks.ts:29-45

const sideEffects: SideEffect[] = [];

sideEffects.push({
  type: 'memory',      // Type of side effect
  action: 'store',     // What to do
  data: {              // Payload
    key: 'agent:task:result',
    value: taskData,
    namespace: 'coordination'
  }
});

sideEffects.push({
  type: 'metric',
  action: 'increment',
  data: { name: 'memory.compressions' }
});
```

**Side Effect Types**:
1. `memory` - Store/retrieve/sync data
2. `neural` - Train patterns
3. `metric` - Update performance counters
4. `notification` - Emit events
5. `log` - Write logs

---

## Memory System Architecture

### 1. SQLite Database Structure

**Location**: `.swarm/memory.db` (or `.hive-mind/memory.db`)

```sql
-- From: src/memory/shared-memory.js:22-66

CREATE TABLE memory_store (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  key TEXT NOT NULL,                    -- "agent:coder-1" or "task:12345"
  namespace TEXT NOT NULL DEFAULT 'default',  -- "swarm:agents" or "coordination"
  value TEXT NOT NULL,                  -- JSON-serialized data
  type TEXT NOT NULL DEFAULT 'json',    -- 'json' or 'string'
  metadata TEXT,                        -- JSON with swarmId, agentType, etc.
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  accessed_at INTEGER NOT NULL,
  access_count INTEGER NOT NULL DEFAULT 0,
  ttl INTEGER,                          -- Time-to-live in seconds
  expires_at INTEGER,                   -- When entry expires
  compressed INTEGER DEFAULT 0,         -- 1 if value is compressed
  size INTEGER NOT NULL DEFAULT 0,      -- Size in bytes
  tags TEXT,                            -- JSON array: ['agent', 'active', 'coder']
  UNIQUE(key, namespace)
);

-- Performance indexes
CREATE INDEX idx_memory_namespace ON memory_store(namespace);
CREATE INDEX idx_memory_expires ON memory_store(expires_at);
CREATE INDEX idx_memory_tags ON memory_store(tags);
```

### 2. Namespace Organization

**From**: `src/memory/swarm-memory.js:14-22`

```javascript
const SWARM_NAMESPACES = {
  AGENTS: 'swarm:agents',           // Agent metadata
  TASKS: 'swarm:tasks',             // Task information
  COMMUNICATIONS: 'swarm:communications',  // Agent messages
  CONSENSUS: 'swarm:consensus',     // Voting/decisions
  PATTERNS: 'swarm:patterns',       // Neural patterns
  METRICS: 'swarm:metrics',         // Performance data
  COORDINATION: 'swarm:coordination' // Shared state
};
```

**Additional Namespaces** (from hooks):
- `hooks:pre-task`
- `hooks:post-edit`
- `coordination`
- `agent-assignments`
- `neural-training`
- `command-history`
- `file-history`

### 3. Memory Layers

```
┌─────────────────────────────────────────┐
│  LRU Cache (In-Memory)                  │  ← Fast: 1000 items, 50MB
│  - Recently accessed data               │
│  - Hit rate tracking                    │
└─────────────────────────────────────────┘
              ↓ Cache Miss
┌─────────────────────────────────────────┐
│  SQLite Database (.swarm/memory.db)     │  ← Persistent
│  - Full data storage                    │
│  - Indexed by namespace/key/tags        │
└─────────────────────────────────────────┘
              ↓ Optional
┌─────────────────────────────────────────┐
│  Cross-Provider Sync (Future)           │  ← Multi-machine
│  - Sync to other swarms                 │
└─────────────────────────────────────────┘
```

### 4. Cache System

**From**: `src/memory/shared-memory.js:87-177`

```javascript
class LRUCache {
  constructor(maxSize = 1000, maxMemoryMB = 50)

  get(key) {
    if (this.cache.has(key)) {
      this.hits++
      return value.data  // Move to end (most recently used)
    }
    this.misses++
    return null
  }

  set(key, data, size) {
    // Evict least recently used if full
    while (this.currentMemory + size > this.maxMemory) {
      this._evictLRU()
    }
  }
}
```

**Cache Stats Example**:
```json
{
  "size": 127,
  "memoryUsage": 1048576,
  "memoryUsageMB": 1.0,
  "hitRate": 78.5,
  "evictions": 23,
  "utilizationPercent": 2.1
}
```

---

## Data Written to Memory

### Example 1: Pre-Task Hook

**From**: `bin/hooks.js:100-200`

```javascript
// When agent starts a task:
npx claude-flow@alpha hooks pre-task --description "Build REST API" --task-id "task-123"

// Hook writes to memory:
{
  key: "task:task-123",
  namespace: "hooks:pre-task",
  value: {
    taskId: "task-123",
    description: "Build REST API",
    agentId: "coder-1",
    status: "started",
    startedAt: "2025-10-20T14:30:00.000Z"
  },
  metadata: {
    hookType: "pre-task",
    agentId: "coder-1"
  }
}

// Also creates index entry:
{
  key: "task-index:1729434600000",
  namespace: "task-index",
  value: {
    taskId: "task-123",
    description: "Build REST API",
    timestamp: "2025-10-20T14:30:00.000Z"
  }
}
```

### Example 2: Post-Edit Hook

**From**: `bin/hooks.js:469-647`

```javascript
// After editing a file:
npx claude-flow@alpha hooks post-edit --file "src/api.js" --memory-key "edit:api:implementation"

// Hook writes to memory:
{
  key: "edit:edit-1729434700000-xyz",
  namespace: "hooks:post-edit",
  value: {
    file: "src/api.js",
    memoryKey: "edit:api:implementation",
    timestamp: "2025-10-20T14:31:40.000Z",
    editId: "edit-1729434700000-xyz",
    fileSize: 5432
  },
  metadata: {
    hookType: "post-edit",
    file: "src/api.js",
    formatted: true
  }
}

// Coordination entry (accessible by other agents):
{
  key: "edit:api:implementation",
  namespace: "coordination",
  value: {
    file: "src/api.js",
    editedAt: "2025-10-20T14:31:40.000Z",
    editId: "edit-1729434700000-xyz",
    enhanced: true
  }
}

// File history (for tracking):
{
  key: "file-history:src_api.js:1729434700000",
  namespace: "file-history",
  value: {
    file: "src/api.js",
    editId: "edit-1729434700000-xyz",
    timestamp: "2025-10-20T14:31:40.000Z"
  }
}
```

### Example 3: Agent Communication

**From**: `src/memory/swarm-memory.js:203-228`

```javascript
// Agent-to-agent message:
await swarmMemory.storeCommunication(
  'coder-1',      // From
  'reviewer-2',   // To
  {
    type: 'code-review-request',
    file: 'src/api.js',
    urgency: 'high'
  }
);

// Stored in memory:
{
  key: "comm:1729434800000-abc123",
  namespace: "swarm:communications",
  value: {
    id: "comm:1729434800000-abc123",
    fromAgent: "coder-1",
    toAgent: "reviewer-2",
    message: {
      type: "code-review-request",
      file: "src/api.js",
      urgency: "high"
    },
    swarmId: "default",
    timestamp: "2025-10-20T14:33:20.000Z"
  },
  ttl: 86400,  // Expires in 24 hours
  tags: ["communication", "code-review-request"],
  metadata: {
    fromAgent: "coder-1",
    toAgent: "reviewer-2",
    messageType: "code-review-request"
  }
}
```

### Example 4: Neural Patterns

**From**: `src/memory/swarm-memory.js:258-287`

```javascript
// Store a learned pattern:
await swarmMemory.storePattern('pattern-opt-api', {
  type: 'optimization',
  confidence: 0.85,
  pattern: 'cache-database-queries',
  context: {
    fileType: '.js',
    operation: 'database-query',
    improvement: '3x speedup'
  }
});

// Stored in memory:
{
  key: "pattern:pattern-opt-api",
  namespace: "swarm:patterns",
  value: {
    type: "optimization",
    confidence: 0.85,
    pattern: "cache-database-queries",
    context: { ... },
    swarmId: "default",
    createdAt: "2025-10-20T14:35:00.000Z",
    usageCount: 0,
    successRate: 0
  },
  tags: ["pattern", "optimization"],
  metadata: {
    swarmId: "default",
    patternType: "optimization",
    confidence: 0.85
  }
}
```

---

## Agent Coordination Dynamics

### How Information Flows Between Agents

```
Agent 1 (Coder)                    Shared Memory                Agent 2 (Reviewer)
     │                                  │                              │
     │ 1. Write to coordination         │                              │
     ├─────────────────────────────────►│                              │
     │   namespace: "coordination"      │                              │
     │   key: "review-needed:api.js"    │                              │
     │                                  │                              │
     │                                  │ 2. Read from coordination    │
     │                                  │◄─────────────────────────────┤
     │                                  │   namespace: "coordination"  │
     │                                  │   pattern: "review-needed:*" │
     │                                  │                              │
     │                                  │ 3. Agent 2 finds work        │
     │                                  │──────────────────────────────►
     │                                  │                              │
     │ 4. Agent 2 writes result         │                              │
     │                                  │◄─────────────────────────────┤
     │                                  │   namespace: "coordination"  │
     │                                  │   key: "review-done:api.js"  │
     │                                  │                              │
     │ 5. Agent 1 reads result          │                              │
     │◄─────────────────────────────────┤                              │
     │   namespace: "coordination"      │                              │
     │   key: "review-done:api.js"      │                              │
```

### Example: Full Coordination Flow

**From**: `bin/hooks.js` + `src/memory/swarm-memory.js`

```javascript
// AGENT 1 (Coder): Implements API endpoint
// Step 1: Pre-task hook
await hooks.preTask({
  description: "Implement /api/users endpoint",
  taskId: "task-123",
  agentId: "coder-1"
});

// Step 2: Does the work (writes code)
// ... implementation ...

// Step 3: Post-edit hook (stores in coordination namespace)
await hooks.postEdit({
  file: "src/api/users.js",
  memoryKey: "swarm/coder-1/api-users-done",
  updateMemory: true
});

// Memory now contains:
// KEY: "swarm/coder-1/api-users-done"
// NAMESPACE: "coordination"
// VALUE: { file: "src/api/users.js", status: "ready-for-review", ... }


// AGENT 2 (Reviewer): Checks coordination namespace
// Step 4: Session restore (loads pending reviews)
await hooks.sessionRestore({
  sessionId: "swarm-default"
});

// Step 5: Query coordination namespace
const pendingReviews = await swarmMemory.search({
  namespace: "coordination",
  pattern: "*done",
  tags: ["ready-for-review"]
});

// Step 6: Review code and store result
await swarmMemory.storeCoordination("review:api-users", {
  file: "src/api/users.js",
  reviewer: "reviewer-2",
  status: "approved",
  comments: "Looks good, minor optimization suggested"
});


// AGENT 1 (Coder): Reads review result
// Step 7: Check for feedback
const review = await swarmMemory.getCoordination("review:api-users");

// Step 8: Post-task hook (task complete)
await hooks.postTask({
  taskId: "task-123",
  analyzePerformance: true
});
```

---

## Information Filtering

### How Agents Avoid Information Overload

**3 Filtering Mechanisms**:

### 1. Namespace Filtering

**From**: `src/memory/shared-memory.js:313-363`

```javascript
// Agent ONLY reads from specific namespaces
const coderData = await swarmMemory.retrieve(
  "task:task-123",
  "swarm:tasks"  // ← NAMESPACE FILTER
);

// This query WILL NOT return data from:
// - "swarm:communications"
// - "hooks:pre-task"
// - "neural-training"
// etc.
```

**Namespace Isolation Example**:
```
Agent Type     | Reads From Namespaces
---------------|--------------------------------------------------
Coder          | swarm:tasks, coordination, code-patterns
Reviewer       | coordination, swarm:tasks, review-requests
Orchestrator   | swarm:agents, swarm:tasks, swarm:metrics
Neural Trainer | swarm:patterns, neural-training
```

### 2. Tag Filtering

**From**: `src/memory/swarm-memory.js:327-346`

```javascript
// Find patterns matching specific criteria
const patterns = await swarmMemory.findBestPatterns({
  tags: ['optimization', 'database', 'caching']
}, limit = 5);

// Returns ONLY patterns with those tags
// Filters out:
// - UI patterns
// - Testing patterns
// - Unrelated optimization patterns
```

### 3. Metadata Filtering

**From**: `src/services/agentic-flow-hooks/hook-manager.ts:376-412`

```javascript
// Hook matcher filters by metadata
function matchesFilter(hook, filter) {
  // Check providers
  if (filter.providers && hook.filter.providers) {
    const hasProvider = filter.providers.some(p =>
      hook.filter.providers.includes(p)
    );
    if (!hasProvider) return false;
  }

  // Check models
  if (filter.models && hook.filter.models) {
    const hasModel = filter.models.some(m =>
      hook.filter.models.includes(m)
    );
    if (!hasModel) return false;
  }

  // ... more filters
}
```

### 4. Time-based Filtering (TTL)

**From**: `src/memory/shared-memory.js:287-342`

```javascript
// Data automatically expires
await store.store(key, value, {
  namespace: "swarm:communications",
  ttl: 3600  // ← Expires in 1 hour
});

// Garbage collection runs every 5 minutes
// Expired data is automatically removed
```

### 5. Access Pattern Optimization

**From**: `src/services/agentic-flow-hooks/memory-hooks.ts:189-207`

```javascript
// Pre-fetch related keys based on patterns
const relatedKeys = await findRelatedKeys(namespace, key, context);
if (relatedKeys.length > 0) {
  prefetchKeys(namespace, relatedKeys, context);
}

// Example:
// If agent reads "task:123"
// System pre-fetches:
// - "task:123:requirements"
// - "task:123:dependencies"
// - "agent:assigned:task-123"
```

---

## Complete Hook Execution Flow

### Real-World Example: Agent Implements Feature

```
1. USER ACTION: Claude Code spawns agent
   ↓
2. PRE-TASK HOOK RUNS
   - Validates task ID
   - Stores in "hooks:pre-task" namespace
   - Creates task index entry
   - Checks resource availability
   - Side effects:
     * Increment metrics: "tasks.started"
     * Notify: "task:started" event
     * Log: Task initialization
   ↓
3. AGENT WRITES CODE
   ↓
4. PRE-EDIT HOOK RUNS (before each file write)
   - Auto-assigns agent based on file extension
   - Loads file context (size, exists?, directory)
   - Validates file path
   - Side effects:
     * Store agent recommendation
     * Log: File being edited
   ↓
5. FILE WRITTEN
   ↓
6. POST-EDIT HOOK RUNS (after file write)
   - Auto-formats code (if enabled)
   - Updates memory with edit context
   - Trains neural patterns
   - Side effects:
     * Store in "coordination" namespace
     * Update "file-history" namespace
     * Increment metrics: "edits.completed"
     * Emit event: "file:modified"
   ↓
7. AGENT RUNS TESTS (via bash)
   ↓
8. PRE-BASH HOOK RUNS
   - Validates command safety
   - Prepares resources (creates directories)
   - Side effects:
     * Log: Command about to execute
     * Metric: "commands.validated"
   ↓
9. COMMAND EXECUTES
   ↓
10. POST-BASH HOOK RUNS
    - Tracks command metrics (duration, success)
    - Stores command results
    - Updates running metrics (success rate, avg duration)
    - Side effects:
      * Store in "command-history"
      * Update metrics: "commands.success_rate"
      * Log: Command result
   ↓
11. TASK COMPLETES
   ↓
12. POST-TASK HOOK RUNS
    - Analyzes performance (duration)
    - Stores task completion
    - Side effects:
      * Update task status to "completed"
      * Calculate performance metrics
      * Store in "hooks:post-task"
      * Emit event: "task:completed"
   ↓
13. SESSION END (when all tasks done)
   ↓
14. SESSION-END HOOK RUNS
    - Generates session summary
    - Persists session state
    - Exports metrics
    - Side effects:
      * Store full state snapshot
      * Calculate session metrics
      * Log: Session summary
      * Emit event: "session:ended"
```

### Data in Memory After Execution

```
Namespace: hooks:pre-task
├── task:task-123 → { taskId, description, status: "started", ... }

Namespace: hooks:post-edit
├── edit:edit-1:pre → { file, operation, autoAssignAgents, ... }
├── edit:edit-1:post → { file, memoryKey, formatResult, ... }

Namespace: coordination
├── edit:api:implementation → { file, editedAt, editId, enhanced }
├── swarm/coder-1/status → { status: "active", currentTask: "task-123" }

Namespace: file-history
├── file-history:src_api.js:1729434700000 → { file, editId, timestamp }

Namespace: command-history
├── command-history:1729434800000 → { command, exitCode, timestamp }

Namespace: performance-metrics
├── command-metrics:bash-1 → { duration, success, exitCode }
├── command-metrics-summary → { totalCommands, successRate, avgDuration }

Namespace: hooks:post-task
├── task:task-123:completed → { status: "completed", duration: 15000 }

Namespace: performance
├── metrics:task-123 → { duration: 15000, durationHuman: "15.00s" }

Namespace: sessions
├── session:session-1 → { totalTasks, totalEdits, metrics, ... }
```

---

## Practical Examples

### Example 1: Coder → Reviewer Workflow

```javascript
// 1. CODER AGENT starts work
npx claude-flow@alpha hooks pre-task \
  --description "Add user authentication" \
  --task-id "auth-123" \
  --agent-id "coder-1"

// Memory: task:auth-123 in hooks:pre-task
// Memory: task-index:1729434900000 in task-index

// 2. CODER writes code
// (files written)

// 3. CODER marks code ready for review
npx claude-flow@alpha hooks post-edit \
  --file "src/auth.js" \
  --memory-key "swarm/coder-1/auth-ready" \
  --update-memory true

// Memory: swarm/coder-1/auth-ready in coordination
// Memory: file-history:src_auth.js:* in file-history

// 4. REVIEWER AGENT queries pending reviews
// Reads from: namespace="coordination", pattern="*/auth-ready"
const pending = await swarmMemory.search({
  namespace: "coordination",
  pattern: "*auth-ready"
});

// 5. REVIEWER analyzes code
// (review happens)

// 6. REVIEWER stores result
await swarmMemory.storeCoordination("review:auth-123", {
  file: "src/auth.js",
  status: "approved",
  suggestions: ["Add input validation", "Improve error handling"]
});

// Memory: review:auth-123 in coordination

// 7. CODER reads review
const review = await swarmMemory.getCoordination("review:auth-123");

// 8. CODER implements suggestions
// ... more edits ...

// 9. CODER completes task
npx claude-flow@alpha hooks post-task \
  --task-id "auth-123" \
  --analyze-performance true

// Memory: task:auth-123:completed in hooks:post-task
// Memory: metrics:auth-123 in performance
```

### Example 2: Neural Pattern Learning

```javascript
// 1. AGENT completes optimization task
npx claude-flow@alpha hooks post-edit \
  --file "src/database.js" \
  --train-neural true

// Hook detects pattern: "database optimization"

// 2. PATTERN STORED
await swarmMemory.storePattern("pattern-db-opt-1", {
  type: "optimization",
  fileType: ".js",
  pattern: "add-query-caching",
  confidence: 0.75,
  context: {
    improvement: "50% faster queries",
    fileSize: "reduced by 20%"
  }
});

// Memory: pattern:pattern-db-opt-1 in swarm:patterns

// 3. FUTURE AGENT encounters similar task
const patterns = await swarmMemory.findBestPatterns({
  tags: ["optimization", "database"]
}, 5);

// Returns top 5 patterns sorted by:
// - successRate (0.7 weight)
// - confidence (0.2 weight)
// - usageCount (0.1 weight)

// 4. AGENT applies pattern
// ... uses pattern ...

// 5. UPDATE PATTERN METRICS
await swarmMemory.updatePatternMetrics("pattern-db-opt-1", success=true);

// Pattern now has:
// - usageCount: 1
// - successRate: exponential moving average updated
```

### Example 3: Session Persistence

```javascript
// 1. SESSION STARTS
// Multiple agents working...

// 2. SESSION ENDS
npx claude-flow@alpha hooks session-end \
  --generate-summary true \
  --persist-state true \
  --export-metrics true

// Hook aggregates:
const tasks = await store.list({ namespace: 'task-index', limit: 1000 });
const edits = await store.list({ namespace: 'file-history', limit: 1000 });
const commands = await store.list({ namespace: 'command-history', limit: 1000 });

// Calculates metrics:
{
  sessionDuration: 3600000,          // 1 hour
  sessionDurationHuman: "60 minutes",
  totalTasks: 5,
  totalEdits: 23,
  totalCommands: 47,
  uniqueAgents: 3,
  commandSuccessRate: 95,
  avgTasksPerMinute: 0.08,
  avgEditsPerMinute: 0.38
}

// Stores everything:
// - session:session-xyz in sessions
// - session-state:session-xyz in session-states (detailed)
// - session-metrics:session-xyz in session-metrics

// 3. NEW SESSION STARTS
npx claude-flow@alpha hooks session-restore \
  --session-id "session-xyz"

// Loads all previous state:
// - Active agents
// - Pending tasks
// - Learned patterns
// - Performance baselines
```

---

## Key Takeaways

### 1. **Not All Data is Shared**
- Agents write to **specific namespaces**
- Other agents read **only what they need**
- Namespaces act as **information boundaries**

### 2. **Hooks are Interceptors**
- Run **before/after** operations
- Generate **side effects** (not direct writes)
- Filtered by **context matching**

### 3. **Memory is Persistent**
- SQLite database (`.swarm/memory.db`)
- Multi-layer: **Cache → Database → Sync**
- Organized by **namespace/key/tags/metadata**

### 4. **Information Filtering**
- **Namespace**: Primary boundary
- **Tags**: Secondary filtering
- **Metadata**: Fine-grained matching
- **TTL**: Time-based cleanup
- **Access patterns**: Predictive pre-fetching

### 5. **Coordination is Explicit**
- Agents write to `coordination` namespace
- Other agents **query** that namespace
- No "broadcast" - pull model, not push

### 6. **Performance Optimization**
- LRU cache (50MB, 1000 items)
- Matcher cache (2-3x faster)
- Pre-fetching related keys
- Automatic garbage collection

---

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         CLAUDE CODE                              │
│  (Spawns agents, runs commands, edits files)                    │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                      HOOK MANAGER                                │
│  - Registers hooks by type & priority                           │
│  - Filters hooks by context (2-3x faster with cache)            │
│  - Executes hooks in order                                      │
│  - Processes side effects                                       │
└────────────────────────┬────────────────────────────────────────┘
                         │
            ┌────────────┴────────────┐
            ▼                         ▼
┌───────────────────────┐   ┌───────────────────────┐
│   PRE-OPERATION       │   │   POST-OPERATION      │
│   - Validate          │   │   - Log results       │
│   - Prepare           │   │   - Update state      │
│   - Check safety      │   │   - Train patterns    │
└───────────┬───────────┘   └───────────┬───────────┘
            │                           │
            └────────────┬──────────────┘
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                      SIDE EFFECTS                                │
│  memory: Store/retrieve/sync                                    │
│  neural: Train patterns                                         │
│  metric: Update counters                                        │
│  notification: Emit events                                      │
│  log: Write logs                                                │
└────────────────────────┬────────────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                    MEMORY SYSTEM                                 │
│                                                                  │
│  ┌────────────────┐                                             │
│  │  LRU Cache     │  ← Fast (50MB, 1000 items)                  │
│  │  78.5% hit rate│                                             │
│  └────────┬───────┘                                             │
│           │ Cache miss                                          │
│           ▼                                                      │
│  ┌────────────────┐                                             │
│  │ SQLite DB      │  ← Persistent (.swarm/memory.db)            │
│  │ Namespaced     │                                             │
│  │ Indexed        │                                             │
│  │ Compressed     │                                             │
│  └────────┬───────┘                                             │
│           │                                                      │
│  ┌────────▼───────┐                                             │
│  │ Namespaces:    │                                             │
│  │ - swarm:agents       ← Agent metadata                        │
│  │ - swarm:tasks        ← Task tracking                         │
│  │ - swarm:communications ← Agent messages                      │
│  │ - coordination       ← Shared state (READ BY ALL)            │
│  │ - swarm:patterns     ← Neural patterns                       │
│  │ - hooks:pre-task     ← Pre-op state                          │
│  │ - hooks:post-edit    ← Post-op results                       │
│  │ - file-history       ← Edit tracking                         │
│  │ - command-history    ← Bash tracking                         │
│  └────────────────┘                                             │
└─────────────────────────────────────────────────────────────────┘
```

---

## Conclusion

**The hooks and memory system works like a smart database with middleware**:

1. **Hooks** = Middleware that intercepts operations
2. **Memory** = Namespaced SQLite database with caching
3. **Coordination** = Explicit shared namespace for inter-agent communication
4. **Filtering** = Namespace + tags + metadata + TTL
5. **Performance** = Multi-layer cache + smart pre-fetching + garbage collection

**Agents don't see everything** - they only read from:
- Their assigned namespaces
- The `coordination` namespace (shared workspace)
- Specific tags/metadata they're interested in

**This prevents information overload while enabling coordination!**

---

**Questions? Check**:
- Hook implementation: `bin/hooks.js` (1214 lines)
- Memory system: `src/memory/shared-memory.js` (794 lines)
- Swarm coordination: `src/memory/swarm-memory.js` (605 lines)
- Hook manager: `src/services/agentic-flow-hooks/hook-manager.ts` (750 lines)
