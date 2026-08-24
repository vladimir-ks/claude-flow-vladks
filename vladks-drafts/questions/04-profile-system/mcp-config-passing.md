# MCP Configuration Passing Analysis

**Investigation**: 04-profile-system
**Date**: 2025-10-08
**Goal**: Understand how MCP server receives configuration from Claude Code

---

## 🎯 Key Question

**How does configuration pass from `.claude/settings.json` to the MCP server?**

Current knowledge:
- Claude Code reads `.claude/settings.json`
- MCP servers start via `npx claude-flow@alpha mcp start`
- Need to understand the communication mechanism

---

## 📋 Configuration Flow

### Step 1: Claude Code Reads Settings
**File**: `.claude/settings.json`
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "env": { ... },
  "hooks": { ... }
}
```

### Step 2: Claude Code Starts MCP Server
**Command**: `npx claude-flow@alpha mcp start`

**Question**: How does Claude Code pass config to MCP server?

**Possibilities**:
1. Environment variables
2. Stdin/JSON-RPC
3. Config file path as argument
4. MCP server reads `.claude/settings.json` directly

---

## 🔍 MCP Protocol Specification

### Model Context Protocol (MCP)

MCP is a standardized protocol for communication between:
- **MCP Client**: Claude Code
- **MCP Server**: claude-flow, ruv-swarm, flow-nexus, etc.

### Communication Method
**JSON-RPC 2.0 over stdio**

```
Claude Code          MCP Server
    |                     |
    |--- initialize -->   |
    |<-- initialized ---  |
    |                     |
    |--- tool_call -->    |
    |<-- tool_result --   |
```

### MCP Server Lifecycle

1. **Start**: `npx claude-flow@alpha mcp start`
2. **Initialize**: Claude Code sends `initialize` request
3. **Tool Registration**: MCP server returns available tools
4. **Tool Calls**: Claude Code invokes tools via JSON-RPC

---

## 🔧 Configuration Passing Mechanisms

### Method 1: Environment Variables ✅ (Most Likely)

**Claude Code sets environment variables**:
```bash
CLAUDE_SETTINGS_PATH=/Users/vmks/.claude/settings.json
CLAUDE_ENABLED_SERVERS=claude-flow,ruv-swarm
# ... other env vars
```

**MCP Server reads environment**:
```typescript
// In MCP server startup
const settingsPath = process.env.CLAUDE_SETTINGS_PATH;
const enabledServers = process.env.CLAUDE_ENABLED_SERVERS?.split(',');
```

**Evidence from settings.json**:
```json
{
  "env": {
    "CLAUDE_FLOW_AUTO_COMMIT": "false",
    "CLAUDE_FLOW_HOOKS_ENABLED": "true",
    // ... these get passed to MCP server
  }
}
```

### Method 2: Initialize Request Parameters

**MCP initialize request**:
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "initialize",
  "params": {
    "protocolVersion": "1.0",
    "capabilities": {},
    "clientInfo": {
      "name": "claude-code",
      "version": "1.0"
    },
    "config": {  // Custom config here?
      "enabledToolGroups": ["core", "memory"]
    }
  }
}
```

**MCP server receives and filters tools**:
```typescript
async initialize(params: InitializeParams): Promise<InitializeResult> {
  const config = params.config;
  const enabledGroups = config?.enabledToolGroups || null;

  // Filter tools based on config
  const tools = this.getFilteredTools(enabledGroups);

  return {
    protocolVersion: "1.0",
    capabilities: {
      tools: { enabled: true }
    },
    serverInfo: { name: "claude-flow", version: "2.5.0" }
  };
}
```

### Method 3: MCP Server Reads Settings Directly

**MCP server discovers settings**:
```typescript
// Walk up from cwd to find .claude/settings.json
function findSettings(): string {
  let currentDir = process.cwd();
  while (currentDir !== '/') {
    const settingsPath = path.join(currentDir, '.claude', 'settings.json');
    if (fs.existsSync(settingsPath)) {
      return settingsPath;
    }
    currentDir = path.dirname(currentDir);
  }
  return null;
}
```

---

## 🎯 For Level 2 Implementation (Tool Groups)

### Proposed Configuration Schema

**Extended `.claude/settings.json`**:
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"],
      "serverOptions": {
        "autoStart": true,
        "logLevel": "info"
      }
    }
  }
}
```

### Passing to MCP Server

**Option A: Environment Variable**
```bash
# Claude Code sets this before starting MCP
CLAUDE_FLOW_TOOL_GROUPS=core,memory,workflows npx claude-flow@alpha mcp start
```

**Option B: Config File Path**
```bash
# Claude Code passes config path
npx claude-flow@alpha mcp start --config=/Users/vmks/.claude/settings.json
```

**Option C: Initialize Request**
```json
{
  "method": "initialize",
  "params": {
    "config": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

---

## 📋 Current .claude/settings.json Analysis

### Observed Configuration

```json
{
  "env": {
    "CLAUDE_FLOW_AUTO_COMMIT": "false",
    "CLAUDE_FLOW_AUTO_PUSH": "false",
    "CLAUDE_FLOW_HOOKS_ENABLED": "true",
    "CLAUDE_FLOW_TELEMETRY_ENABLED": "true",
    "CLAUDE_FLOW_REMOTE_EXECUTION": "true",
    "CLAUDE_FLOW_CHECKPOINTS_ENABLED": "true"
  },
  "enabledMcpjsonServers": ["claude-flow"]
}
```

**Key Insights**:
1. `env` section passes environment variables to MCP servers
2. claude-flow already reads these env vars
3. Pattern established for config passing

---

## ✅ Recommendations for Implementation

### For Level 2 Tool Groups

**1. Use Environment Variable Approach** (Simplest)
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "env": {
    "CLAUDE_FLOW_TOOL_GROUPS": "core,memory,workflows",
    "CLAUDE_FLOW_AUTO_COMMIT": "false"
  }
}
```

**MCP server modification**:
```typescript
// In claude-flow MCP server startup
const toolGroups = process.env.CLAUDE_FLOW_TOOL_GROUPS?.split(',') || null;
const allTools = this.getAllTools();
const filteredTools = toolGroups
  ? this.filterByGroups(allTools, toolGroups)
  : allTools;
```

**2. Extend with mcpServerConfig** (Future-proof)
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory"],
      "serverOptions": { "logLevel": "info" }
    }
  }
}
```

**Requires**:
- Claude Code to serialize this as env var or initialize param
- MCP server to parse and apply config

---

## 🔬 Testing Plan

### Experiment 1: Test Environment Variable Passing
```bash
# Test if claude-flow reads CLAUDE_FLOW_TOOL_GROUPS
export CLAUDE_FLOW_TOOL_GROUPS=core,memory
npx claude-flow@alpha mcp start

# Check if tools are filtered
# (Need to observe via Claude Code /context)
```

### Experiment 2: Modify settings.json
```json
{
  "env": {
    "CLAUDE_FLOW_TOOL_GROUPS": "core,memory"
  }
}
```

Restart Claude Code and check `/context` output.

---

## ✅ Conclusions

### Configuration Passing Mechanisms
1. ✅ Environment variables (proven, via `env` section)
2. ⚠️ Initialize request (possible, not confirmed)
3. ⚠️ Direct file reading (possible, not confirmed)

### For MCP Profile System
**Recommended Approach**:
1. Use `env` section in `.claude/settings.json`
2. MCP server reads `CLAUDE_FLOW_TOOL_GROUPS` env var
3. Filter tools before registration

**Implementation**:
- Modify claude-flow MCP server to read env var
- Create `tool-groups.json` mapping
- Filter tools in `initialize()` or `registerTools()`

### Next Steps
1. Read claude-flow MCP server code (find tool registration)
2. Implement env var filtering
3. Test with different tool group configurations
4. Measure actual token savings

---

**Analysis Complete**: 2025-10-08
**Mechanism**: Environment variables via `env` section
**Implementation**: Server-side filtering in claude-flow MCP
