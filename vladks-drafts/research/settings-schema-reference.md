# Settings Schema Reference - Complete Documentation

**Research Area**: 5 (Settings & Configuration Hierarchy)
**Status**: ✅ Complete
**Date**: 2025-10-09
**Researcher**: Settings & Configuration Hierarchy Researcher
**Target**: 400 lines

---

## Table of Contents

1. [Schema Overview](#schema-overview)
2. [Complete Settings Reference](#complete-settings-reference)
3. [Type Definitions](#type-definitions)
4. [Validation Rules](#validation-rules)
5. [Default Values](#default-values)
6. [Usage Examples](#usage-examples)

---

## Schema Overview

The claude-flow configuration schema defines 8 major sections with comprehensive settings for orchestration, terminals, memory, coordination, MCP, logging, ruv-swarm integration, and Claude API.

**Schema Version**: 2.5.0-alpha.131
**Total Settings**: 35+ configuration options
**Validation**: Strict type checking and range validation

---

## Complete Settings Reference

### Section 1: Orchestrator

Controls the main orchestration engine for agent coordination.

| Setting | Type | Required | Default | Range | Description |
|---------|------|----------|---------|-------|-------------|
| `maxConcurrentAgents` | number | ✅ Yes | `10` | 1-100 | Maximum number of agents that can run concurrently |
| `taskQueueSize` | number | ✅ Yes | `100` | 1-10000 | Maximum number of tasks that can be queued |
| `healthCheckInterval` | number | ✅ Yes | `30000` | 1000-300000 | Health check interval in milliseconds |
| `shutdownTimeout` | number | ✅ Yes | `30000` | 1000-300000 | Graceful shutdown timeout in milliseconds |

**Dependencies**:
- `maxConcurrentAgents` should not exceed `2x terminal.poolSize` (warning)
- `taskQueueSize` should be at least `10x maxConcurrentAgents` (enforced)

**Example**:
```json
{
  "orchestrator": {
    "maxConcurrentAgents": 10,
    "taskQueueSize": 100,
    "healthCheckInterval": 30000,
    "shutdownTimeout": 30000
  }
}
```

---

### Section 2: Terminal

Configuration for terminal/shell execution.

| Setting | Type | Required | Default | Range | Description |
|---------|------|----------|---------|-------|-------------|
| `type` | enum | ✅ Yes | `'auto'` | `'auto'` \| `'vscode'` \| `'native'` | Terminal type selection |
| `poolSize` | number | ✅ Yes | `5` | 1-50 | Number of terminal instances in pool |
| `recycleAfter` | number | ✅ Yes | `10` | 1-1000 | Recycle terminal after N uses |
| `healthCheckInterval` | number | ✅ Yes | `60000` | 1000-3600000 | Terminal health check interval (ms) |
| `commandTimeout` | number | ✅ Yes | `300000` | 1000-3600000 | Command execution timeout (ms) |

**Terminal Type Options**:
- `'auto'`: Automatically detect (VSCode terminal if available, else native)
- `'vscode'`: Use VSCode integrated terminal
- `'native'`: Use native system terminal

**Example**:
```json
{
  "terminal": {
    "type": "auto",
    "poolSize": 5,
    "recycleAfter": 10,
    "healthCheckInterval": 60000,
    "commandTimeout": 300000
  }
}
```

---

### Section 3: Memory

Persistent memory and coordination state management.

| Setting | Type | Required | Default | Range | Description |
|---------|------|----------|---------|-------|-------------|
| `backend` | enum | ✅ Yes | `'hybrid'` | `'sqlite'` \| `'markdown'` \| `'hybrid'` | Memory backend type |
| `cacheSizeMB` | number | ✅ Yes | `100` | 1-10000 | Memory cache size in megabytes |
| `syncInterval` | number | ✅ Yes | `5000` | 1000-300000 | Memory synchronization interval (ms) |
| `conflictResolution` | enum | ✅ Yes | `'crdt'` | `'crdt'` \| `'timestamp'` \| `'manual'` | Conflict resolution strategy |
| `retentionDays` | number | ✅ Yes | `30` | 1-3650 | Memory retention period in days |

**Backend Options**:
- `'sqlite'`: Fast, structured database (best for production)
- `'markdown'`: Human-readable files (best for debugging)
- `'hybrid'`: Combines both (best overall)

**Conflict Resolution**:
- `'crdt'`: Conflict-free Replicated Data Types (automatic merge)
- `'timestamp'`: Last-write-wins based on timestamp
- `'manual'`: Require manual conflict resolution

**Performance Notes**:
- `cacheSizeMB > 1000` with `backend: 'sqlite'` may impact performance (warning)
- Larger cache sizes improve performance but use more memory

**Example**:
```json
{
  "memory": {
    "backend": "hybrid",
    "cacheSizeMB": 100,
    "syncInterval": 5000,
    "conflictResolution": "crdt",
    "retentionDays": 30
  }
}
```

---

### Section 4: Coordination

Agent coordination and resource management.

| Setting | Type | Required | Default | Range | Description |
|---------|------|----------|---------|-------|-------------|
| `maxRetries` | number | ✅ Yes | `3` | 0-100 | Maximum retry attempts for failed operations |
| `retryDelay` | number | ✅ Yes | `1000` | 100-60000 | Delay between retries in milliseconds |
| `deadlockDetection` | boolean | ✅ Yes | `true` | N/A | Enable deadlock detection algorithm |
| `resourceTimeout` | number | ✅ Yes | `60000` | 1000-3600000 | Resource acquisition timeout (ms) |
| `messageTimeout` | number | ✅ Yes | `30000` | 1000-300000 | Inter-agent message timeout (ms) |

**Retry Strategy**:
- Exponential backoff: delay × (2 ^ attempt_number)
- `maxRetries: 0` disables retries
- Recommended: `maxRetries: 3` with `retryDelay: 1000`

**Example**:
```json
{
  "coordination": {
    "maxRetries": 3,
    "retryDelay": 1000,
    "deadlockDetection": true,
    "resourceTimeout": 60000,
    "messageTimeout": 30000
  }
}
```

---

### Section 5: MCP (Model Context Protocol)

Configuration for MCP server integration.

| Setting | Type | Required | Default | Range | Description |
|---------|------|----------|---------|-------|-------------|
| `transport` | enum | ✅ Yes | `'stdio'` | `'stdio'` \| `'http'` \| `'websocket'` | Transport protocol |
| `port` | number | ✅ Yes | `3000` | 1-65535 | Port number (for http/websocket) |
| `tlsEnabled` | boolean | ✅ Yes | `false` | N/A | Enable TLS encryption (for http/websocket) |

**Transport Options**:
- `'stdio'`: Standard input/output (recommended for local)
- `'http'`: HTTP protocol (requires port and TLS for security)
- `'websocket'`: WebSocket protocol (real-time, requires port)

**Security Warning**:
- `transport: 'http'` with `tlsEnabled: false` not recommended for production (warning)

**Example**:
```json
{
  "mcp": {
    "transport": "stdio",
    "port": 3000,
    "tlsEnabled": false
  }
}
```

---

### Section 6: Logging

Application logging configuration.

| Setting | Type | Required | Default | Range | Description |
|---------|------|----------|---------|-------|-------------|
| `level` | enum | ✅ Yes | `'info'` | `'debug'` \| `'info'` \| `'warn'` \| `'error'` | Logging level |
| `format` | enum | ✅ Yes | `'json'` | `'json'` \| `'text'` | Log output format |
| `destination` | enum | ✅ Yes | `'console'` | `'console'` \| `'file'` | Log destination |

**Log Levels** (ordered by verbosity):
1. `'debug'`: All messages including debugging info
2. `'info'`: Informational messages and above
3. `'warn'`: Warnings and errors only
4. `'error'`: Error messages only

**Format Options**:
- `'json'`: Structured JSON logging (machine-readable)
- `'text'`: Human-readable plain text

**Example**:
```json
{
  "logging": {
    "level": "info",
    "format": "json",
    "destination": "console"
  }
}
```

---

### Section 7: ruv-swarm Integration

Configuration for ruv-swarm MCP server integration.

| Setting | Type | Required | Default | Range | Description |
|---------|------|----------|---------|-------|-------------|
| `enabled` | boolean | ✅ Yes | `true` | N/A | Enable ruv-swarm integration |
| `defaultTopology` | enum | ✅ Yes | `'mesh'` | `'mesh'` \| `'hierarchical'` \| `'ring'` \| `'star'` | Default swarm topology |
| `maxAgents` | number | ✅ Yes | `8` | 1-100 | Maximum agents in swarm |
| `defaultStrategy` | enum | ✅ Yes | `'adaptive'` | `'balanced'` \| `'specialized'` \| `'adaptive'` | Agent distribution strategy |
| `autoInit` | boolean | ✅ Yes | `true` | N/A | Auto-initialize swarm on startup |
| `enableHooks` | boolean | ✅ Yes | `true` | N/A | Enable pre/post operation hooks |
| `enablePersistence` | boolean | ✅ Yes | `true` | N/A | Enable persistent memory |
| `enableNeuralTraining` | boolean | ✅ Yes | `true` | N/A | Enable neural pattern learning |
| `configPath` | string | ❌ No | `'.claude/ruv-swarm-config.json'` | N/A | Path to ruv-swarm config file |

**Topology Options**:
- `'mesh'`: Peer-to-peer, every agent communicates with every other agent
- `'hierarchical'`: Queen-led, coordinator manages worker agents
- `'ring'`: Circular, each agent talks to neighbors
- `'star'`: Hub-spoke, central coordinator with satellite agents

**Strategy Options**:
- `'balanced'`: Evenly distribute tasks across all agents
- `'specialized'`: Assign tasks based on agent capabilities
- `'adaptive'`: Dynamically adjust based on performance

**Example**:
```json
{
  "ruvSwarm": {
    "enabled": true,
    "defaultTopology": "mesh",
    "maxAgents": 8,
    "defaultStrategy": "adaptive",
    "autoInit": true,
    "enableHooks": true,
    "enablePersistence": true,
    "enableNeuralTraining": true,
    "configPath": ".claude/ruv-swarm-config.json"
  }
}
```

---

### Section 8: Claude API (Optional)

Claude API configuration for direct API access.

| Setting | Type | Required | Default | Description |
|---------|------|----------|---------|-------------|
| `apiKey` | string | ❌ No | `undefined` | Anthropic API key (from ANTHROPIC_API_KEY env var) |
| `model` | enum | ❌ No | `'claude-3-sonnet-20240229'` | Claude model to use |
| `temperature` | number | ❌ No | `0.7` | Sampling temperature (0-1) |
| `maxTokens` | number | ❌ No | `4096` | Maximum tokens in response (1-100000) |
| `topP` | number | ❌ No | `1` | Nucleus sampling parameter (0-1) |
| `topK` | number | ❌ No | `undefined` | Top-k sampling parameter |
| `systemPrompt` | string | ❌ No | `undefined` | System prompt for Claude |
| `timeout` | number | ❌ No | `60000` | API request timeout (ms) |
| `retryAttempts` | number | ❌ No | `3` | Number of retry attempts |
| `retryDelay` | number | ❌ No | `1000` | Delay between retries (ms) |

**Model Options**:
- `'claude-3-opus-20240229'`: Most capable model
- `'claude-3-sonnet-20240229'`: Balanced performance and speed
- `'claude-3-haiku-20240307'`: Fastest model
- `'claude-2.1'`: Previous generation
- `'claude-2.0'`: Previous generation
- `'claude-instant-1.2'`: Fast, low-cost model

**Temperature**:
- `0.0`: Deterministic, focused responses
- `0.5`: Balanced creativity and consistency
- `1.0`: Maximum creativity and randomness

**Example**:
```json
{
  "claude": {
    "apiKey": "sk-ant-...",
    "model": "claude-3-sonnet-20240229",
    "temperature": 0.7,
    "maxTokens": 4096,
    "topP": 1,
    "timeout": 60000,
    "retryAttempts": 3,
    "retryDelay": 1000
  }
}
```

---

## Type Definitions

### TypeScript Interface

```typescript
export interface Config {
  orchestrator: {
    maxConcurrentAgents: number;
    taskQueueSize: number;
    healthCheckInterval: number;
    shutdownTimeout: number;
  };
  terminal: {
    type: 'auto' | 'vscode' | 'native';
    poolSize: number;
    recycleAfter: number;
    healthCheckInterval: number;
    commandTimeout: number;
  };
  memory: {
    backend: 'sqlite' | 'markdown' | 'hybrid';
    cacheSizeMB: number;
    syncInterval: number;
    conflictResolution: 'crdt' | 'timestamp' | 'manual';
    retentionDays: number;
  };
  coordination: {
    maxRetries: number;
    retryDelay: number;
    deadlockDetection: boolean;
    resourceTimeout: number;
    messageTimeout: number;
  };
  mcp: {
    transport: 'stdio' | 'http' | 'websocket';
    port: number;
    tlsEnabled: boolean;
  };
  logging: {
    level: 'debug' | 'info' | 'warn' | 'error';
    format: 'json' | 'text';
    destination: 'console' | 'file';
  };
  ruvSwarm: {
    enabled: boolean;
    defaultTopology: 'mesh' | 'hierarchical' | 'ring' | 'star';
    maxAgents: number;
    defaultStrategy: 'balanced' | 'specialized' | 'adaptive';
    autoInit: boolean;
    enableHooks: boolean;
    enablePersistence: boolean;
    enableNeuralTraining: boolean;
    configPath?: string;
  };
  claude?: {
    apiKey?: string;
    model?: 'claude-3-opus-20240229' | 'claude-3-sonnet-20240229' |
             'claude-3-haiku-20240307' | 'claude-2.1' | 'claude-2.0' |
             'claude-instant-1.2';
    temperature?: number;
    maxTokens?: number;
    topP?: number;
    topK?: number;
    systemPrompt?: string;
    timeout?: number;
    retryAttempts?: number;
    retryDelay?: number;
  };
}
```

### JSON Schema

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "required": ["orchestrator", "terminal", "memory", "coordination", "mcp", "logging", "ruvSwarm"],
  "properties": {
    "orchestrator": {
      "type": "object",
      "required": ["maxConcurrentAgents", "taskQueueSize", "healthCheckInterval", "shutdownTimeout"],
      "properties": {
        "maxConcurrentAgents": { "type": "number", "minimum": 1, "maximum": 100 },
        "taskQueueSize": { "type": "number", "minimum": 1, "maximum": 10000 },
        "healthCheckInterval": { "type": "number", "minimum": 1000, "maximum": 300000 },
        "shutdownTimeout": { "type": "number", "minimum": 1000, "maximum": 300000 }
      }
    },
    "terminal": {
      "type": "object",
      "required": ["type", "poolSize", "recycleAfter", "healthCheckInterval", "commandTimeout"],
      "properties": {
        "type": { "type": "string", "enum": ["auto", "vscode", "native"] },
        "poolSize": { "type": "number", "minimum": 1, "maximum": 50 },
        "recycleAfter": { "type": "number", "minimum": 1, "maximum": 1000 },
        "healthCheckInterval": { "type": "number", "minimum": 1000, "maximum": 3600000 },
        "commandTimeout": { "type": "number", "minimum": 1000, "maximum": 3600000 }
      }
    },
    "memory": {
      "type": "object",
      "required": ["backend", "cacheSizeMB", "syncInterval", "conflictResolution", "retentionDays"],
      "properties": {
        "backend": { "type": "string", "enum": ["sqlite", "markdown", "hybrid"] },
        "cacheSizeMB": { "type": "number", "minimum": 1, "maximum": 10000 },
        "syncInterval": { "type": "number", "minimum": 1000, "maximum": 300000 },
        "conflictResolution": { "type": "string", "enum": ["crdt", "timestamp", "manual"] },
        "retentionDays": { "type": "number", "minimum": 1, "maximum": 3650 }
      }
    },
    "coordination": {
      "type": "object",
      "required": ["maxRetries", "retryDelay", "deadlockDetection", "resourceTimeout", "messageTimeout"],
      "properties": {
        "maxRetries": { "type": "number", "minimum": 0, "maximum": 100 },
        "retryDelay": { "type": "number", "minimum": 100, "maximum": 60000 },
        "deadlockDetection": { "type": "boolean" },
        "resourceTimeout": { "type": "number", "minimum": 1000, "maximum": 3600000 },
        "messageTimeout": { "type": "number", "minimum": 1000, "maximum": 300000 }
      }
    },
    "mcp": {
      "type": "object",
      "required": ["transport", "port", "tlsEnabled"],
      "properties": {
        "transport": { "type": "string", "enum": ["stdio", "http", "websocket"] },
        "port": { "type": "number", "minimum": 1, "maximum": 65535 },
        "tlsEnabled": { "type": "boolean" }
      }
    },
    "logging": {
      "type": "object",
      "required": ["level", "format", "destination"],
      "properties": {
        "level": { "type": "string", "enum": ["debug", "info", "warn", "error"] },
        "format": { "type": "string", "enum": ["json", "text"] },
        "destination": { "type": "string", "enum": ["console", "file"] }
      }
    },
    "ruvSwarm": {
      "type": "object",
      "required": ["enabled", "defaultTopology", "maxAgents", "defaultStrategy", "autoInit", "enableHooks", "enablePersistence", "enableNeuralTraining"],
      "properties": {
        "enabled": { "type": "boolean" },
        "defaultTopology": { "type": "string", "enum": ["mesh", "hierarchical", "ring", "star"] },
        "maxAgents": { "type": "number", "minimum": 1, "maximum": 100 },
        "defaultStrategy": { "type": "string", "enum": ["balanced", "specialized", "adaptive"] },
        "autoInit": { "type": "boolean" },
        "enableHooks": { "type": "boolean" },
        "enablePersistence": { "type": "boolean" },
        "enableNeuralTraining": { "type": "boolean" },
        "configPath": { "type": "string" }
      }
    },
    "claude": {
      "type": "object",
      "properties": {
        "apiKey": { "type": "string" },
        "model": { "type": "string", "enum": ["claude-3-opus-20240229", "claude-3-sonnet-20240229", "claude-3-haiku-20240307", "claude-2.1", "claude-2.0", "claude-instant-1.2"] },
        "temperature": { "type": "number", "minimum": 0, "maximum": 1 },
        "maxTokens": { "type": "number", "minimum": 1, "maximum": 100000 },
        "topP": { "type": "number", "minimum": 0, "maximum": 1 },
        "topK": { "type": "number" },
        "systemPrompt": { "type": "string" },
        "timeout": { "type": "number" },
        "retryAttempts": { "type": "number" },
        "retryDelay": { "type": "number" }
      }
    }
  }
}
```

---

## Validation Rules

See `settings-hierarchy-complete.md` Section 9 (Validation System) for comprehensive validation rules.

**Quick Summary**:
- All required fields must be present
- Numeric fields validated against min/max ranges
- Enum fields validated against allowed values
- Cross-field dependencies enforced
- Custom validators run for complex rules
- Warnings logged for sub-optimal configurations

---

## Default Values

Complete default configuration:

```json
{
  "orchestrator": {
    "maxConcurrentAgents": 10,
    "taskQueueSize": 100,
    "healthCheckInterval": 30000,
    "shutdownTimeout": 30000
  },
  "terminal": {
    "type": "auto",
    "poolSize": 5,
    "recycleAfter": 10,
    "healthCheckInterval": 60000,
    "commandTimeout": 300000
  },
  "memory": {
    "backend": "hybrid",
    "cacheSizeMB": 100,
    "syncInterval": 5000,
    "conflictResolution": "crdt",
    "retentionDays": 30
  },
  "coordination": {
    "maxRetries": 3,
    "retryDelay": 1000,
    "deadlockDetection": true,
    "resourceTimeout": 60000,
    "messageTimeout": 30000
  },
  "mcp": {
    "transport": "stdio",
    "port": 3000,
    "tlsEnabled": false
  },
  "logging": {
    "level": "info",
    "format": "json",
    "destination": "console"
  },
  "ruvSwarm": {
    "enabled": true,
    "defaultTopology": "mesh",
    "maxAgents": 8,
    "defaultStrategy": "adaptive",
    "autoInit": true,
    "enableHooks": true,
    "enablePersistence": true,
    "enableNeuralTraining": true,
    "configPath": ".claude/ruv-swarm-config.json"
  },
  "claude": {
    "model": "claude-3-sonnet-20240229",
    "temperature": 0.7,
    "maxTokens": 4096,
    "topP": 1,
    "timeout": 60000,
    "retryAttempts": 3,
    "retryDelay": 1000
  }
}
```

---

## Usage Examples

### Minimal Configuration

Only override what you need:

```json
{
  "orchestrator": {
    "maxConcurrentAgents": 5
  },
  "logging": {
    "level": "debug"
  }
}
```

Result: All other values use defaults.

### Development Profile

Optimized for local development:

```json
{
  "orchestrator": {
    "maxConcurrentAgents": 8
  },
  "terminal": {
    "type": "vscode",
    "poolSize": 4
  },
  "memory": {
    "backend": "markdown",
    "cacheSizeMB": 50
  },
  "logging": {
    "level": "debug",
    "format": "text"
  },
  "ruvSwarm": {
    "maxAgents": 5
  }
}
```

### Production Profile

Optimized for production deployment:

```json
{
  "orchestrator": {
    "maxConcurrentAgents": 20,
    "taskQueueSize": 500
  },
  "terminal": {
    "poolSize": 10
  },
  "memory": {
    "backend": "sqlite",
    "cacheSizeMB": 500
  },
  "coordination": {
    "maxRetries": 5
  },
  "mcp": {
    "transport": "http",
    "port": 8080,
    "tlsEnabled": true
  },
  "logging": {
    "level": "warn",
    "format": "json",
    "destination": "file"
  }
}
```

### Testing Profile

Optimized for testing:

```json
{
  "orchestrator": {
    "maxConcurrentAgents": 3,
    "taskQueueSize": 20
  },
  "terminal": {
    "poolSize": 2,
    "commandTimeout": 60000
  },
  "memory": {
    "backend": "markdown",
    "cacheSizeMB": 20,
    "retentionDays": 1
  },
  "logging": {
    "level": "debug",
    "format": "text"
  },
  "ruvSwarm": {
    "enabled": false
  }
}
```

---

## Summary

The claude-flow configuration schema provides:

✅ **35+ configuration options** across 8 major sections
✅ **Strict validation** with type checking and range enforcement
✅ **Flexible defaults** suitable for most use cases
✅ **Clear documentation** for every setting
✅ **Profile support** for environment-specific configs
✅ **TypeScript types** for compile-time safety
✅ **JSON Schema** for validation tooling

All settings are fully documented with types, ranges, defaults, and examples.
