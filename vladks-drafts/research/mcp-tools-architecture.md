# MCP Tools Architecture - Complete Reference

**Research Date**: 2025-10-09
**Project**: claude-flow (vladks fork)
**Investigation**: 03-build-packaging (Area 4: MCP Tools Extension)
**Researcher**: MCP Tools Extension Researcher

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [MCP Server Architecture](#mcp-server-architecture)
3. [Tool Registration System](#tool-registration-system)
4. [Discovery and Listing Mechanism](#discovery-and-listing-mechanism)
5. [Integration with Claude Code](#integration-with-claude-code)
6. [Tool Lifecycle](#tool-lifecycle)
7. [Advanced Features](#advanced-features)
8. [Code References](#code-references)

---

## Executive Summary

### Key Findings

**MCP Server Implementation**:
- Entry Point: `src/mcp/server.ts` (647 lines)
- SDK: `@modelcontextprotocol/sdk@1.0.4`
- Protocol Version: 2024-11-05
- Transport Options: stdio, HTTP

**Tool Categories** (3 groups):
1. **Built-in System Tools** (4 tools) - Registered in `MCPServer.registerBuiltInTools()`
2. **Claude-Flow Tools** (~25 tools) - Created via `createClaudeFlowTools()`
3. **Swarm Tools** (~20 tools) - Created via `createSwarmTools()`
4. **Ruv-Swarm Tools** (~46 tools) - Created via `createRuvSwarmTools()` (optional)

**Total Available Tools**: 95+ tools across all categories

**Architecture Pattern**: Modular tool groups with context injection

---

## MCP Server Architecture

### 1. Server Class Hierarchy

```typescript
// Main server interface
export interface IMCPServer {
  start(): Promise<void>;
  stop(): Promise<void>;
  registerTool(tool: MCPTool): void;
  getHealthStatus(): Promise<{ healthy: boolean; error?: string; metrics?: Record<string, number> }>;
  getMetrics(): MCPMetrics;
  getSessions(): MCPSession[];
  getSession(sessionId: string): MCPSession | undefined;
  terminateSession(sessionId: string): void;
}

// Implementation
export class MCPServer implements IMCPServer {
  private transport: ITransport;
  private toolRegistry: ToolRegistry;
  private router: RequestRouter;
  private sessionManager: ISessionManager;
  private authManager: IAuthManager;
  private loadBalancer?: ILoadBalancer;
  private requestQueue?: RequestQueue;
  private running = false;
  private currentSession?: MCPSession | undefined;
}
```

**Location**: `/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/src/mcp/server.ts`

### 2. Server Information

```typescript
private readonly serverInfo = {
  name: 'Claude-Flow MCP Server',
  version: '1.0.0',
};

private readonly supportedProtocolVersion: MCPProtocolVersion = {
  major: 2024,
  minor: 11,
  patch: 5,
};

private readonly serverCapabilities: MCPCapabilities = {
  logging: { level: 'info' },
  tools: { listChanged: true },
  resources: { listChanged: false, subscribe: false },
  prompts: { listChanged: false },
};
```

### 3. Server Initialization Flow

```mermaid
sequenceDiagram
    participant Client as Claude Code
    participant Server as MCPServer
    participant Transport as ITransport
    participant Registry as ToolRegistry

    Client->>Server: new MCPServer(config)
    Server->>Transport: createTransport()
    Server->>Registry: new ToolRegistry()
    Server->>Server: new SessionManager()
    Server->>Server: new AuthManager()

    Client->>Server: start()
    Server->>Transport: transport.start()
    Server->>Server: registerBuiltInTools()
    Server->>Server: registerClaudeFlowTools()
    Server->>Server: registerSwarmTools()
    Server->>Server: registerRuvSwarmTools()
    Server-->>Client: Server running
```

### 4. Components

#### a. Transport Layer
- **Stdio Transport**: For CLI integration (default)
- **HTTP Transport**: For web-based integration
- **Location**: `src/mcp/transports/`

```typescript
interface ITransport {
  start(): Promise<void>;
  stop(): Promise<void>;
  onRequest(handler: (request: MCPRequest) => Promise<MCPResponse>): void;
  getHealthStatus(): Promise<{ healthy: boolean; error?: string; metrics?: Record<string, number> }>;
}
```

#### b. Tool Registry
- Central tool storage and validation
- Capability negotiation
- Metrics tracking
- **Location**: `src/mcp/tools.ts` (553 lines)

#### c. Request Router
- Method dispatch
- RPC handling
- Tool invocation
- **Location**: `src/mcp/router.ts` (241 lines)

#### d. Session Manager
- Multi-client support
- Session lifecycle
- Activity tracking

#### e. Auth Manager
- Token-based authentication
- Permission checking

---

## Tool Registration System

### 1. MCPTool Interface

The core tool definition interface used by claude-flow:

```typescript
export interface MCPTool {
  name: string;                    // Format: "namespace/tool-name"
  description: string;              // Human-readable description
  inputSchema: {                    // JSON Schema for input validation
    type: string;
    properties?: Record<string, any>;
    required?: string[];
  };
  handler: (input: unknown, context?: MCPContext) => Promise<unknown>;
}
```

**Key Requirements**:
1. **Name Format**: Must use `namespace/name` format (validated in ToolRegistry)
2. **Description**: Must be non-empty string
3. **Handler**: Must be async function
4. **InputSchema**: Must be valid JSON Schema object

### 2. Tool Registration API

#### Direct Registration

```typescript
// Method 1: Direct registration on server instance
server.registerTool({
  name: 'custom/my-tool',
  description: 'My custom tool',
  inputSchema: {
    type: 'object',
    properties: {
      param1: { type: 'string' },
      param2: { type: 'number' }
    },
    required: ['param1']
  },
  handler: async (input: any) => {
    return { result: 'success' };
  }
});
```

#### Batch Registration with Context

```typescript
// Method 2: Create tool array with context injection
const tools = createMyTools(logger);

for (const tool of tools) {
  // Wrap handler to inject context
  const originalHandler = tool.handler;
  tool.handler = async (input: unknown, context?: MCPContext) => {
    const myContext = {
      ...context,
      myService: serviceInstance,
    };
    return await originalHandler(input, myContext);
  };

  server.registerTool(tool);
}
```

### 3. Tool Registry Implementation

**Location**: `src/mcp/tools.ts`

Key features:
- **Validation**: Schema validation on registration
- **Metrics**: Tracks invocations, success/failure rates, execution time
- **Capabilities**: Extended metadata for discovery
- **Events**: Emits toolRegistered, toolExecuted events

```typescript
export class ToolRegistry extends EventEmitter {
  private tools = new Map<string, MCPTool>();
  private capabilities = new Map<string, ToolCapability>();
  private metrics = new Map<string, ToolMetrics>();
  private categories = new Set<string>();
  private tags = new Set<string>();

  register(tool: MCPTool, capability?: ToolCapability): void {
    // Validates tool structure
    // Registers in tools map
    // Initializes metrics
    // Emits toolRegistered event
  }

  async executeTool(name: string, input: unknown, context?: any): Promise<unknown> {
    // Validates input against schema
    // Checks capabilities and permissions
    // Executes handler with metrics tracking
    // Emits toolExecuted event
  }
}
```

### 4. Enhanced Tool Capabilities

```typescript
export interface ToolCapability {
  name: string;
  version: string;
  description: string;
  category: string;                        // e.g., "agents", "memory", "system"
  tags: string[];                          // e.g., ["filesystem", "search"]
  requiredPermissions?: string[];          // Permission checks
  supportedProtocolVersions: MCPProtocolVersion[];
  dependencies?: string[];                 // Tool dependencies
  deprecated?: boolean;
  deprecationMessage?: string;
}
```

### 5. Validation Rules

**Name Validation**:
```typescript
// Must contain namespace separator
if (!tool.name.includes('/')) {
  throw new MCPError('Tool name must be in format: namespace/name');
}
```

**Schema Validation**:
- Required properties checked
- Type validation for known types (string, number, boolean, object, array)
- Custom validation logic can be added

**Permission Validation**:
- Checks context.permissions against tool.capability.requiredPermissions
- Blocks execution if permissions insufficient

---

## Discovery and Listing Mechanism

### 1. Built-in Discovery Methods

#### a. List All Tools

**Method**: `tools/list`
**Returns**: Array of tool summaries

```typescript
// Built-in tool registered at line 471-481 of server.ts
this.registerTool({
  name: 'tools/list',
  description: 'List all available tools',
  inputSchema: {
    type: 'object',
    properties: {},
  },
  handler: async () => {
    return this.toolRegistry.listTools();
  },
});

// Returns:
[
  { name: 'system/info', description: 'Get system information' },
  { name: 'agents/spawn', description: 'Spawn a new Claude agent...' },
  // ... all registered tools
]
```

#### b. Get Tool Schema

**Method**: `tools/schema`
**Returns**: Complete tool definition

```typescript
// Built-in tool registered at line 483-505 of server.ts
this.registerTool({
  name: 'tools/schema',
  description: 'Get schema for a specific tool',
  inputSchema: {
    type: 'object',
    properties: {
      name: { type: 'string' },
    },
    required: ['name'],
  },
  handler: async (input: any) => {
    const tool = this.toolRegistry.getTool(input.name);
    if (!tool) {
      throw new Error(`Tool not found: ${input.name}`);
    }
    return {
      name: tool.name,
      description: tool.description,
      inputSchema: tool.inputSchema,
    };
  },
});
```

### 2. Advanced Discovery

**Query-Based Discovery**:

```typescript
interface ToolDiscoveryQuery {
  category?: string;                      // Filter by category
  tags?: string[];                        // Filter by tags
  capabilities?: string[];                // Filter by capabilities
  protocolVersion?: MCPProtocolVersion;   // Check compatibility
  includeDeprecated?: boolean;            // Include deprecated tools
  permissions?: string[];                 // Filter by permissions
}

// Usage:
const results = toolRegistry.discoverTools({
  category: 'agents',
  tags: ['orchestration'],
  includeDeprecated: false
});
```

### 3. Router Integration

**Location**: `src/mcp/router.ts`

The router handles method dispatch:

```typescript
async route(request: MCPRequest): Promise<unknown> {
  const { method, params } = request;

  // Built-in RPC methods
  if (method.startsWith('rpc.')) {
    return await this.handleRPCMethod(method, params);
  }

  // Tool methods
  if (method.startsWith('tools.')) {
    return await this.handleToolMethod(method, params);
  }

  // Direct tool invocation
  const tool = this.toolRegistry.getTool(method);
  if (tool) {
    return await this.toolRegistry.executeTool(method, params);
  }

  throw new MCPMethodNotFoundError(method);
}
```

### 4. Tool Metrics

```typescript
interface ToolMetrics {
  name: string;
  totalInvocations: number;
  successfulInvocations: number;
  failedInvocations: number;
  averageExecutionTime: number;
  lastInvoked?: Date;
  totalExecutionTime: number;
}

// Access metrics:
const metrics = toolRegistry.getToolMetrics('agents/spawn');
// or
const allMetrics = toolRegistry.getToolMetrics();
```

---

## Integration with Claude Code

### 1. MCP Configuration

Claude Code discovers MCP servers via configuration file:

**Location**: `~/.config/claude/mcp.json` or project `.claude/mcp.json`

```json
{
  "mcpServers": {
    "claude-flow": {
      "command": "npx",
      "args": ["claude-flow@alpha", "mcp", "start"],
      "env": {
        "CLAUDE_FLOW_ENV": "production"
      }
    }
  }
}
```

### 2. Server Startup Command

**Entry Point**: `bin/claude-flow.js mcp start`

```typescript
// Simplified startup flow
async function startMCPServer(config: MCPConfig) {
  const server = new MCPServer(
    config,
    eventBus,
    logger,
    orchestrator,
    swarmCoordinator,
    agentManager,
    resourceManager,
    messageBus,
    monitor
  );

  await server.start();

  // Server now listening on stdio
  // Tools are registered and available to Claude Code
}
```

### 3. Communication Protocol

**Transport**: JSON-RPC 2.0 over stdio

**Request Format**:
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "agents/spawn",
  "params": {
    "type": "coder",
    "name": "Backend Developer"
  }
}
```

**Response Format**:
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "agentId": "agent_1234567890",
    "sessionId": "session_abc123",
    "status": "spawned"
  }
}
```

### 4. Session Management

```typescript
interface MCPSession {
  id: string;
  transport: 'stdio' | 'http';
  isInitialized: boolean;
  metadata?: {
    clientInfo?: {
      name: string;
      version: string;
    };
    protocolVersion?: MCPProtocolVersion;
  };
}

// Session lifecycle:
1. Client sends "initialize" request
2. Server creates session
3. Server registers tools
4. Tools available for invocation
5. Session maintained until disconnect
```

### 5. Tool Namespace Organization

**Current Namespaces**:

| Namespace | Description | Tool Count | Example |
|-----------|-------------|------------|---------|
| `system/` | System info and health | 2 | `system/info` |
| `tools/` | Tool management | 2 | `tools/list` |
| `agents/` | Agent management | 5 | `agents/spawn` |
| `tasks/` | Task orchestration | 5 | `tasks/create` |
| `memory/` | Memory operations | 5 | `memory/store` |
| `workflows/` | Workflow execution | 3 | `workflows/execute` |
| `swarm/` | Swarm coordination | 20+ | `swarm/create-objective` |
| `agent/` | Low-level agent ops | 2 | `agent/create` |
| `resource/` | Resource management | 2 | `resource/register` |
| `message/` | Messaging system | 2 | `message/send` |
| `monitor/` | System monitoring | 2 | `monitor/get-metrics` |
| `mcp__ruv-swarm__` | Ruv-swarm integration | 46+ | `mcp__ruv-swarm__swarm_init` |

---

## Tool Lifecycle

### 1. Registration Phase

```mermaid
graph LR
    A[Define Tool] --> B[Validate Schema]
    B --> C[Register in ToolRegistry]
    C --> D[Initialize Metrics]
    D --> E[Emit toolRegistered Event]
    E --> F[Tool Available]
```

**Code Flow**:
```typescript
// 1. Tool definition
const tool: MCPTool = {
  name: 'custom/my-tool',
  description: '...',
  inputSchema: {...},
  handler: async (input, context) => {...}
};

// 2. Validation
toolRegistry.register(tool);  // Throws if invalid

// 3. Storage
tools.set(tool.name, tool);
capabilities.set(tool.name, defaultCapability);
metrics.set(tool.name, initialMetrics);

// 4. Event
this.emit('toolRegistered', { name: tool.name });
```

### 2. Invocation Phase

```mermaid
sequenceDiagram
    participant Client
    participant Router
    participant Registry
    participant Handler

    Client->>Router: invoke("agents/spawn", params)
    Router->>Registry: executeTool("agents/spawn", params)
    Registry->>Registry: validateInput(params)
    Registry->>Registry: checkCapabilities()
    Registry->>Handler: handler(params, context)
    Handler-->>Registry: result
    Registry->>Registry: updateMetrics()
    Registry->>Registry: emit('toolExecuted')
    Registry-->>Router: result
    Router-->>Client: result
```

**Execution Steps**:
1. **Request Routing**: Router identifies tool by method name
2. **Input Validation**: Schema validation against inputSchema
3. **Capability Check**: Permissions, protocol version, deprecation
4. **Metrics Start**: Record start time
5. **Handler Execution**: Call tool.handler(input, context)
6. **Metrics Update**: Record success/failure, execution time
7. **Event Emission**: toolExecuted event
8. **Response Return**: Result or error

### 3. Context Injection

**Context Flow**:

```typescript
// Server-level context preparation
const claudeFlowContext: ClaudeFlowToolContext = {
  sessionId: session.id,
  userId: session.userId,
  permissions: session.permissions,
  orchestrator: this.orchestrator,       // Injected by server
};

// Tool receives context
handler: async (input: any, context?: ClaudeFlowToolContext) => {
  // Access injected services
  const result = await context.orchestrator.spawnAgent(profile);
  return result;
}
```

**Available Context Fields**:
- `sessionId`: Current session ID
- `userId`: Authenticated user (if auth enabled)
- `permissions`: User permissions array
- `orchestrator`: Orchestrator instance (Claude-Flow tools)
- `swarmCoordinator`: Swarm coordinator (Swarm tools)
- `agentManager`: Agent manager (Swarm tools)
- `resourceManager`: Resource manager (Swarm tools)
- `messageBus`: Message bus (Swarm tools)
- `monitor`: Monitor instance (Swarm tools)

### 4. Error Handling

```typescript
// Tool execution error flow
try {
  const result = await tool.handler(input, context);
  return result;
} catch (error) {
  // Update failure metrics
  metrics.failedInvocations++;

  // Log error
  logger.error('Tool execution failed', { name, error });

  // Emit event
  this.emit('toolExecuted', { name, success: false, error });

  // Rethrow for router to handle
  throw error;
}

// Router converts to MCP error format
{
  jsonrpc: '2.0',
  id: request.id,
  error: {
    code: -32603,
    message: error.message,
    data: error.details
  }
}
```

### 5. Metrics Collection

**Tracked Metrics**:
```typescript
interface ToolMetrics {
  totalInvocations: number;          // All calls
  successfulInvocations: number;     // Successful calls
  failedInvocations: number;         // Failed calls
  averageExecutionTime: number;      // Calculated average
  totalExecutionTime: number;        // Sum of all execution times
  lastInvoked?: Date;                // Most recent invocation
}

// Metrics updated on each execution
metrics.totalInvocations++;
if (success) {
  metrics.successfulInvocations++;
} else {
  metrics.failedInvocations++;
}
metrics.totalExecutionTime += executionTime;
metrics.averageExecutionTime = metrics.totalExecutionTime / metrics.totalInvocations;
metrics.lastInvoked = new Date();
```

---

## Advanced Features

### 1. Dynamic Agent Type Loading

Claude-Flow tools support dynamic agent type discovery from `.claude/agents/`:

```typescript
async function enhanceToolWithAgentTypes(tool: MCPTool): Promise<MCPTool> {
  const availableTypes = await getAvailableAgentTypes();  // Reads .claude/agents/

  // Find agent type fields in schema
  function addEnumToAgentTypeFields(obj: any) {
    if (key === 'type' && field.description?.includes('loaded dynamically')) {
      field.enum = availableTypes;  // ['coder', 'researcher', 'tester', ...]
    }
  }

  return enhancedTool;
}
```

**Benefits**:
- Tools automatically adapt to available agents
- No hardcoded agent type lists
- Custom agents immediately available

### 2. Event System

**Tool Registry Events**:
```typescript
registry.on('toolRegistered', ({ name, capability }) => {
  console.log(`New tool registered: ${name}`);
});

registry.on('toolExecuted', ({ name, success, executionTime }) => {
  console.log(`Tool ${name} executed in ${executionTime}ms`);
});

registry.on('metricsReset', ({ toolName }) => {
  console.log(`Metrics reset for ${toolName || 'all tools'}`);
});
```

### 3. Load Balancing

Optional load balancer for rate limiting and circuit breaking:

```typescript
if (config.loadBalancer?.enabled) {
  this.loadBalancer = new LoadBalancer(config.loadBalancer, logger);
  this.requestQueue = new RequestQueue(1000, 30000, logger);
}

// Check before execution
const allowed = await this.loadBalancer.shouldAllowRequest(session, request);
if (!allowed) {
  return { error: { code: -32000, message: 'Rate limit exceeded' } };
}
```

### 4. Authentication

Optional token-based authentication:

```typescript
this.authManager = new AuthManager(
  { enabled: true, method: 'token' },
  logger
);

// Auth check in session
const authenticated = await authManager.authenticate(token);
```

### 5. Protocol Version Negotiation

```typescript
function isProtocolVersionCompatible(
  client: MCPProtocolVersion,
  supported: MCPProtocolVersion
): boolean {
  // Major version must match
  if (client.major !== supported.major) return false;

  // Client minor version must not exceed supported
  if (client.minor > supported.minor) return false;

  return true;
}
```

---

## Code References

### Primary Files

| File | Lines | Description |
|------|-------|-------------|
| `src/mcp/server.ts` | 647 | Main MCP server implementation |
| `src/mcp/tools.ts` | 553 | Tool registry with metrics and discovery |
| `src/mcp/router.ts` | 241 | Request routing and method dispatch |
| `src/mcp/swarm-tools.ts` | 830 | Swarm coordination tools (20+ tools) |
| `src/mcp/claude-flow-tools.ts` | ~1000 | Claude-Flow specific tools (~25 tools) |
| `src/mcp/ruv-swarm-tools.ts` | ~800 | Ruv-swarm integration tools (46+ tools) |

### Supporting Files

| File | Description |
|------|-------------|
| `src/mcp/transports/base.ts` | Transport interface |
| `src/mcp/transports/stdio.ts` | Stdio transport implementation |
| `src/mcp/transports/http.ts` | HTTP transport implementation |
| `src/mcp/session-manager.ts` | Session lifecycle management |
| `src/mcp/auth.ts` | Authentication manager |
| `src/mcp/load-balancer.ts` | Rate limiting and circuit breaking |
| `src/types/mcp.d.ts` | TypeScript type definitions |
| `src/utils/types.ts` | MCPTool, MCPContext interfaces |

### SDK References

| Package | Version | Location |
|---------|---------|----------|
| `@modelcontextprotocol/sdk` | 1.0.4 | `node_modules/@modelcontextprotocol/sdk/` |
| Type definitions | - | `dist/esm/types.d.ts` |
| Server classes | - | `dist/esm/server/` |

---

## Summary

**MCP Tools Architecture** in claude-flow provides:

1. **Modular Design**: Tools organized in functional groups (agents, tasks, memory, swarm)
2. **Extensible**: Easy to add new tools via MCPTool interface
3. **Observable**: Comprehensive metrics and event system
4. **Secure**: Optional authentication and permission checking
5. **Robust**: Input validation, error handling, load balancing
6. **Discoverable**: Built-in discovery methods and query-based filtering
7. **Context-Aware**: Dependency injection for service access

**Extension Points**:
- Create new tool files following pattern of `claude-flow-tools.ts`
- Register tools in `server.ts` during initialization
- Use context injection to access system services
- Leverage dynamic agent type discovery for flexibility

**Next Steps**: See `mcp-server-extension-guide.md` for implementation patterns and templates.
