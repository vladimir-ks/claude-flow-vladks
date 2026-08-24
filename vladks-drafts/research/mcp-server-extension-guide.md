# MCP Server Extension Guide - Adding Custom Tools

**Research Date**: 2025-10-09
**Project**: claude-flow (vladks fork)
**Investigation**: 03-build-packaging (Area 4: MCP Tools Extension)
**Companion Document**: `mcp-tools-architecture.md`

---

## Table of Contents

1. [Quick Start](#quick-start)
2. [Adding Tools to Existing MCP Server](#adding-tools-to-existing-mcp-server)
3. [Creating New MCP Servers](#creating-new-mcp-servers)
4. [Tool Definition Best Practices](#tool-definition-best-practices)
5. [Testing and Validation](#testing-and-validation)
6. [Common Patterns](#common-patterns)
7. [Troubleshooting](#troubleshooting)

---

## Quick Start

### 30-Second Tool Creation

```typescript
// 1. Create tool file: vladks/mcp-tools/my-tools.ts
import type { MCPTool } from '../../src/utils/types.js';

export function createMyTools(): MCPTool[] {
  return [{
    name: 'vladks/hello',
    description: 'Say hello from vladks fork',
    inputSchema: {
      type: 'object',
      properties: {
        name: { type: 'string' }
      },
      required: ['name']
    },
    handler: async (input: any) => {
      return { message: `Hello, ${input.name}!` };
    }
  }];
}

// 2. Register in server.ts (line ~560 after ruv-swarm registration)
import { createMyTools } from '../../vladks/mcp-tools/my-tools.js';

private async registerBuiltInTools(): Promise<void> {
  // ... existing tools registration ...

  // Register vladks custom tools
  const myTools = createMyTools();
  for (const tool of myTools) {
    this.registerTool(tool);
  }
  this.logger.info('Registered vladks custom tools', { count: myTools.length });
}

// 3. Test
npx claude-flow@alpha mcp start
// In another terminal:
echo '{"jsonrpc":"2.0","id":1,"method":"vladks/hello","params":{"name":"World"}}' | npx claude-flow@alpha mcp start
```

---

## Adding Tools to Existing MCP Server

### Pattern 1: Simple Tool Addition (No Dependencies)

**Best For**: Utility tools, calculations, data transformations

**File**: `vladks/mcp-tools/utility-tools.ts`

```typescript
import type { MCPTool } from '../../src/utils/types.js';
import type { ILogger } from '../../src/core/logger.js';

export function createUtilityTools(logger: ILogger): MCPTool[] {
  return [
    {
      name: 'vladks/encode-base64',
      description: 'Encode string to base64',
      inputSchema: {
        type: 'object',
        properties: {
          text: { type: 'string', description: 'Text to encode' }
        },
        required: ['text']
      },
      handler: async (input: any) => {
        logger.debug('Encoding to base64', { length: input.text.length });
        const encoded = Buffer.from(input.text).toString('base64');
        return { encoded, length: encoded.length };
      }
    },

    {
      name: 'vladks/decode-base64',
      description: 'Decode base64 string',
      inputSchema: {
        type: 'object',
        properties: {
          encoded: { type: 'string', description: 'Base64 encoded string' }
        },
        required: ['encoded']
      },
      handler: async (input: any) => {
        logger.debug('Decoding from base64');
        const decoded = Buffer.from(input.encoded, 'base64').toString('utf-8');
        return { decoded, length: decoded.length };
      }
    },

    {
      name: 'vladks/hash-text',
      description: 'Generate hash of text (sha256)',
      inputSchema: {
        type: 'object',
        properties: {
          text: { type: 'string' },
          algorithm: {
            type: 'string',
            enum: ['sha256', 'md5', 'sha1'],
            default: 'sha256'
          }
        },
        required: ['text']
      },
      handler: async (input: any) => {
        const crypto = await import('crypto');
        const hash = crypto.createHash(input.algorithm || 'sha256');
        hash.update(input.text);
        const result = hash.digest('hex');

        logger.debug('Generated hash', {
          algorithm: input.algorithm || 'sha256',
          length: result.length
        });

        return {
          hash: result,
          algorithm: input.algorithm || 'sha256'
        };
      }
    }
  ];
}
```

**Registration**:

```typescript
// In src/mcp/server.ts, add to registerBuiltInTools()
import { createUtilityTools } from '../../vladks/mcp-tools/utility-tools.js';

// After existing tool registration
const utilityTools = createUtilityTools(this.logger);
for (const tool of utilityTools) {
  this.registerTool(tool);
}
this.logger.info('Registered vladks utility tools', { count: utilityTools.length });
```

### Pattern 2: Tools with Context Injection

**Best For**: Tools needing access to orchestrator, agents, or other services

**File**: `vladks/mcp-tools/enhanced-agent-tools.ts`

```typescript
import type { MCPTool, MCPContext } from '../../src/utils/types.js';
import type { ILogger } from '../../src/core/logger.js';

// Define custom context interface
export interface VladksToolContext extends MCPContext {
  orchestrator?: any;
  customService?: any;
}

export function createEnhancedAgentTools(logger: ILogger): MCPTool[] {
  return [
    {
      name: 'vladks/agent-health',
      description: 'Get detailed health status of all agents',
      inputSchema: {
        type: 'object',
        properties: {
          includeMetrics: { type: 'boolean', default: true }
        }
      },
      handler: async (input: any, context?: VladksToolContext) => {
        if (!context?.orchestrator) {
          throw new Error('Orchestrator not available');
        }

        logger.debug('Fetching agent health');

        // Access orchestrator methods
        const agents = await context.orchestrator.listAgents();
        const health = agents.map((agent: any) => ({
          id: agent.id,
          name: agent.name,
          type: agent.type,
          status: agent.status,
          uptime: Date.now() - agent.startedAt,
          tasks: {
            active: agent.activeTasks,
            completed: agent.completedTasks,
            failed: agent.failedTasks
          }
        }));

        return {
          timestamp: new Date().toISOString(),
          totalAgents: health.length,
          healthy: health.filter((a: any) => a.status === 'active').length,
          agents: input.includeMetrics ? health : health.map((a: any) => ({
            id: a.id,
            name: a.name,
            status: a.status
          }))
        };
      }
    },

    {
      name: 'vladks/bulk-spawn',
      description: 'Spawn multiple agents at once',
      inputSchema: {
        type: 'object',
        properties: {
          agents: {
            type: 'array',
            items: {
              type: 'object',
              properties: {
                type: { type: 'string' },
                name: { type: 'string' }
              },
              required: ['type', 'name']
            }
          }
        },
        required: ['agents']
      },
      handler: async (input: any, context?: VladksToolContext) => {
        if (!context?.orchestrator) {
          throw new Error('Orchestrator not available');
        }

        logger.info('Bulk spawning agents', { count: input.agents.length });

        const results = await Promise.allSettled(
          input.agents.map((agent: any) =>
            context.orchestrator.spawnAgent({
              id: `agent_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
              name: agent.name,
              type: agent.type,
              capabilities: [],
              maxConcurrentTasks: 3,
              priority: 5
            })
          )
        );

        const spawned = results.filter(r => r.status === 'fulfilled').length;
        const failed = results.filter(r => r.status === 'rejected').length;

        return {
          total: input.agents.length,
          spawned,
          failed,
          results: results.map((r, i) => ({
            name: input.agents[i].name,
            type: input.agents[i].type,
            success: r.status === 'fulfilled',
            sessionId: r.status === 'fulfilled' ? r.value : undefined,
            error: r.status === 'rejected' ? r.reason?.message : undefined
          }))
        };
      }
    }
  ];
}
```

**Registration with Context Injection**:

```typescript
// In src/mcp/server.ts, add to registerBuiltInTools()
import { createEnhancedAgentTools, VladksToolContext } from '../../vladks/mcp-tools/enhanced-agent-tools.js';

if (this.orchestrator) {
  const enhancedTools = createEnhancedAgentTools(this.logger);

  for (const tool of enhancedTools) {
    // Wrap handler to inject vladks context
    const originalHandler = tool.handler;
    tool.handler = async (input: unknown, context?: MCPContext) => {
      const vladksContext: VladksToolContext = {
        ...context,
        orchestrator: this.orchestrator,
        customService: myCustomService, // Add any custom services
      };

      return await originalHandler(input, vladksContext);
    };

    this.registerTool(tool);
  }

  this.logger.info('Registered vladks enhanced tools', { count: enhancedTools.length });
}
```

### Pattern 3: Tools with External Services

**Best For**: File system operations, database access, API calls

**File**: `vladks/mcp-tools/file-tools.ts`

```typescript
import type { MCPTool } from '../../src/utils/types.js';
import type { ILogger } from '../../src/core/logger.js';
import { promises as fs } from 'fs';
import { join, resolve } from 'path';

export function createFileTools(logger: ILogger, baseDir: string): MCPTool[] {
  return [
    {
      name: 'vladks/read-json',
      description: 'Read and parse JSON file from project',
      inputSchema: {
        type: 'object',
        properties: {
          path: { type: 'string', description: 'Relative path to JSON file' }
        },
        required: ['path']
      },
      handler: async (input: any) => {
        const fullPath = resolve(join(baseDir, input.path));

        // Security: Ensure path is within baseDir
        if (!fullPath.startsWith(resolve(baseDir))) {
          throw new Error('Access denied: Path outside project directory');
        }

        logger.debug('Reading JSON file', { path: fullPath });

        try {
          const content = await fs.readFile(fullPath, 'utf-8');
          const data = JSON.parse(content);

          return {
            success: true,
            path: input.path,
            data
          };
        } catch (error: any) {
          logger.error('Failed to read JSON file', { path: fullPath, error });
          throw new Error(`Failed to read JSON: ${error.message}`);
        }
      }
    },

    {
      name: 'vladks/write-json',
      description: 'Write data to JSON file',
      inputSchema: {
        type: 'object',
        properties: {
          path: { type: 'string', description: 'Relative path to JSON file' },
          data: { type: 'object', description: 'Data to write' },
          pretty: { type: 'boolean', default: true }
        },
        required: ['path', 'data']
      },
      handler: async (input: any) => {
        const fullPath = resolve(join(baseDir, input.path));

        // Security check
        if (!fullPath.startsWith(resolve(baseDir))) {
          throw new Error('Access denied: Path outside project directory');
        }

        logger.debug('Writing JSON file', { path: fullPath });

        try {
          const content = input.pretty
            ? JSON.stringify(input.data, null, 2)
            : JSON.stringify(input.data);

          await fs.writeFile(fullPath, content, 'utf-8');

          return {
            success: true,
            path: input.path,
            bytes: content.length
          };
        } catch (error: any) {
          logger.error('Failed to write JSON file', { path: fullPath, error });
          throw new Error(`Failed to write JSON: ${error.message}`);
        }
      }
    },

    {
      name: 'vladks/list-directory',
      description: 'List contents of directory',
      inputSchema: {
        type: 'object',
        properties: {
          path: { type: 'string', default: '.' },
          recursive: { type: 'boolean', default: false }
        }
      },
      handler: async (input: any) => {
        const fullPath = resolve(join(baseDir, input.path));

        if (!fullPath.startsWith(resolve(baseDir))) {
          throw new Error('Access denied: Path outside project directory');
        }

        logger.debug('Listing directory', { path: fullPath, recursive: input.recursive });

        async function listDir(dir: string, prefix = ''): Promise<any[]> {
          const entries = await fs.readdir(dir, { withFileTypes: true });
          const items = [];

          for (const entry of entries) {
            const fullEntryPath = join(dir, entry.name);
            const relativePath = join(prefix, entry.name);

            const stat = await fs.stat(fullEntryPath);

            items.push({
              name: entry.name,
              path: relativePath,
              type: entry.isDirectory() ? 'directory' : 'file',
              size: stat.size,
              modified: stat.mtime.toISOString()
            });

            if (input.recursive && entry.isDirectory()) {
              const subItems = await listDir(fullEntryPath, relativePath);
              items.push(...subItems);
            }
          }

          return items;
        }

        try {
          const items = await listDir(fullPath, input.path);

          return {
            success: true,
            path: input.path,
            count: items.length,
            items
          };
        } catch (error: any) {
          logger.error('Failed to list directory', { path: fullPath, error });
          throw new Error(`Failed to list directory: ${error.message}`);
        }
      }
    }
  ];
}
```

**Registration**:

```typescript
// In src/mcp/server.ts
import { createFileTools } from '../../vladks/mcp-tools/file-tools.js';

// Register with base directory
const fileTools = createFileTools(this.logger, process.cwd());
for (const tool of fileTools) {
  this.registerTool(tool);
}
this.logger.info('Registered vladks file tools', { count: fileTools.length });
```

---

## Creating New MCP Servers

### When to Create a New Server

Create a separate MCP server when:
- Tools are completely independent from claude-flow
- Different authentication/authorization needed
- Separate deployment/versioning required
- Integration with external systems (databases, APIs)

### Standalone MCP Server Template

**File**: `vladks/mcp-servers/my-server.ts`

```typescript
#!/usr/bin/env node

import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import type {
  Tool,
  CallToolRequest,
  CallToolResult,
  ListToolsResult
} from '@modelcontextprotocol/sdk/types.js';

// Define tools
const tools: Tool[] = [
  {
    name: 'vladks/example',
    description: 'Example tool from vladks MCP server',
    inputSchema: {
      type: 'object',
      properties: {
        message: { type: 'string' }
      },
      required: ['message']
    }
  }
];

// Tool handlers
const toolHandlers: Record<string, (args: any) => Promise<any>> = {
  'vladks/example': async (args: any) => {
    return {
      message: `Received: ${args.message}`,
      timestamp: new Date().toISOString()
    };
  }
};

// Create server
const server = new Server();

// Handle tool listing
server.setRequestHandler<ListToolsResult>('tools/list', async () => {
  return { tools };
});

// Handle tool calls
server.setRequestHandler<CallToolResult, CallToolRequest>('tools/call', async (request) => {
  const { name, arguments: args } = request.params;

  const handler = toolHandlers[name];
  if (!handler) {
    throw new Error(`Unknown tool: ${name}`);
  }

  try {
    const result = await handler(args || {});
    return {
      content: [{
        type: 'text',
        text: JSON.stringify(result, null, 2)
      }]
    };
  } catch (error: any) {
    return {
      content: [{
        type: 'text',
        text: `Error: ${error.message}`
      }],
      isError: true
    };
  }
});

// Start server
async function main() {
  const transport = new StdioServerTransport();
  await server.connect(transport);
  console.error('Vladks MCP Server running on stdio');
}

main().catch((error) => {
  console.error('Fatal error:', error);
  process.exit(1);
});
```

### Package Configuration

**File**: `vladks/mcp-servers/package.json`

```json
{
  "name": "@vladks/mcp-server",
  "version": "1.0.0",
  "type": "module",
  "bin": {
    "vladks-mcp": "./dist/my-server.js"
  },
  "scripts": {
    "build": "tsc",
    "start": "node dist/my-server.js"
  },
  "dependencies": {
    "@modelcontextprotocol/sdk": "^1.0.4"
  },
  "devDependencies": {
    "typescript": "^5.9.2"
  }
}
```

### MCP Configuration

**File**: `.claude/mcp.json`

```json
{
  "mcpServers": {
    "claude-flow": {
      "command": "npx",
      "args": ["claude-flow@alpha", "mcp", "start"]
    },
    "vladks-custom": {
      "command": "node",
      "args": ["vladks/mcp-servers/dist/my-server.js"]
    }
  }
}
```

---

## Tool Definition Best Practices

### 1. Naming Conventions

**Format**: `namespace/action-target`

```typescript
// ✅ GOOD
'vladks/encode-base64'
'vladks/agent-health'
'vladks/read-json'
'vladks/bulk-spawn'

// ❌ BAD
'encode'              // Missing namespace
'vladks_encode'       // Wrong separator
'vladks/encodeBase64' // camelCase instead of kebab-case
```

**Namespace Guidelines**:
- Use fork name for custom tools: `vladks/`
- Use feature name for grouped tools: `git-tools/`, `docker-tools/`
- Avoid generic namespaces: `tools/`, `utils/`

### 2. Input Schema Design

**Be Explicit and Descriptive**:

```typescript
// ✅ GOOD
inputSchema: {
  type: 'object',
  properties: {
    path: {
      type: 'string',
      description: 'Relative path to file (must be within project directory)'
    },
    format: {
      type: 'string',
      enum: ['json', 'yaml', 'toml'],
      default: 'json',
      description: 'Output format for data serialization'
    },
    timeout: {
      type: 'number',
      minimum: 0,
      maximum: 60000,
      default: 5000,
      description: 'Operation timeout in milliseconds'
    }
  },
  required: ['path']
}

// ❌ BAD
inputSchema: {
  type: 'object',
  properties: {
    p: { type: 'string' },          // Unclear name
    f: { type: 'string' },           // No description
    t: { type: 'number' }            // No bounds
  }
}
```

**Use Enums for Fixed Values**:

```typescript
properties: {
  level: {
    type: 'string',
    enum: ['debug', 'info', 'warn', 'error'],
    default: 'info'
  }
}
```

**Validate Complex Types**:

```typescript
properties: {
  config: {
    type: 'object',
    properties: {
      enabled: { type: 'boolean' },
      options: {
        type: 'array',
        items: { type: 'string' }
      }
    },
    required: ['enabled']
  }
}
```

### 3. Error Handling

**Throw Descriptive Errors**:

```typescript
handler: async (input: any) => {
  // Validate business logic
  if (input.count > 100) {
    throw new Error('Count must be <= 100 (limit to prevent resource exhaustion)');
  }

  // Handle external errors
  try {
    const result = await externalService.call();
    return result;
  } catch (error: any) {
    // Add context to error
    throw new Error(`External service failed: ${error.message}`);
  }
}
```

**Return Error Details When Appropriate**:

```typescript
handler: async (input: any) => {
  const results = await Promise.allSettled(input.items.map(processItem));

  const successful = results.filter(r => r.status === 'fulfilled');
  const failed = results.filter(r => r.status === 'rejected');

  return {
    total: input.items.length,
    successful: successful.length,
    failed: failed.length,
    errors: failed.map((r: any) => ({
      item: input.items[results.indexOf(r)],
      error: r.reason?.message
    }))
  };
}
```

### 4. Logging

**Use Structured Logging**:

```typescript
handler: async (input: any, context?: MCPContext) => {
  logger.info('Starting operation', {
    tool: 'vladks/my-tool',
    sessionId: context?.sessionId,
    inputSize: JSON.stringify(input).length
  });

  try {
    const result = await doWork(input);

    logger.debug('Operation completed', {
      tool: 'vladks/my-tool',
      resultSize: JSON.stringify(result).length,
      duration: performance.now()
    });

    return result;
  } catch (error: any) {
    logger.error('Operation failed', {
      tool: 'vladks/my-tool',
      error: error.message,
      stack: error.stack
    });
    throw error;
  }
}
```

### 5. Performance Considerations

**Add Timeouts for Long Operations**:

```typescript
handler: async (input: any) => {
  const timeout = input.timeout || 5000;

  const promise = longRunningOperation();
  const timeoutPromise = new Promise((_, reject) =>
    setTimeout(() => reject(new Error('Operation timeout')), timeout)
  );

  return await Promise.race([promise, timeoutPromise]);
}
```

**Use Caching When Appropriate**:

```typescript
const cache = new Map<string, { data: any; expires: number }>();

handler: async (input: any) => {
  const cacheKey = JSON.stringify(input);
  const cached = cache.get(cacheKey);

  if (cached && cached.expires > Date.now()) {
    logger.debug('Cache hit', { key: cacheKey });
    return cached.data;
  }

  const data = await fetchData(input);

  cache.set(cacheKey, {
    data,
    expires: Date.now() + 60000 // 1 minute TTL
  });

  return data;
}
```

**Implement Pagination for Large Results**:

```typescript
inputSchema: {
  type: 'object',
  properties: {
    page: { type: 'number', minimum: 1, default: 1 },
    pageSize: { type: 'number', minimum: 1, maximum: 100, default: 20 }
  }
},
handler: async (input: any) => {
  const { page = 1, pageSize = 20 } = input;
  const offset = (page - 1) * pageSize;

  const total = await getTotalCount();
  const items = await getItems(offset, pageSize);

  return {
    page,
    pageSize,
    total,
    totalPages: Math.ceil(total / pageSize),
    hasMore: offset + pageSize < total,
    items
  };
}
```

---

## Testing and Validation

### Unit Testing Tools

**File**: `vladks/mcp-tools/__tests__/my-tools.test.ts`

```typescript
import { describe, it, expect, beforeEach } from '@jest/globals';
import { createMyTools } from '../my-tools';
import type { ILogger } from '../../../src/core/logger.js';

// Mock logger
const mockLogger: ILogger = {
  debug: jest.fn(),
  info: jest.fn(),
  warn: jest.fn(),
  error: jest.fn(),
  // ... other logger methods
};

describe('Vladks Custom Tools', () => {
  let tools: any[];

  beforeEach(() => {
    tools = createMyTools(mockLogger);
    jest.clearAllMocks();
  });

  describe('vladks/encode-base64', () => {
    it('should encode text to base64', async () => {
      const tool = tools.find(t => t.name === 'vladks/encode-base64');
      expect(tool).toBeDefined();

      const result = await tool.handler({ text: 'Hello, World!' });

      expect(result.encoded).toBe('SGVsbG8sIFdvcmxkIQ==');
      expect(result.length).toBe(20);
    });

    it('should handle empty string', async () => {
      const tool = tools.find(t => t.name === 'vladks/encode-base64');
      const result = await tool.handler({ text: '' });

      expect(result.encoded).toBe('');
      expect(result.length).toBe(0);
    });

    it('should log debug message', async () => {
      const tool = tools.find(t => t.name === 'vladks/encode-base64');
      await tool.handler({ text: 'test' });

      expect(mockLogger.debug).toHaveBeenCalledWith(
        'Encoding to base64',
        { length: 4 }
      );
    });
  });

  describe('vladks/decode-base64', () => {
    it('should decode base64 to text', async () => {
      const tool = tools.find(t => t.name === 'vladks/decode-base64');
      const result = await tool.handler({ encoded: 'SGVsbG8sIFdvcmxkIQ==' });

      expect(result.decoded).toBe('Hello, World!');
    });

    it('should throw on invalid base64', async () => {
      const tool = tools.find(t => t.name === 'vladks/decode-base64');

      await expect(
        tool.handler({ encoded: 'invalid!!!' })
      ).rejects.toThrow();
    });
  });
});
```

### Integration Testing

**File**: `vladks/mcp-tools/__tests__/integration.test.ts`

```typescript
import { MCPServer } from '../../../src/mcp/server';
import { createMyTools } from '../my-tools';

describe('MCP Server Integration', () => {
  let server: MCPServer;

  beforeEach(async () => {
    // Create test server
    server = new MCPServer(
      { transport: 'stdio' },
      mockEventBus,
      mockLogger
    );

    // Register tools
    const tools = createMyTools(mockLogger);
    for (const tool of tools) {
      server.registerTool(tool);
    }

    await server.start();
  });

  afterEach(async () => {
    await server.stop();
  });

  it('should list registered tools', async () => {
    const tools = (server as any).toolRegistry.listTools();

    expect(tools.some(t => t.name === 'vladks/encode-base64')).toBe(true);
    expect(tools.some(t => t.name === 'vladks/decode-base64')).toBe(true);
  });

  it('should execute tool successfully', async () => {
    const result = await (server as any).toolRegistry.executeTool(
      'vladks/encode-base64',
      { text: 'test' }
    );

    expect(result.encoded).toBe('dGVzdA==');
  });

  it('should track metrics', async () => {
    await (server as any).toolRegistry.executeTool(
      'vladks/encode-base64',
      { text: 'test' }
    );

    const metrics = (server as any).toolRegistry.getToolMetrics('vladks/encode-base64');

    expect(metrics.totalInvocations).toBe(1);
    expect(metrics.successfulInvocations).toBe(1);
    expect(metrics.failedInvocations).toBe(0);
  });
});
```

### Manual Testing with CLI

**Test Tool Listing**:

```bash
# Start server in one terminal
npx claude-flow@alpha mcp start

# In another terminal, test tools/list
echo '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' | \
  npx claude-flow@alpha mcp start

# Should see vladks tools in output
```

**Test Tool Execution**:

```bash
# Test encode tool
echo '{"jsonrpc":"2.0","id":1,"method":"vladks/encode-base64","params":{"text":"Hello"}}' | \
  npx claude-flow@alpha mcp start

# Expected output:
# {"jsonrpc":"2.0","id":1,"result":{"encoded":"SGVsbG8=","length":8}}
```

**Test Error Handling**:

```bash
# Test with missing required parameter
echo '{"jsonrpc":"2.0","id":1,"method":"vladks/encode-base64","params":{}}' | \
  npx claude-flow@alpha mcp start

# Should see error about missing 'text' parameter
```

### Validation Checklist

Before deploying tools:

- [ ] Tool name follows `namespace/action-target` format
- [ ] Description is clear and concise
- [ ] Input schema has descriptions for all properties
- [ ] Required parameters are marked in `required` array
- [ ] Enums used for fixed value sets
- [ ] Errors are descriptive and actionable
- [ ] Logging includes structured context
- [ ] Unit tests cover success and error cases
- [ ] Integration tests verify registration and execution
- [ ] Manual CLI tests pass
- [ ] Performance acceptable for expected usage
- [ ] Security considerations addressed (path traversal, injection, etc.)

---

## Common Patterns

### Pattern 1: Batch Operations

```typescript
{
  name: 'vladks/batch-process',
  description: 'Process multiple items in batch',
  inputSchema: {
    type: 'object',
    properties: {
      items: {
        type: 'array',
        items: { type: 'object' }
      },
      continueOnError: { type: 'boolean', default: true }
    },
    required: ['items']
  },
  handler: async (input: any) => {
    const results = input.continueOnError
      ? await Promise.allSettled(input.items.map(processItem))
      : await Promise.all(input.items.map(processItem));

    return {
      total: input.items.length,
      successful: results.filter(r => r.status === 'fulfilled').length,
      failed: results.filter(r => r.status === 'rejected').length,
      results: results.map((r, i) => ({
        index: i,
        success: r.status === 'fulfilled',
        result: r.status === 'fulfilled' ? r.value : undefined,
        error: r.status === 'rejected' ? r.reason?.message : undefined
      }))
    };
  }
}
```

### Pattern 2: Progress Reporting

```typescript
{
  name: 'vladks/long-operation',
  description: 'Long-running operation with progress',
  inputSchema: {
    type: 'object',
    properties: {
      items: { type: 'array', items: { type: 'string' } }
    },
    required: ['items']
  },
  handler: async (input: any, context?: MCPContext) => {
    const progressToken = context?.progressToken;
    const total = input.items.length;

    const results = [];

    for (let i = 0; i < total; i++) {
      const result = await processItem(input.items[i]);
      results.push(result);

      // Report progress if token provided
      if (progressToken && context?.reportProgress) {
        context.reportProgress(progressToken, {
          current: i + 1,
          total,
          percentage: ((i + 1) / total) * 100
        });
      }
    }

    return { results, total };
  }
}
```

### Pattern 3: Resource Cleanup

```typescript
{
  name: 'vladks/with-cleanup',
  description: 'Operation with automatic resource cleanup',
  handler: async (input: any) => {
    const resources = [];

    try {
      // Acquire resources
      const resource1 = await acquireResource1();
      resources.push({ resource: resource1, cleanup: () => release1(resource1) });

      const resource2 = await acquireResource2();
      resources.push({ resource: resource2, cleanup: () => release2(resource2) });

      // Do work
      const result = await doWork(resource1, resource2);

      return result;
    } finally {
      // Always cleanup
      for (const { cleanup } of resources.reverse()) {
        try {
          await cleanup();
        } catch (error) {
          logger.error('Cleanup failed', error);
        }
      }
    }
  }
}
```

### Pattern 4: Conditional Tool Availability

```typescript
export function createConditionalTools(logger: ILogger): MCPTool[] {
  const tools: MCPTool[] = [];

  // Always available
  tools.push({
    name: 'vladks/basic-tool',
    // ... basic tool definition
  });

  // Only if feature flag enabled
  if (process.env.ENABLE_EXPERIMENTAL === 'true') {
    tools.push({
      name: 'vladks/experimental-tool',
      // ... experimental tool definition
    });
  }

  // Only if dependency available
  try {
    require('optional-dependency');
    tools.push({
      name: 'vladks/enhanced-tool',
      // ... tool using optional dependency
    });
  } catch {
    logger.warn('Optional dependency not available, skipping enhanced tool');
  }

  return tools;
}
```

### Pattern 5: Tool Composition

```typescript
// Base tool
function createBaseTool(): MCPTool {
  return {
    name: 'vladks/base',
    description: 'Base operation',
    inputSchema: { /* ... */ },
    handler: async (input: any) => {
      return baseOperation(input);
    }
  };
}

// Enhanced tool that uses base
function createEnhancedTool(baseTool: MCPTool): MCPTool {
  return {
    name: 'vladks/enhanced',
    description: 'Enhanced operation using base',
    inputSchema: { /* ... */ },
    handler: async (input: any) => {
      // Call base tool
      const baseResult = await baseTool.handler(input);

      // Add enhancements
      const enhanced = enhanceResult(baseResult);

      return enhanced;
    }
  };
}

export function createComposedTools(): MCPTool[] {
  const baseTool = createBaseTool();
  const enhancedTool = createEnhancedTool(baseTool);

  return [baseTool, enhancedTool];
}
```

---

## Troubleshooting

### Issue 1: Tool Not Listed

**Symptom**: Tool doesn't appear in `tools/list` output

**Causes**:
1. Tool not registered in `registerBuiltInTools()`
2. Registration code not reached (conditional failed)
3. Tool name validation failed

**Solution**:

```typescript
// Add debug logging
this.logger.debug('Registering vladks tools');
const myTools = createMyTools(this.logger);
this.logger.debug('Created tools', { count: myTools.length, names: myTools.map(t => t.name) });

for (const tool of myTools) {
  try {
    this.registerTool(tool);
    this.logger.debug('Tool registered', { name: tool.name });
  } catch (error) {
    this.logger.error('Failed to register tool', { name: tool.name, error });
  }
}
```

### Issue 2: Validation Errors

**Symptom**: `Missing required property` or `Invalid type` errors

**Causes**:
1. Schema doesn't match input
2. Required parameters not provided
3. Type mismatch

**Solution**:

```typescript
// Add validation logging in handler
handler: async (input: any) => {
  logger.debug('Tool input', {
    tool: 'vladks/my-tool',
    input: JSON.stringify(input),
    keys: Object.keys(input),
    types: Object.fromEntries(
      Object.entries(input).map(([k, v]) => [k, typeof v])
    )
  });

  // ... handler logic
}
```

### Issue 3: Context Not Available

**Symptom**: `orchestrator not available` or similar errors

**Causes**:
1. Context not injected during registration
2. Required service not initialized
3. Wrong context type

**Solution**:

```typescript
// Check context availability
handler: async (input: any, context?: VladksToolContext) => {
  logger.debug('Context received', {
    hasContext: !!context,
    hasOrchestrator: !!context?.orchestrator,
    contextKeys: context ? Object.keys(context) : []
  });

  if (!context?.orchestrator) {
    throw new Error('Orchestrator not available in context');
  }

  // ... handler logic
}

// Ensure proper injection at registration
const originalHandler = tool.handler;
tool.handler = async (input: unknown, context?: MCPContext) => {
  const vladksContext: VladksToolContext = {
    ...context,
    orchestrator: this.orchestrator,  // Verify this.orchestrator exists
  };

  logger.debug('Injecting context', {
    hasOrchestrator: !!this.orchestrator
  });

  return await originalHandler(input, vladksContext);
};
```

### Issue 4: Performance Issues

**Symptom**: Tools taking too long to execute

**Causes**:
1. No timeout implemented
2. Synchronous blocking operations
3. Large data processing without streaming

**Solution**:

```typescript
// Add timeout wrapper
async function withTimeout<T>(promise: Promise<T>, ms: number): Promise<T> {
  const timeout = new Promise<never>((_, reject) =>
    setTimeout(() => reject(new Error('Operation timeout')), ms)
  );

  return Promise.race([promise, timeout]);
}

handler: async (input: any) => {
  const startTime = Date.now();
  logger.info('Starting operation');

  try {
    const result = await withTimeout(
      longOperation(input),
      input.timeout || 30000
    );

    logger.info('Operation completed', {
      duration: Date.now() - startTime
    });

    return result;
  } catch (error: any) {
    logger.error('Operation failed', {
      duration: Date.now() - startTime,
      error: error.message
    });
    throw error;
  }
}
```

### Issue 5: Memory Leaks

**Symptom**: Memory usage grows over time

**Causes**:
1. Caches not cleared
2. Event listeners not removed
3. Large objects retained

**Solution**:

```typescript
// Implement cache with TTL and size limit
class LRUCache<K, V> {
  private cache = new Map<K, { value: V; expires: number }>();
  private maxSize = 100;

  set(key: K, value: V, ttl: number = 60000) {
    // Remove expired entries
    this.cleanup();

    // Enforce size limit
    if (this.cache.size >= this.maxSize) {
      const firstKey = this.cache.keys().next().value;
      this.cache.delete(firstKey);
    }

    this.cache.set(key, {
      value,
      expires: Date.now() + ttl
    });
  }

  get(key: K): V | undefined {
    const entry = this.cache.get(key);
    if (!entry) return undefined;

    if (entry.expires < Date.now()) {
      this.cache.delete(key);
      return undefined;
    }

    return entry.value;
  }

  cleanup() {
    const now = Date.now();
    for (const [key, entry] of this.cache.entries()) {
      if (entry.expires < now) {
        this.cache.delete(key);
      }
    }
  }
}

const cache = new LRUCache();

// Use in handler
handler: async (input: any) => {
  const cached = cache.get(cacheKey);
  if (cached) return cached;

  const result = await fetchData(input);
  cache.set(cacheKey, result, 60000);

  return result;
}
```

---

## Summary

**Key Takeaways**:

1. **Adding Tools**: Create tool files in `vladks/mcp-tools/`, register in `server.ts`
2. **Tool Structure**: Use MCPTool interface with name, description, inputSchema, handler
3. **Context Injection**: Wrap handlers to inject services when needed
4. **Best Practices**: Clear naming, descriptive schemas, error handling, logging
5. **Testing**: Unit tests for tools, integration tests for registration
6. **Common Patterns**: Batch operations, progress reporting, resource cleanup

**Next Steps**:
1. Create your first tool using the Quick Start template
2. Test with CLI before integration testing
3. Add unit tests for your tools
4. See `mcp-tool-template.ts` for complete working example

---

**Related Documents**:
- `mcp-tools-architecture.md` - Complete architecture reference
- `mcp-tool-template.ts` - Working code template
- `vladks-enhancements.md` - Fork modification tracking
