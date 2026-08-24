/**
 * MCP Tool Template - Complete Working Example
 *
 * This file demonstrates all patterns for creating MCP tools in claude-flow.
 * Copy and modify as needed for your custom tools.
 *
 * Research Date: 2025-10-09
 * Project: claude-flow (vladks fork)
 * Investigation: 03-build-packaging (Area 4: MCP Tools Extension)
 */

import type { MCPTool, MCPContext } from '../../src/utils/types.js';
import type { ILogger } from '../../src/core/logger.js';

// ============================================================================
// CONTEXT INTERFACES
// ============================================================================

/**
 * Extended context for tools that need orchestrator access
 */
export interface ExtendedToolContext extends MCPContext {
  orchestrator?: any;
  customService?: any;
}

// ============================================================================
// PATTERN 1: SIMPLE UTILITY TOOL (No Dependencies)
// ============================================================================

export function createSimpleUtilityTool(logger: ILogger): MCPTool {
  return {
    // Name format: namespace/action-target
    name: 'vladks/timestamp',

    // Clear, concise description
    description: 'Generate current timestamp in various formats',

    // JSON Schema for input validation
    inputSchema: {
      type: 'object',
      properties: {
        format: {
          type: 'string',
          enum: ['iso', 'unix', 'human'],
          default: 'iso',
          description: 'Output format for timestamp'
        },
        timezone: {
          type: 'string',
          default: 'UTC',
          description: 'Timezone for formatting (e.g., America/New_York)'
        }
      }
    },

    // Handler implementation
    handler: async (input: any) => {
      // Log operation start
      logger.debug('Generating timestamp', { format: input.format });

      const now = new Date();
      let result: string;

      switch (input.format || 'iso') {
        case 'iso':
          result = now.toISOString();
          break;
        case 'unix':
          result = String(Math.floor(now.getTime() / 1000));
          break;
        case 'human':
          result = now.toLocaleString('en-US', {
            timeZone: input.timezone || 'UTC',
            weekday: 'long',
            year: 'numeric',
            month: 'long',
            day: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
            second: '2-digit',
            timeZoneName: 'short'
          });
          break;
        default:
          throw new Error(`Unknown format: ${input.format}`);
      }

      // Log success
      logger.debug('Timestamp generated', { format: input.format, result });

      return {
        timestamp: result,
        format: input.format || 'iso',
        timezone: input.timezone || 'UTC'
      };
    }
  };
}

// ============================================================================
// PATTERN 2: TOOL WITH VALIDATION AND ERROR HANDLING
// ============================================================================

export function createValidatedTool(logger: ILogger): MCPTool {
  return {
    name: 'vladks/calculate',
    description: 'Perform mathematical calculations with validation',
    inputSchema: {
      type: 'object',
      properties: {
        operation: {
          type: 'string',
          enum: ['add', 'subtract', 'multiply', 'divide', 'power', 'modulo'],
          description: 'Mathematical operation to perform'
        },
        a: {
          type: 'number',
          description: 'First operand'
        },
        b: {
          type: 'number',
          description: 'Second operand'
        }
      },
      required: ['operation', 'a', 'b']
    },
    handler: async (input: any) => {
      logger.info('Calculating', {
        operation: input.operation,
        a: input.a,
        b: input.b
      });

      // Validate inputs
      if (typeof input.a !== 'number' || isNaN(input.a)) {
        throw new Error('Parameter "a" must be a valid number');
      }
      if (typeof input.b !== 'number' || isNaN(input.b)) {
        throw new Error('Parameter "b" must be a valid number');
      }

      // Validate special cases
      if (input.operation === 'divide' && input.b === 0) {
        throw new Error('Cannot divide by zero');
      }
      if (input.operation === 'modulo' && input.b === 0) {
        throw new Error('Cannot calculate modulo with divisor zero');
      }

      // Perform calculation
      let result: number;

      try {
        switch (input.operation) {
          case 'add':
            result = input.a + input.b;
            break;
          case 'subtract':
            result = input.a - input.b;
            break;
          case 'multiply':
            result = input.a * input.b;
            break;
          case 'divide':
            result = input.a / input.b;
            break;
          case 'power':
            result = Math.pow(input.a, input.b);
            break;
          case 'modulo':
            result = input.a % input.b;
            break;
          default:
            throw new Error(`Unknown operation: ${input.operation}`);
        }

        // Check for invalid results
        if (!isFinite(result)) {
          throw new Error('Calculation resulted in infinite or invalid value');
        }

        logger.info('Calculation completed', {
          operation: input.operation,
          result
        });

        return {
          operation: input.operation,
          a: input.a,
          b: input.b,
          result,
          formatted: result.toFixed(2)
        };
      } catch (error: any) {
        logger.error('Calculation failed', {
          operation: input.operation,
          error: error.message
        });
        throw error;
      }
    }
  };
}

// ============================================================================
// PATTERN 3: TOOL WITH CONTEXT INJECTION
// ============================================================================

export function createContextAwareTool(logger: ILogger): MCPTool {
  return {
    name: 'vladks/session-info',
    description: 'Get information about current session and context',
    inputSchema: {
      type: 'object',
      properties: {
        includeDetails: {
          type: 'boolean',
          default: false,
          description: 'Include detailed context information'
        }
      }
    },
    handler: async (input: any, context?: ExtendedToolContext) => {
      logger.debug('Fetching session info', {
        hasContext: !!context,
        sessionId: context?.sessionId
      });

      const info: any = {
        timestamp: new Date().toISOString(),
        hasContext: !!context
      };

      if (context) {
        info.sessionId = context.sessionId;
        info.userId = context.userId;
        info.hasOrchestrator = !!context.orchestrator;
        info.hasCustomService = !!context.customService;

        if (input.includeDetails) {
          info.permissions = context.permissions || [];
          info.contextKeys = Object.keys(context);
        }
      }

      return info;
    }
  };
}

// ============================================================================
// PATTERN 4: TOOL WITH ORCHESTRATOR ACCESS
// ============================================================================

export function createOrchestratorTool(logger: ILogger): MCPTool {
  return {
    name: 'vladks/agent-summary',
    description: 'Get summary of all active agents',
    inputSchema: {
      type: 'object',
      properties: {
        includeStats: {
          type: 'boolean',
          default: true,
          description: 'Include task statistics'
        }
      }
    },
    handler: async (input: any, context?: ExtendedToolContext) => {
      // Verify orchestrator availability
      if (!context?.orchestrator) {
        throw new Error('Orchestrator not available - this tool requires active orchestrator context');
      }

      logger.info('Fetching agent summary', {
        sessionId: context.sessionId,
        includeStats: input.includeStats
      });

      try {
        // Access orchestrator methods
        const agents = await context.orchestrator.listAgents();

        const summary = {
          timestamp: new Date().toISOString(),
          totalAgents: agents.length,
          byType: {} as Record<string, number>,
          byStatus: {} as Record<string, number>,
          agents: agents.map((agent: any) => {
            const agentInfo: any = {
              id: agent.id,
              name: agent.name,
              type: agent.type,
              status: agent.status
            };

            if (input.includeStats) {
              agentInfo.stats = {
                activeTasks: agent.activeTasks || 0,
                completedTasks: agent.completedTasks || 0,
                failedTasks: agent.failedTasks || 0,
                uptime: Date.now() - (agent.startedAt || Date.now())
              };
            }

            return agentInfo;
          })
        };

        // Calculate statistics
        for (const agent of agents) {
          summary.byType[agent.type] = (summary.byType[agent.type] || 0) + 1;
          summary.byStatus[agent.status] = (summary.byStatus[agent.status] || 0) + 1;
        }

        logger.info('Agent summary completed', {
          totalAgents: summary.totalAgents
        });

        return summary;
      } catch (error: any) {
        logger.error('Failed to fetch agent summary', {
          error: error.message,
          stack: error.stack
        });
        throw new Error(`Failed to fetch agent summary: ${error.message}`);
      }
    }
  };
}

// ============================================================================
// PATTERN 5: ASYNC OPERATION WITH TIMEOUT
// ============================================================================

export function createTimedTool(logger: ILogger): MCPTool {
  return {
    name: 'vladks/delayed-operation',
    description: 'Perform operation with configurable delay (for testing timeouts)',
    inputSchema: {
      type: 'object',
      properties: {
        delay: {
          type: 'number',
          minimum: 0,
          maximum: 30000,
          default: 1000,
          description: 'Delay in milliseconds before returning result'
        },
        timeout: {
          type: 'number',
          minimum: 0,
          maximum: 60000,
          default: 5000,
          description: 'Operation timeout in milliseconds'
        },
        shouldFail: {
          type: 'boolean',
          default: false,
          description: 'Simulate operation failure'
        }
      }
    },
    handler: async (input: any) => {
      const delay = input.delay || 1000;
      const timeout = input.timeout || 5000;
      const shouldFail = input.shouldFail || false;

      logger.info('Starting delayed operation', { delay, timeout, shouldFail });

      // Create timeout promise
      const timeoutPromise = new Promise<never>((_, reject) => {
        setTimeout(() => {
          reject(new Error(`Operation timeout after ${timeout}ms`));
        }, timeout);
      });

      // Create operation promise
      const operationPromise = new Promise<any>((resolve, reject) => {
        setTimeout(() => {
          if (shouldFail) {
            reject(new Error('Simulated operation failure'));
          } else {
            resolve({
              success: true,
              delay,
              completedAt: new Date().toISOString()
            });
          }
        }, delay);
      });

      // Race between operation and timeout
      try {
        const result = await Promise.race([operationPromise, timeoutPromise]);
        logger.info('Delayed operation completed', { delay });
        return result;
      } catch (error: any) {
        logger.error('Delayed operation failed', {
          delay,
          timeout,
          error: error.message
        });
        throw error;
      }
    }
  };
}

// ============================================================================
// PATTERN 6: BATCH OPERATION WITH PROGRESS
// ============================================================================

export function createBatchTool(logger: ILogger): MCPTool {
  return {
    name: 'vladks/batch-process',
    description: 'Process multiple items in batch with detailed results',
    inputSchema: {
      type: 'object',
      properties: {
        items: {
          type: 'array',
          items: { type: 'string' },
          description: 'Items to process'
        },
        continueOnError: {
          type: 'boolean',
          default: true,
          description: 'Continue processing remaining items if one fails'
        },
        delay: {
          type: 'number',
          minimum: 0,
          maximum: 5000,
          default: 0,
          description: 'Delay between items (ms) for rate limiting'
        }
      },
      required: ['items']
    },
    handler: async (input: any, context?: MCPContext) => {
      const { items, continueOnError = true, delay = 0 } = input;

      logger.info('Starting batch processing', {
        itemCount: items.length,
        continueOnError,
        delay
      });

      const results: any[] = [];
      let successCount = 0;
      let failureCount = 0;

      // Process items sequentially or in parallel
      const processItem = async (item: string, index: number) => {
        logger.debug('Processing item', { index, item });

        try {
          // Simulate processing
          await new Promise(resolve => setTimeout(resolve, delay));

          // Example processing logic
          const processed = {
            original: item,
            length: item.length,
            uppercase: item.toUpperCase(),
            processedAt: new Date().toISOString()
          };

          return {
            index,
            success: true,
            result: processed
          };
        } catch (error: any) {
          return {
            index,
            success: false,
            error: error.message
          };
        }
      };

      // Process based on continueOnError flag
      if (continueOnError) {
        // Use allSettled to process all items regardless of failures
        const settled = await Promise.allSettled(
          items.map((item: string, index: number) => processItem(item, index))
        );

        for (const result of settled) {
          if (result.status === 'fulfilled') {
            const value = result.value;
            results.push(value);
            if (value.success) successCount++;
            else failureCount++;
          } else {
            results.push({
              success: false,
              error: result.reason?.message || 'Unknown error'
            });
            failureCount++;
          }
        }
      } else {
        // Use all to fail fast on first error
        try {
          const processed = await Promise.all(
            items.map((item: string, index: number) => processItem(item, index))
          );

          results.push(...processed);
          successCount = processed.filter(r => r.success).length;
          failureCount = processed.filter(r => !r.success).length;
        } catch (error: any) {
          logger.error('Batch processing failed', { error: error.message });
          throw new Error(`Batch processing failed: ${error.message}`);
        }
      }

      logger.info('Batch processing completed', {
        total: items.length,
        successful: successCount,
        failed: failureCount
      });

      return {
        total: items.length,
        successful: successCount,
        failed: failureCount,
        successRate: ((successCount / items.length) * 100).toFixed(2) + '%',
        results
      };
    }
  };
}

// ============================================================================
// PATTERN 7: EXTERNAL SERVICE INTEGRATION WITH CACHING
// ============================================================================

// Simple cache implementation
class SimpleCache<K, V> {
  private cache = new Map<K, { value: V; expires: number }>();

  set(key: K, value: V, ttl: number = 60000) {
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

  clear() {
    this.cache.clear();
  }
}

const dataCache = new SimpleCache<string, any>();

export function createCachedTool(logger: ILogger): MCPTool {
  return {
    name: 'vladks/fetch-data',
    description: 'Fetch data with caching support',
    inputSchema: {
      type: 'object',
      properties: {
        query: {
          type: 'string',
          description: 'Query to execute'
        },
        useCache: {
          type: 'boolean',
          default: true,
          description: 'Use cached results if available'
        },
        cacheTtl: {
          type: 'number',
          minimum: 0,
          maximum: 3600000,
          default: 60000,
          description: 'Cache TTL in milliseconds'
        }
      },
      required: ['query']
    },
    handler: async (input: any) => {
      const { query, useCache = true, cacheTtl = 60000 } = input;
      const cacheKey = `data:${query}`;

      // Check cache
      if (useCache) {
        const cached = dataCache.get(cacheKey);
        if (cached) {
          logger.debug('Cache hit', { query });
          return {
            ...cached,
            cached: true,
            cacheHit: true
          };
        }
        logger.debug('Cache miss', { query });
      }

      // Fetch data (simulated)
      logger.info('Fetching data', { query });

      try {
        // Simulate external service call
        await new Promise(resolve => setTimeout(resolve, 100));

        const data = {
          query,
          timestamp: new Date().toISOString(),
          result: `Data for query: ${query}`,
          count: Math.floor(Math.random() * 100)
        };

        // Store in cache
        if (useCache) {
          dataCache.set(cacheKey, data, cacheTtl);
          logger.debug('Data cached', { query, ttl: cacheTtl });
        }

        return {
          ...data,
          cached: false,
          cacheHit: false
        };
      } catch (error: any) {
        logger.error('Failed to fetch data', {
          query,
          error: error.message
        });
        throw new Error(`Failed to fetch data: ${error.message}`);
      }
    }
  };
}

// ============================================================================
// PATTERN 8: TOOL WITH PAGINATED RESULTS
// ============================================================================

export function createPaginatedTool(logger: ILogger): MCPTool {
  return {
    name: 'vladks/list-items',
    description: 'List items with pagination support',
    inputSchema: {
      type: 'object',
      properties: {
        page: {
          type: 'number',
          minimum: 1,
          default: 1,
          description: 'Page number (1-indexed)'
        },
        pageSize: {
          type: 'number',
          minimum: 1,
          maximum: 100,
          default: 20,
          description: 'Number of items per page'
        },
        filter: {
          type: 'string',
          description: 'Optional filter string'
        }
      }
    },
    handler: async (input: any) => {
      const { page = 1, pageSize = 20, filter } = input;

      logger.info('Listing items', { page, pageSize, filter });

      // Simulate data source
      const allItems = Array.from({ length: 234 }, (_, i) => ({
        id: i + 1,
        name: `Item ${i + 1}`,
        status: i % 3 === 0 ? 'active' : 'inactive'
      }));

      // Apply filter if provided
      let filteredItems = allItems;
      if (filter) {
        filteredItems = allItems.filter(item =>
          item.name.toLowerCase().includes(filter.toLowerCase()) ||
          item.status.toLowerCase().includes(filter.toLowerCase())
        );
      }

      // Calculate pagination
      const total = filteredItems.length;
      const totalPages = Math.ceil(total / pageSize);
      const offset = (page - 1) * pageSize;
      const items = filteredItems.slice(offset, offset + pageSize);

      logger.debug('Pagination calculated', {
        total,
        totalPages,
        page,
        pageSize,
        itemsReturned: items.length
      });

      return {
        page,
        pageSize,
        total,
        totalPages,
        hasMore: page < totalPages,
        hasPrevious: page > 1,
        items
      };
    }
  };
}

// ============================================================================
// TOOL COLLECTION FACTORY
// ============================================================================

/**
 * Create all template tools
 * Use this as a reference for creating your own tool collections
 */
export function createTemplateTool(logger: ILogger): MCPTool[] {
  return [
    createSimpleUtilityTool(logger),
    createValidatedTool(logger),
    createContextAwareTool(logger),
    createOrchestratorTool(logger),
    createTimedTool(logger),
    createBatchTool(logger),
    createCachedTool(logger),
    createPaginatedTool(logger)
  ];
}

// ============================================================================
// REGISTRATION EXAMPLE
// ============================================================================

/**
 * Example registration code for src/mcp/server.ts
 *
 * Add this to the registerBuiltInTools() method:
 *
 * ```typescript
 * // Register template tools (vladks)
 * import { createTemplateTools, ExtendedToolContext } from '../../vladks/mcp-tools/template-tools.js';
 *
 * const templateTools = createTemplateTools(this.logger);
 *
 * for (const tool of templateTools) {
 *   // Inject context if needed
 *   if (tool.name.includes('orchestrator') || tool.name.includes('session')) {
 *     const originalHandler = tool.handler;
 *     tool.handler = async (input: unknown, context?: MCPContext) => {
 *       const extendedContext: ExtendedToolContext = {
 *         ...context,
 *         orchestrator: this.orchestrator,
 *         customService: myCustomService,
 *       };
 *       return await originalHandler(input, extendedContext);
 *     };
 *   }
 *
 *   this.registerTool(tool);
 * }
 *
 * this.logger.info('Registered vladks template tools', { count: templateTools.length });
 * ```
 */

// ============================================================================
// USAGE EXAMPLES
// ============================================================================

/**
 * Example tool invocations from Claude Code:
 *
 * 1. Simple utility tool:
 * ```json
 * {
 *   "jsonrpc": "2.0",
 *   "id": 1,
 *   "method": "vladks/timestamp",
 *   "params": {
 *     "format": "human",
 *     "timezone": "America/New_York"
 *   }
 * }
 * ```
 *
 * 2. Validated calculation:
 * ```json
 * {
 *   "jsonrpc": "2.0",
 *   "id": 2,
 *   "method": "vladks/calculate",
 *   "params": {
 *     "operation": "divide",
 *     "a": 100,
 *     "b": 25
 *   }
 * }
 * ```
 *
 * 3. Batch processing:
 * ```json
 * {
 *   "jsonrpc": "2.0",
 *   "id": 3,
 *   "method": "vladks/batch-process",
 *   "params": {
 *     "items": ["item1", "item2", "item3"],
 *     "continueOnError": true,
 *     "delay": 100
 *   }
 * }
 * ```
 *
 * 4. Paginated listing:
 * ```json
 * {
 *   "jsonrpc": "2.0",
 *   "id": 4,
 *   "method": "vladks/list-items",
 *   "params": {
 *     "page": 2,
 *     "pageSize": 50,
 *     "filter": "active"
 *   }
 * }
 * ```
 */

// ============================================================================
// TESTING TEMPLATE
// ============================================================================

/**
 * Example unit test structure:
 *
 * ```typescript
 * import { describe, it, expect, beforeEach } from '@jest/globals';
 * import { createSimpleUtilityTool } from './template-tools';
 *
 * describe('Template Tools', () => {
 *   let mockLogger: ILogger;
 *
 *   beforeEach(() => {
 *     mockLogger = {
 *       debug: jest.fn(),
 *       info: jest.fn(),
 *       warn: jest.fn(),
 *       error: jest.fn(),
 *     };
 *   });
 *
 *   describe('vladks/timestamp', () => {
 *     it('should generate ISO timestamp', async () => {
 *       const tool = createSimpleUtilityTool(mockLogger);
 *       const result = await tool.handler({ format: 'iso' });
 *
 *       expect(result.format).toBe('iso');
 *       expect(result.timestamp).toMatch(/^\d{4}-\d{2}-\d{2}T/);
 *     });
 *
 *     it('should generate unix timestamp', async () => {
 *       const tool = createSimpleUtilityTool(mockLogger);
 *       const result = await tool.handler({ format: 'unix' });
 *
 *       expect(result.format).toBe('unix');
 *       expect(Number(result.timestamp)).toBeGreaterThan(0);
 *     });
 *   });
 * });
 * ```
 */

export default createTemplateTool;
