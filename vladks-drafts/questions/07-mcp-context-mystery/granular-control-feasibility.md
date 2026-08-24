# Granular Tool Control Feasibility Analysis

**Investigation**: 07-mcp-context-mystery
**Date**: 2025-10-08
**Purpose**: Technical analysis of implementing per-tool and per-group control

---

## 🎯 Executive Summary

**Question**: Can we control individual tools or tool groups within MCP servers?

**Answer**:
- **Current State**: NO (only server-level control exists)
- **Feasibility**: YES (technically possible with moderate effort)
- **Recommendation**: Implement tool group control (best ROI)

**Key Finding**: Tool group control provides 70-89% savings with reasonable implementation complexity (~40-60 hours).

---

## 📊 Current Capabilities

### What Works Today (Level 1: Server Control)

**Configuration**:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
}
```

**How it works**:
1. Claude Code reads `settings.json`
2. Spawns MCP server processes for listed servers
3. Each server loads ALL its tools
4. All tools available in context

**Limitation**: All-or-nothing per server

**Savings Potential**: 60% (disable entire servers)

---

## 🔧 Proposed Capabilities

### Level 2: Tool Group Control (RECOMMENDED)

**Configuration Schema**:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"],
      "disabledToolGroups": ["github", "neural", "performance", "daa", "hooks"]
    },
    "ruv-swarm": {
      "toolGroups": ["topology"],
      "disabledToolGroups": ["consensus", "performance"]
    }
  }
}
```

**How it would work**:
1. Claude Code reads both `enabledMcpjsonServers` and `mcpServerConfig`
2. Spawns MCP server with group filter parameters
3. Server loads only specified tool groups
4. Reduced tools in context

**Savings Potential**: 70-89% (selective group loading)

---

### Level 3: Individual Tool Control (FUTURE)

**Configuration Schema**:
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "enabledTools": [
        "swarm_init",
        "agent_spawn",
        "task_orchestrate",
        "memory_usage",
        "memory_persist"
      ],
      "disabledTools": [
        // Everything else disabled
      ]
    }
  }
}
```

**Savings Potential**: 80-90% (maximum precision)

---

## 🏗️ Implementation Analysis

### Option 1: Client-Side Filtering (Claude Code)

**Location**: Claude Code modifies tool loading

**Implementation**:
1. Claude Code reads `mcpServerConfig` from `settings.json`
2. Requests all tools from MCP server
3. Filters tools before loading into context
4. Only filtered tools available to model

**Pros**:
- ✅ No MCP server changes needed
- ✅ Works with existing servers
- ✅ Quick to implement

**Cons**:
- ❌ Server still loads all tools (performance cost)
- ❌ Filtering happens late (after server init)
- ❌ Requires Claude Code source access

**Effort**: 20-30 hours (if we had Claude Code source)
**Feasibility**: LOW (Claude Code is closed source)

---

### Option 2: Server-Side Filtering (MCP Server Modification)

**Location**: Modify claude-flow MCP server

**Implementation**:
1. MCP server reads config from environment or stdin
2. Loads only specified tool groups at startup
3. Returns filtered tool list to Claude Code
4. Smaller footprint from start

**Code Changes Required**:

**File**: `src/mcp/server.ts`
```typescript
// Add configuration interface
interface MCPServerConfig {
  toolGroups?: string[];
  disabledToolGroups?: string[];
  enabledTools?: string[];
  disabledTools?: string[];
}

// Modify tool registration
class MCPServer {
  private config: MCPServerConfig;

  constructor(config?: MCPServerConfig) {
    this.config = config || {};
  }

  async registerTools() {
    const allTools = this.getAllToolDefinitions();

    // Filter by tool groups
    if (this.config.toolGroups) {
      const filtered = allTools.filter(tool => {
        return this.isToolInGroup(tool, this.config.toolGroups!);
      });

      for (const tool of filtered) {
        this.toolRegistry.registerTool(tool);
      }
    } else {
      // Default: load all
      for (const tool of allTools) {
        this.toolRegistry.registerTool(tool);
      }
    }
  }

  private isToolInGroup(tool: Tool, groups: string[]): boolean {
    // Map tools to groups
    const toolGroups = this.getToolGroupMapping();
    return groups.some(group => toolGroups[group]?.includes(tool.name));
  }

  private getToolGroupMapping(): Record<string, string[]> {
    return {
      'core': [
        'swarm_init', 'agent_spawn', 'task_orchestrate',
        'swarm_status', 'agent_list', 'task_status'
      ],
      'memory': [
        'memory_usage', 'memory_persist', 'memory_namespace',
        'memory_export', 'memory_import'
      ],
      'workflows': [
        'workflow_create', 'workflow_execute', 'workflow_status'
      ],
      'github': [
        'github_repo_analyze', 'github_pr_manage', 'github_issue_triage'
      ],
      // ... etc
    };
  }
}
```

**Configuration Passing**:

**Option A**: Environment variables
```bash
CLAUDE_FLOW_TOOL_GROUPS="core,memory,workflows" \
npx claude-flow mcp start
```

**Option B**: Config file
```json
// .claude/claude-flow-config.json
{
  "toolGroups": ["core", "memory", "workflows"]
}
```

**Option C**: Stdin parameter
```bash
echo '{"toolGroups":["core","memory","workflows"]}' | \
npx claude-flow mcp start --config-stdin
```

**Pros**:
- ✅ Server loads only needed tools (performance gain)
- ✅ Clean architecture (server handles own filtering)
- ✅ Works with current Claude Code
- ✅ Can be contributed upstream

**Cons**:
- ❌ Requires forking/modifying claude-flow
- ❌ Need to maintain mapping of tools to groups
- ❌ May break with claude-flow updates

**Effort**: 40-60 hours (includes testing, documentation)
**Feasibility**: HIGH (we have source code)

---

### Option 3: Wrapper MCP Server

**Location**: Create intermediate MCP server

**Implementation**:
1. Create `claude-flow-filtered` wrapper server
2. Wrapper connects to real claude-flow
3. Wrapper filters tools before passing to Claude Code
4. Transparent proxy with filtering

**Architecture**:
```
Claude Code
    ↓ (requests tools)
claude-flow-filtered (wrapper)
    ↓ (requests all tools)
claude-flow (real server)
```

**Code Sketch**:
```typescript
// claude-flow-filtered-server.ts
import { MCPServer } from '@modelcontextprotocol/sdk';

class FilteredMCPServer extends MCPServer {
  constructor(
    private upstreamServer: string,
    private filter: ToolFilter
  ) {
    super();
  }

  async listTools() {
    // Get all tools from upstream
    const allTools = await this.upstream.listTools();

    // Filter based on config
    return this.filter.apply(allTools);
  }
}
```

**Pros**:
- ✅ No modification to claude-flow needed
- ✅ Works with any version of claude-flow
- ✅ Can update independently
- ✅ Easy to test and maintain

**Cons**:
- ❌ Additional complexity (2 servers)
- ❌ Extra process overhead
- ❌ More complex configuration

**Effort**: 60-80 hours (new project)
**Feasibility**: MEDIUM (complex but doable)

---

## 📋 Configuration Schema Design

### Full Schema Proposal

```typescript
interface ClaudeSettings {
  // Level 1: Server control (current)
  enabledMcpjsonServers: string[];

  // Level 2: Tool group control (proposed)
  mcpServerConfig?: {
    [serverName: string]: {
      // Inclusive approach (whitelist)
      toolGroups?: string[];

      // Exclusive approach (blacklist)
      disabledToolGroups?: string[];

      // Level 3: Individual tools (future)
      enabledTools?: string[];
      disabledTools?: string[];

      // Server-specific config
      serverOptions?: Record<string, any>;
    };
  };
}
```

### Example Configurations

**Minimal (core + memory)**:
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory"]
    }
  }
}
```

**Exclude approach (all except GitHub)**:
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "disabledToolGroups": ["github", "neural", "performance"]
    }
  }
}
```

**Mixed approach**:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"],
      "disabledTools": ["workflow_template"]  // Exclude one specific tool
    },
    "ruv-swarm": {
      "disabledToolGroups": ["consensus"]
    }
  }
}
```

---

## 🎯 cf-profile Script Enhancement

### Current cf-profile

**Limitations**:
- Manages server-level only
- No tool group awareness
- Simple file copying

### Enhanced cf-profile (Level 2)

**New Features**:
```bash
# Create profile with tool groups
cf-profile create dev-minimal \
  --server claude-flow \
  --groups core,memory

# Create profile from current active config
cf-profile create my-workflow --from-current

# List available tool groups for a server
cf-profile groups claude-flow

# Show what's enabled in a profile
cf-profile inspect dev-minimal

# Diff two profiles
cf-profile diff dev-minimal dev-standard
```

**Implementation**:
```bash
#!/bin/sh

# ... existing functions ...

cmd_create_with_groups() {
  PROFILE_NAME=$1
  shift

  # Parse --server and --groups
  while [ $# -gt 0 ]; do
    case $1 in
      --server)
        SERVER=$2
        shift 2
        ;;
      --groups)
        GROUPS=$2
        shift 2
        ;;
      *)
        shift
        ;;
    esac
  done

  # Generate config
  cat > "$PROFILE_DIR/$PROFILE_NAME.json" <<EOF
{
  "enabledMcpjsonServers": ["$SERVER"],
  "mcpServerConfig": {
    "$SERVER": {
      "toolGroups": [$(echo $GROUPS | sed 's/,/", "/g' | sed 's/^/"/;s/$/"/')]
    }
  }
}
EOF

  echo "Profile '$PROFILE_NAME' created with groups: $GROUPS"
}

cmd_groups() {
  SERVER=$1
  echo "Available tool groups for $SERVER:"
  echo "  - core (swarm coordination)"
  echo "  - memory (state persistence)"
  echo "  - workflows (multi-step tasks)"
  echo "  - github (GitHub integration)"
  echo "  - neural (pattern learning)"
  echo "  - performance (monitoring)"
  echo "  - daa (dynamic agents)"
  echo "  - hooks (event automation)"
}
```

---

## 🔧 Tool Group Mapping Maintenance

### Challenge: Keeping Groups Updated

**Problem**: When claude-flow adds new tools, group mappings get stale

**Solutions**:

#### Option 1: Metadata in Tool Definitions
```typescript
// Each tool declares its groups
export const swarmInitTool: Tool = {
  name: 'swarm_init',
  description: '...',
  groups: ['core', 'coordination'],  // <-- Add this
  handler: async () => { /*...*/ }
};
```

#### Option 2: External Mapping File
```json
// tool-groups.json (maintained alongside tools)
{
  "core": ["swarm_init", "agent_spawn", "task_orchestrate"],
  "memory": ["memory_usage", "memory_persist"],
  "workflows": ["workflow_create", "workflow_execute"]
}
```

#### Option 3: Naming Convention
```typescript
// Tools prefixed by group
export const core_swarm_init: Tool = { /*...*/ };
export const memory_usage: Tool = { /*...*/ };
export const github_repo_analyze: Tool = { /*...*/ };

// Auto-derive groups from names
const group = toolName.split('_')[0];  // "core", "memory", "github"
```

**Recommendation**: Option 2 (external mapping file)
- Easiest to maintain
- Clear documentation
- Version controlled
- Can be updated independently

---

## 📊 Implementation Comparison

| Approach | Effort | Feasibility | Maintainability | Performance | Savings |
|----------|--------|-------------|-----------------|-------------|---------|
| Client-Side (Claude Code) | 20-30h | LOW | N/A | Medium | 70-89% |
| Server-Side (Modify MCP) | 40-60h | HIGH | Medium | High | 70-89% |
| Wrapper Server | 60-80h | MEDIUM | High | Medium | 70-89% |

**Recommendation**: Server-Side Modification
- Best balance of effort and benefits
- High performance (tools never loaded)
- Can be contributed upstream
- Clean architecture

---

## 🎯 Implementation Roadmap

### Phase 1: Research & Design (4-8 hours)
1. Analyze claude-flow MCP server code
2. Design tool group mapping system
3. Design configuration schema
4. Create tool group definitions

### Phase 2: Core Implementation (20-30 hours)
1. Add configuration parsing to MCP server
2. Implement tool group filtering logic
3. Create tool-groups.json mapping file
4. Test with different group combinations

### Phase 3: cf-profile Enhancement (10-15 hours)
1. Add group-aware profile creation
2. Implement `groups` command
3. Add `inspect` and `diff` commands
4. Update documentation

### Phase 4: Testing & Documentation (8-12 hours)
1. Test all profiles from profile-configurations.md
2. Verify token savings
3. Create migration guide
4. Write contribution proposal

### Phase 5: Upstream Contribution (Optional)
1. Create PR for ruvnet/claude-flow
2. Engage with maintainers
3. Iterate based on feedback

**Total Effort**: 42-65 hours
**Timeline**: 1-2 weeks (part-time) or 5-8 days (full-time)

---

## 💡 Quick Wins (Can Do Now)

### Immediate Actions (0 effort)

1. **Disable unnecessary servers**:
   ```json
   {
     "enabledMcpjsonServers": ["claude-flow"]
     // Removes: flow-nexus (-57k), agentic-payments (-6.6k)
   }
   ```
   **Savings**: 63.6k tokens (48%)

2. **Use cf-profile script**:
   - Create server-level profiles
   - Switch based on task
   **Savings**: 60-80k tokens (45-60%)

3. **Remove .roo/ directory** (if present):
   - Check: `ls .roo/`
   - Move: `mv .roo .roo.backup`
   **Savings**: Unknown (depends on what's auto-discovered)

---

## 📋 Recommendations

### For Immediate Use
**Action**: Implement Level 1 (server-level) profiles with cf-profile
**Effort**: 2-4 hours
**Savings**: 60-80% (80-106k tokens)
**Status**: Ready to use (from research results)

### For Short-Term (1-2 weeks)
**Action**: Implement Level 2 (tool group) control
**Approach**: Server-side modification (Option 2)
**Effort**: 40-60 hours
**Savings**: 70-89% (93-118k tokens)
**Status**: Technically feasible, requires development

### For Long-Term (Optional)
**Action**: Contribute to upstream claude-flow
**Benefit**: Benefits entire community
**Effort**: Additional 10-20 hours (PR process)
**Status**: Depends on maintainer interest

---

## 🎯 Success Metrics

### Implementation Success

**Level 1** (Current):
- ✅ Can switch MCP servers on/off
- ✅ cf-profile script works
- ✅ 60% savings achieved

**Level 2** (Proposed):
- ✅ Can enable/disable tool groups
- ✅ Profiles work as specified
- ✅ 70-89% savings achieved
- ✅ No breaking changes to existing workflows
- ✅ Performance improvement (fewer tools loaded)

**Level 3** (Future):
- ✅ Individual tool control
- ✅ 80-90% savings
- ✅ Maximum flexibility

---

## 📋 Conclusion

**Question**: Is granular tool control feasible?

**Answer**: **YES** - Tool group control is highly feasible with moderate effort.

**Recommendations**:
1. **Now**: Use server-level profiles (cf-profile script)
2. **Next**: Implement tool group control (40-60 hours)
3. **Later**: Consider upstream contribution

**Expected Outcome**:
- 70-89% token savings (93-118k tokens)
- Faster MCP server startup
- Better performance
- Flexible configuration system
- Usable, maintainable profiles

**Bottom Line**: The investment (40-60 hours) is worth the benefit (89% context savings with full functionality).

---

**Last Updated**: 2025-10-08
**Status**: ✅ Complete
**Recommendation**: ⭐⭐⭐⭐⭐ Implement Level 2 (Tool Group Control)
