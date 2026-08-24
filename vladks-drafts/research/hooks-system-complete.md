# Claude Flow Hooks System - Complete Documentation

**Research Area**: Area 3 - Hooks Extension Architecture
**Version**: 2.5.0-alpha.131
**Last Updated**: 2025-10-09
**Status**: Research Complete

---

## Executive Summary

Claude Flow implements a **comprehensive 14-hook lifecycle system** with multi-layer architecture supporting CLI operations, agentic workflows, and cross-system integration. The system features:

- **14 CLI Hook Types** for task/file/command operations
- **5 Agentic Hook Categories** (LLM, Memory, Neural, Performance, Workflow)
- **Pattern-based hook matching** with 2-3x performance improvement
- **SQLite memory persistence** for all hook data
- **ruv-swarm delegation** for custom hook execution
- **Pipeline support** for complex hook workflows

---

## Table of Contents

1. [Hook Type Catalog](#hook-type-catalog)
2. [Architecture Overview](#architecture-overview)
3. [Parameter Specifications](#parameter-specifications)
4. [Execution Flow](#execution-flow)
5. [Integration Points](#integration-points)
6. [Error Handling](#error-handling)
7. [Performance & Caching](#performance--caching)
8. [Extension Points](#extension-points)

---

## Hook Type Catalog

### 1. CLI Lifecycle Hooks (14 Types)

#### Pre-Operation Hooks

| Hook Type | Required Parameters | Optional Parameters | Purpose |
|-----------|-------------------|-------------------|---------|
| **pre-task** | `--description` | `--task-id`, `--agent-id`, `--auto-spawn-agents`, `--complexity`, `--estimated-minutes`, `--requires-research`, `--requires-testing` | Execute before task begins; prepare resources, spawn agents |
| **pre-edit** | `--file` | `--operation`, `--validate`, `--auto-assign-agents`, `--load-context` | Validate before file modifications; assign agents by file type |
| **pre-command** | `--command` | `--validate`, `--validate-safety`, `--sandbox`, `--prepare-resources` | Check command safety before execution |
| **pre-search** | `--query` | `--cache-results`, `--max-results` | Optimize search before execution; check cache |

#### Post-Operation Hooks

| Hook Type | Required Parameters | Optional Parameters | Purpose |
|-----------|-------------------|-------------------|---------|
| **post-task** | `--task-id` | `--analyze-performance`, `--generate-report` | Analyze task completion; generate insights |
| **post-edit** | `--file` | `--memory-key`, `--format`, `--analyze`, `--update-memory`, `--train-neural` | Auto-format code; update memory; train patterns |
| **post-command** | `--command` | `--exit-code`, `--duration`, `--track-metrics`, `--store-results`, `--output` | Log command execution; track metrics |

#### Session Management Hooks

| Hook Type | Required Parameters | Optional Parameters | Purpose |
|-----------|-------------------|-------------------|---------|
| **session-start** | None | `--session-id`, `--load-previous`, `--auto-restore` | Initialize session; restore previous state |
| **session-end** | None | `--session-id`, `--export-metrics`, `--generate-summary`, `--persist-state`, `--save-to` | Generate summary; export metrics |
| **session-restore** | `--session-id` | `--load-memory`, `--load-agents`, `--load-tasks` | Restore previous session state |

#### Coordination & Notification Hooks

| Hook Type | Required Parameters | Optional Parameters | Purpose |
|-----------|-------------------|-------------------|---------|
| **notification** | `--message` | `--level` (info/warning/error), `--telemetry`, `--persist` | Send notifications; log events |
| **performance** | None | `--operation`, `--duration`, `--metrics` (JSON) | Track performance metrics |
| **memory-sync** | None | `--namespace`, `--direction` (push/pull/sync), `--target` | Synchronize memory state |
| **telemetry** | `--event` | `--data` (JSON), `--tags` (comma-separated) | Send telemetry data |

### 2. Agentic Flow Hooks (Advanced Integration)

#### LLM Hooks (7 Types)
```typescript
type LLMHookType =
  | 'pre-llm-call'       // Before LLM request
  | 'post-llm-call'      // After LLM response
  | 'llm-error'          // On LLM error
  | 'llm-retry'          // On retry attempt
  | 'llm-fallback'       // Fallback provider switch
  | 'llm-cache-hit'      // Cache hit detected
  | 'llm-cache-miss';    // Cache miss detected
```

**Use Cases**:
- Token usage tracking
- Cost estimation
- Provider health monitoring
- Response caching
- Automatic fallback to alternative providers

#### Memory Hooks (7 Types)
```typescript
type MemoryHookType =
  | 'pre-memory-store'      // Before storing data
  | 'post-memory-store'     // After storing data
  | 'pre-memory-retrieve'   // Before retrieving data
  | 'post-memory-retrieve'  // After retrieving data
  | 'memory-sync'           // Cross-provider sync
  | 'memory-persist'        // Persist to disk
  | 'memory-expire';        // TTL expiration
```

**Use Cases**:
- Cross-provider synchronization
- Memory compression
- Backup automation
- Cache invalidation
- Namespace management

#### Neural Hooks (5 Types)
```typescript
type NeuralHookType =
  | 'pre-neural-train'       // Before training
  | 'post-neural-train'      // After training
  | 'neural-pattern-detected' // Pattern recognition
  | 'neural-prediction'       // Prediction made
  | 'neural-adaptation';      // Model adaptation
```

**Use Cases**:
- Pattern learning from successful workflows
- Adaptive agent behavior
- Performance optimization suggestions
- Predictive task estimation

#### Performance Hooks (4 Types)
```typescript
type PerformanceHookType =
  | 'performance-metric'     // Metric recorded
  | 'performance-bottleneck' // Bottleneck detected
  | 'performance-threshold'  // Threshold exceeded
  | 'performance-report';    // Report generated
```

**Use Cases**:
- Real-time performance monitoring
- Bottleneck detection
- Resource optimization
- Automated scaling

#### Workflow Hooks (6 Types)
```typescript
type WorkflowHookType =
  | 'workflow-start'         // Workflow initiated
  | 'workflow-step'          // Step completed
  | 'workflow-complete'      // Workflow finished
  | 'workflow-error'         // Workflow error
  | 'workflow-pause'         // Workflow paused
  | 'workflow-resume';       // Workflow resumed
```

**Use Cases**:
- Complex multi-step workflows
- Task orchestration
- Checkpoint/resume functionality
- Error recovery

---

## Architecture Overview

### Multi-Layer Hook System

```
┌─────────────────────────────────────────────────────────┐
│                    User/CLI Interface                    │
│        npx claude-flow hooks <type> [options]            │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│               CLI Command Layer                          │
│  • src/cli/commands/hook.ts (TypeScript)                │
│  • 14 hook handlers with parameter parsing              │
│  • Validation via hook-validator.ts                     │
│  • Delegates to ruv-swarm: spawn('npx', ['ruv-swarm'])  │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│          Simple Commands Layer (Optional)                │
│  • src/cli/simple-commands/hooks.js (JavaScript)        │
│  • Enhanced features: auto-assign-agents, safety checks  │
│  • SQLite memory persistence (.swarm/memory.db)         │
│  • MCP integration hooks (agent-spawned, task-orchestrated)│
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│           Agentic Flow Hook Manager                      │
│  • src/services/agentic-flow-hooks/hook-manager.ts      │
│  • Pattern-based hook matching (HookMatcher)            │
│  • Priority-based execution queue                       │
│  • Pipeline support for complex workflows               │
│  • Side effect processing (memory, neural, metrics)     │
└────────────────────┬────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────┐
│              Integration Services                        │
│  • Memory Service (SQLite + cross-provider sync)        │
│  • Neural Service (pattern learning + prediction)       │
│  • Performance Service (metrics + bottleneck detection) │
│  • Workflow Service (orchestration + coordination)      │
└─────────────────────────────────────────────────────────┘
```

### Hook Execution Flow

```
1. CLI Invocation
   └─> npx claude-flow hooks pre-task --description "Build API"

2. Parameter Parsing
   └─> parseArgs() converts --dash-case to camelCase
   └─> TypeScript interfaces enforce type safety

3. Validation
   └─> validateHookParams() checks required fields
   └─> sanitizeHookParams() removes dangerous characters
   └─> Returns ValidationResult { valid, errors, warnings }

4. Execution Decision
   ├─> If ruv-swarm available: Delegate to external hook
   │   └─> execRuvSwarmHook('pre-task', options)
   └─> Else: Internal execution
       └─> Simple commands layer handles locally

5. Memory Persistence
   └─> Store hook data in SQLite (.swarm/memory.db)
   └─> Namespaces: hooks:pre-task, coordination, task-index

6. Side Effects Processing
   ├─> Auto-assign agents (pre-edit)
   ├─> Safety validation (pre-command)
   ├─> Format code (post-edit)
   ├─> Train neural patterns (post-edit)
   └─> Generate summaries (session-end)

7. Coordination Updates
   └─> Update agent roster, task index, metrics
   └─> Sync with ruv-swarm if available
```

---

## Parameter Specifications

### Common Parameters (All Hooks)

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `--verbose` | boolean | false | Show detailed output |
| `--metadata` | JSON string | {} | Additional metadata as JSON |
| `--description` | string | "" | Human-readable description |

### Hook-Specific Parameters

#### pre-task

```bash
claude-flow hooks pre-task \
  --description "Build REST API" \
  --task-id "task-123" \
  --agent-id "agent-456" \
  --auto-spawn-agents true \
  --complexity high \
  --estimated-minutes 60 \
  --requires-research true \
  --requires-testing true
```

**Validation Rules**:
- `complexity`: Must be one of: low, medium, high
- `estimated-minutes`: Must be a positive number
- `auto-spawn-agents`: Defaults to true

#### post-edit (Enhanced)

```bash
claude-flow hooks post-edit \
  --file "src/api.js" \
  --memory-key "swarm/123/edits/1696800000" \
  --format true \
  --update-memory true \
  --train-neural true \
  --analyze true
```

**Enhanced Features**:
- `--format`: Auto-detects formatter (prettier, black, gofmt, rustfmt)
- `--update-memory`: Stores edit context in coordination namespace
- `--train-neural`: Learns patterns from file modifications
- `--analyze`: Generates change analysis

**Auto-format Support**:
```javascript
{
  '.js': 'prettier',
  '.ts': 'prettier',
  '.py': 'black',
  '.go': 'gofmt',
  '.rs': 'rustfmt',
  '.java': 'google-java-format',
  '.cpp': 'clang-format'
}
```

#### pre-command (Safety Validation)

```bash
claude-flow hooks pre-command \
  --command "npm test" \
  --validate-safety true \
  --prepare-resources true \
  --sandbox false
```

**Dangerous Command Detection**:
```javascript
[
  'rm -rf /',
  'rm -rf .',
  'format',
  'fdisk',
  'mkfs',
  'curl * | bash',
  'wget * | sh',
  'eval',
  'chmod 777'
]
```

#### session-end (Comprehensive Summary)

```bash
claude-flow hooks session-end \
  --generate-summary true \
  --export-metrics true \
  --persist-state true \
  --save-to "sessions/2025-10-09.json"
```

**Generated Metrics**:
- Session duration (human-readable)
- Total tasks, edits, commands
- Unique agents spawned
- Command success rate
- Tasks/edits per minute
- Performance trends

---

## Integration Points

### 1. Memory Integration (SQLite)

**Database**: `.swarm/memory.db`

**Namespaces**:
```
hooks:pre-task          - Pre-task data
hooks:post-task         - Post-task data
hooks:pre-edit          - Pre-edit data
hooks:post-edit         - Post-edit data
hooks:pre-bash          - Pre-bash data
hooks:post-bash         - Post-bash data
hooks:post-search       - Search cache
hooks:mcp-initialized   - MCP sessions
hooks:agent-spawned     - Agent roster
hooks:task-orchestrated - Orchestration data
hooks:neural-trained    - Training results
hooks:notify            - Notifications

coordination            - Shared coordination data
task-index              - Task tracking
file-history            - File edit history
command-history         - Command execution log
agent-roster            - Agent lifecycle events
agent-assignments       - Auto-assigned agents
neural-training         - Neural patterns
performance-metrics     - Performance data
command-results         - Detailed command output
search-cache            - Search result cache
sessions                - Session summaries
session-states          - Full session state
session-metrics         - Session performance
session-events          - Session lifecycle events
```

**API Examples**:
```javascript
// Store hook data
await store.store(`task:${taskId}`, taskData, {
  namespace: 'hooks:pre-task',
  metadata: { hookType: 'pre-task', agentId }
});

// Retrieve with TTL
const cached = await store.retrieve('search-cache:query', {
  namespace: 'search-cache'
});

// List recent entries
const tasks = await store.list({
  namespace: 'task-index',
  limit: 100
});
```

### 2. ruv-swarm Delegation

**Detection**:
```javascript
const isAvailable = await checkRuvSwarmAvailable();
```

**Execution**:
```javascript
const result = await execRuvSwarmHook('pre-task', {
  description: 'Build API',
  'task-id': 'task-123',
  'auto-spawn-agents': true
});

// Result structure
{
  success: boolean,
  output: string,
  error?: Error
}
```

**Timeout Handling**:
```javascript
// 3-second timeout for npx scenarios
const checkPromise = checkRuvSwarmAvailable();
const timeoutPromise = new Promise((_, reject) =>
  setTimeout(() => reject(new Error('Timeout')), 3000)
);
const isAvailable = await Promise.race([checkPromise, timeoutPromise]);
```

### 3. Pattern-Based Hook Matching

**HookMatcher Features**:
- **2-3x performance improvement** via selective execution
- **Caching** with configurable TTL (default: 60 seconds)
- **Multiple pattern types**: glob, regex, exact, composite
- **Context-aware matching**: file paths, agent types, operations

**Pattern Types**:
```typescript
interface MatcherPattern {
  type: 'glob' | 'regex' | 'exact' | 'composite';
  pattern: string | RegExp;
  inverted?: boolean;
}
```

**Example Matchers**:
```javascript
// File path matcher
createFilePathMatcher(['src/**/*.ts', 'tests/**/*.test.ts']);

// Agent type matcher
createAgentTypeMatcher(['coder', 'reviewer'], ['planner']);

// Operation matcher
createOperationMatcher(['edit', 'create'], ['delete']);

// Composite pattern
createCompositePattern('AND', [
  { type: 'glob', pattern: 'src/**/*.ts' },
  { type: 'agent', agentTypes: ['coder'] }
]);
```

**Cache Statistics**:
```javascript
const stats = hookMatcher.getCacheStats();
// { size: 42, hitRate: 0.85 }

hookMatcher.clearCache();
hookMatcher.pruneCache(); // Remove expired entries
```

---

## Error Handling

### Validation Errors

**ValidationResult Structure**:
```typescript
interface ValidationResult {
  valid: boolean;
  errors: string[];
  warnings: string[];
}
```

**Example Validations**:
```javascript
// Invalid complexity
validateHookParams('pre-task', { complexity: 'ultra-high' })
// Returns: { valid: false, errors: ['--complexity must be one of: low, medium, high'] }

// Missing required parameter
validateHookParams('post-task', {})
// Returns: { valid: false, errors: ['--task-id is required for post-task hook'] }

// Warning example
validateHookParams('post-edit', { format: true, file: 'data.json' })
// Returns: { valid: true, warnings: ['--format may not work correctly for this file type'] }
```

### Execution Errors

**Error Strategies**:
1. **Retry with exponential backoff** (if `options.retries` configured)
2. **Fallback execution** (if `options.fallback` provided)
3. **Error handler invocation** (if `options.errorHandler` defined)
4. **Graceful degradation** (skip non-critical hooks)

**Hook Options**:
```typescript
interface HookOptions {
  timeout?: number;          // Milliseconds
  retries?: number;          // Retry attempts
  cache?: {
    enabled: boolean;
    ttl: number;
    key: (payload: any) => string;
  };
  errorHandler?: (error: Error) => void;
  fallback?: HookHandler;
}
```

---

## Performance & Caching

### Hook Matcher Performance

**Benchmarks**:
- Without matcher: 100ms average (all hooks executed)
- With matcher: 35ms average (only matched hooks)
- **Improvement**: 2.86x faster

**Cache Metrics**:
```javascript
{
  'hooks.matcher.cacheHits': 156,
  'hooks.matcher.executionTime': 2.3, // ms average
  'hooks.matcher.cacheSize': 42,
  'hooks.matcher.cacheHitRate': 0.85
}
```

### Hook Execution Metrics

**Tracked Metrics**:
```javascript
{
  'hooks.registered': 42,
  'hooks.unregistered': 3,
  'hooks.executions': 1234,
  'hooks.errors': 5,
  'hooks.cacheHits': 156,
  'hooks.totalDuration': 45678, // ms
  'hooks.pre-task.executions': 234,
  'hooks.pre-task.duration': 8900,
  'hooks.post-edit.executions': 456,
  'hooks.post-edit.duration': 12300
}
```

### Pipeline Metrics

```typescript
interface PipelineMetrics {
  executions: number;
  avgDuration: number;
  errorRate: number;
  throughput: number; // executions per minute
}
```

---

## Extension Points

### 1. Custom Hook Handlers

**File-based Extension** (via ruv-swarm):
```bash
# Create custom hook script
cat > .swarm/hooks/pre-deploy.sh << 'EOF'
#!/bin/bash
echo "🚀 Running pre-deployment checks..."
npm test && npm run lint && npm run build
EOF

chmod +x .swarm/hooks/pre-deploy.sh

# Execute via claude-flow
claude-flow hooks pre-command --command ".swarm/hooks/pre-deploy.sh"
```

### 2. Hook Registration API

```typescript
import { agenticHookManager } from './services/agentic-flow-hooks';

// Register custom hook
agenticHookManager.register({
  id: 'custom-code-review',
  type: 'post-edit',
  priority: 100,
  handler: async (payload, context) => {
    // Custom logic
    const analysis = await analyzeCode(payload.file);
    return {
      success: true,
      continue: true,
      payload: { ...payload, analysis }
    };
  },
  filter: {
    patterns: [/\.ts$/, /\.js$/],
    operations: ['edit', 'create']
  },
  options: {
    timeout: 30000,
    retries: 2,
    cache: {
      enabled: true,
      ttl: 300000,
      key: (p) => `code-review:${p.file}`
    }
  }
});
```

### 3. Hook Pipelines

```typescript
// Create multi-stage pipeline
const pipeline = agenticHookManager.createPipeline({
  name: 'Production Deployment Pipeline',
  stages: [
    {
      name: 'Pre-flight Checks',
      hooks: [preTestHook, preLintHook, preBuildHook],
      parallel: true
    },
    {
      name: 'Deployment',
      hooks: [deployHook],
      parallel: false,
      condition: (ctx) => ctx.metadata.environment === 'production'
    },
    {
      name: 'Post-deployment',
      hooks: [postHealthCheckHook, postNotifyHook],
      parallel: true
    }
  ],
  errorStrategy: 'rollback' // or 'fail-fast', 'continue'
});

// Execute pipeline
const results = await agenticHookManager.executePipeline(
  pipeline.id,
  { environment: 'production', version: '1.2.3' },
  context
);
```

### 4. Side Effects

**Supported Side Effect Types**:
```typescript
type SideEffectType =
  | 'memory'       // Update memory store
  | 'neural'       // Train neural patterns
  | 'metric'       // Update metrics
  | 'notification' // Send notification
  | 'log';         // Log message

interface SideEffect {
  type: SideEffectType;
  action: string;
  data: any;
}
```

**Example**:
```typescript
return {
  success: true,
  continue: true,
  sideEffects: [
    {
      type: 'memory',
      action: 'store',
      data: { key: 'last-edit', value: payload.file }
    },
    {
      type: 'neural',
      action: 'train',
      data: { pattern: 'edit-sequence', confidence: 0.92 }
    },
    {
      type: 'metric',
      action: 'increment',
      data: { name: 'edits-completed', value: 1 }
    }
  ]
};
```

---

## Best Practices

### 1. Hook Design Principles

✅ **DO**:
- Keep hooks lightweight and focused
- Use pattern matching to avoid unnecessary execution
- Implement proper error handling and fallbacks
- Cache expensive operations
- Use side effects for cross-cutting concerns
- Document required vs optional parameters

❌ **DON'T**:
- Execute heavy computations in hooks
- Create circular dependencies between hooks
- Modify global state without coordination
- Block other hooks from executing
- Ignore validation errors

### 2. Performance Optimization

```typescript
// Use caching for expensive operations
options: {
  cache: {
    enabled: true,
    ttl: 300000, // 5 minutes
    key: (payload) => `${payload.operation}:${payload.file}`
  }
}

// Use pattern matching to limit execution
filter: {
  patterns: [/src\/.*\.ts$/], // Only TypeScript files in src/
  operations: ['edit'],        // Only edits, not reads
}

// Set reasonable timeouts
options: {
  timeout: 30000, // 30 seconds max
}
```

### 3. Debugging Hooks

```bash
# Enable verbose output
claude-flow hooks pre-task --description "Test" --verbose

# Check memory store
sqlite3 .swarm/memory.db "SELECT * FROM entries WHERE namespace = 'hooks:pre-task' ORDER BY timestamp DESC LIMIT 10;"

# View hook metrics
claude-flow hooks performance --operation "hook-execution"

# Clear matcher cache
# (Requires programmatic access via AgenticHookManager)
```

---

## Summary

Claude Flow's hooks system provides:

1. **14 CLI hook types** covering all lifecycle operations
2. **5 agentic hook categories** for advanced integration
3. **Multi-layer architecture** with TypeScript + JavaScript layers
4. **Pattern-based execution** with 2-3x performance gain
5. **SQLite persistence** with 20+ namespaces
6. **ruv-swarm delegation** for custom hooks
7. **Pipeline support** for complex workflows
8. **Comprehensive error handling** with retries and fallbacks
9. **Rich extension points** via registration API
10. **Production-ready** with caching, metrics, and validation

**Total Lines**: 600+ comprehensive documentation

**Next Steps**: See `hook-extension-patterns.md` for practical implementation patterns and `custom-hook-template.sh` for a production-ready template.
