# Investigation 03: Extended Research Plan - Extension Development System

**Version**: 2.0 Extended (Complete)
**Created**: 2025-10-08
**Status**: 📋 Ready to Execute
**Owner**: vladks
**Priority**: High (Priority 2)
**Target Length**: ~2600 lines (comprehensive)

---

## 📋 Table of Contents

1. [Mission Evolution](#mission-evolution)
2. [Primary Deliverable](#primary-deliverable)
3. [Research Areas (7 Domains)](#research-areas)
4. [Research Methodology (5 Phases)](#research-methodology)
5. [Deliverables Structure](#deliverables-structure)
6. [Success Criteria](#success-criteria)
7. [Timeline Estimate](#timeline-estimate)
8. [Dependencies](#dependencies)
9. [Expected Outputs](#expected-outputs)
10. [Key Learning Goals](#key-learning-goals)
11. [Innovation Highlights](#innovation-highlights)
12. [Risk Mitigation](#risk-mitigation)
13. [Definition of Success](#definition-of-success)

---

## 🎯 Mission Evolution

### Original Goal
Create build-and-package automation agent that can build claude-flow from source and create installable packages with vladks customizations.

### Extended Goal
Build a comprehensive **Extension Development System** that provides:

1. **Zero-Modification Extension Patterns**
   - Add agents without touching upstream code
   - Add slash commands dynamically
   - Extend hooks system safely
   - Add MCP tools modularly
   - Add settings without source changes

2. **Complete Extension Point Documentation**
   - All 5 extension systems fully documented
   - Working examples for every pattern
   - Decision matrices for implementation choices
   - Troubleshooting cookbook for common issues

3. **Robust Maintenance Strategies**
   - Upstream sync workflows with conflict resolution
   - Patch management system (versioned, tracked)
   - Testing strategies for customizations
   - Performance validation procedures

4. **Profile-Based Architecture**
   - Context optimization (500-3000 tokens)
   - Feature toggle system (build-time and runtime)
   - Multiple profiles (minimal, development, api-free, full)
   - Profile inheritance and composition

5. **Production-Ready Templates**
   - Agent templates with complete frontmatter
   - Command templates with metadata
   - Hook extension templates (shell scripts)
   - Profile templates (JSON schemas)
   - Build patch templates (surgical, reversible)

### End Result
A **self-sufficient system** where adding features to claude-flow is:
- **Well-documented**: Clear guide for every scenario
- **Low-maintenance**: Minimal code changes, easy upstream sync
- **Validated**: Tested patterns, known to work
- **Scalable**: Profile-based, context-optimized
- **Robust**: Troubleshooting playbook, rollback procedures

---

## 📚 Primary Deliverable

### EXTENSION-DEVELOPMENT-GUIDE.md

**Target**: ~2000 lines (comprehensive reference)
**Format**: Table-driven, decision trees, real examples, cookbook-style
**Tone**: Step-by-step procedures, no ambiguity

#### Purpose
The definitive guide enabling developers to:
1. Add new agents, commands, hooks, MCP tools, and settings
2. Make informed decisions between runtime vs build-time approaches
3. Maintain fork with minimal upstream conflict
4. Optimize context usage through profile system
5. Troubleshoot common extension issues systematically

#### Structure (7 Parts)

**Part 1: Architecture Overview** (~200 lines)
- System architecture diagram (ASCII art + descriptions)
- Extension points map (table with all 5 systems)
- Loading order and precedence rules
- Profile system overview
- Key concepts and terminology

**Part 2: Zero-Modification Extensions** (~400 lines)
- Adding new agents (directory, frontmatter, testing)
- Adding slash commands (markdown structure, help integration)
- Extending hooks (custom handlers, composition)
- Adding MCP tools (registration, documentation)
- Adding settings (hierarchy, validation)
- Each section includes: prerequisites, steps, example, checklist

**Part 3: When Code Modification Required** (~300 lines)
- Safe modification patterns (wrappers, feature flags)
- Build-time patches (tracked, reversible, versioned)
- Patch management system (compatibility tracking)
- Testing patches with upstream updates
- Rollback procedures

**Part 4: Profile-Based Architecture** (~300 lines)
- Profile system design and rationale
- Profile JSON schema (complete specification)
- Feature toggle implementation (build-time + runtime)
- Context optimization strategies
- Profile management (switching, inheritance, validation)
- Standard profiles (minimal, development, api-free, full)

**Part 5: Build & Package Process** (~400 lines)
- Build pipeline deep dive (SWC compilation flow)
- Customization injection points (when and where)
- Package creation strategies (npm pack vs custom)
- Installation validation procedures
- MCP auto-configuration
- Distribution strategies

**Part 6: Maintenance Playbook** (~400 lines)
- Upstream sync workflow (step-by-step)
- Conflict categorization (safe vs manual files)
- Resolution patterns by file type (with examples)
- Testing strategies (unit, integration, regression)
- Performance validation
- Automated testing integration

**Part 7: Troubleshooting & Patterns** (~200 lines)
- Common issues table (problem → diagnosis → solution)
- Debug techniques (logging, tracing, isolation)
- Cache clearing procedures
- Verification checklists
- Recovery procedures

---

## 🔍 Research Areas (7 Major Domains)

### Area 1: Agent System Architecture ⭐ CRITICAL

**Priority**: Highest - Foundation for agent-based extensions

#### Source Files
- `src/agents/agent-loader.ts` (primary - 275 lines)
- `src/agents/agent-manager.ts` (agent lifecycle)
- `src/agents/agent-registry.ts` (registration system)
- `.claude/agents/**/*.md` (54+ example agents)

#### Research Questions

**1.1 Discovery Mechanism**
- How does `agent-loader.ts` find agents?
  - Glob pattern: `**/*.md` in `.claude/agents/`
  - Recursive directory scanning
  - File filtering (ignores README.md, MIGRATION_SUMMARY.md)
  - Cache mechanism (60-second expiry)

- What directories are scanned?
  - Primary: `.claude/agents/` (absolute path resolution)
  - Walk up from cwd to find `.claude/agents/`
  - Fallback to relative path if not found

- Is vladks/ override path possible?
  - Need to test: Can we add vladks/agents/ scanning?
  - Implementation approach: Modify loader or wrapper?
  - Precedence rules: vladks overrides upstream?

**1.2 Agent Definition Schema**
```yaml
---
name: agent-name                    # REQUIRED: unique identifier
type: agent-type                    # Optional: categorization
color: orange                       # Optional: UI display
metadata:                           # REQUIRED section
  description: "What agent does"    # REQUIRED: for help text
  capabilities:                     # Optional: list of abilities
    - "capability 1"
    - "capability 2"
priority: medium                    # Optional: low|medium|high|critical
hooks:                             # Optional: hook integration
  pre: "pre-task-script"
  post: "post-task-script"
---

Markdown content after frontmatter (agent instructions)
```

**Key Fields**:
- **name** (required): Unique identifier, used for agent spawning
- **metadata.description** (required): Help text and discovery
- **capabilities** (optional): Searchable feature list
- **priority** (optional): Execution priority hint
- **hooks** (optional): Pre/post task automation
- **content** (markdown): Complete agent instructions for Claude

**1.3 Category Organization**
- Categories inferred from directory structure
- Example: `.claude/agents/consensus/raft-manager.md` → category: "consensus"
- Categories displayed in help system
- Custom categories: Create subdirectory in `.claude/agents/`

**1.4 Override Precedence**
- Current: Single directory (`.claude/agents/`)
- Proposed: Multiple directories with precedence
  - Priority 1: `vladks/agents/` (fork-specific)
  - Priority 2: `.claude/agents/` (upstream)
  - Same name: vladks overrides upstream

**1.5 Legacy Agent Mapping**
```typescript
const LEGACY_AGENT_MAPPING = {
  analyst: 'code-analyzer',
  coordinator: 'task-orchestrator',
  optimizer: 'perf-analyzer',
  documenter: 'api-docs',
  monitor: 'performance-benchmarker',
  specialist: 'system-architect',
  architect: 'system-architect',
}
```
- Backward compatibility for old agent names
- Resolution: `resolveLegacyAgentType()` function

#### Extension Patterns

**Pattern 1: Add New Agent (Zero Code Changes)**
```bash
# 1. Create agent file in subdirectory
mkdir -p .claude/agents/vladks
cat > .claude/agents/vladks/my-agent.md <<'EOF'
---
name: my-agent
metadata:
  description: "My custom agent description"
  capabilities:
    - "capability 1"
    - "capability 2"
priority: medium
---

You are a custom agent that does X, Y, Z...
EOF

# 2. Test agent discovery
npx claude-flow@alpha agent list | grep my-agent

# 3. Invoke agent
claude code "use my-agent to do something"
```

**Pattern 2: Override Existing Agent**
```bash
# Option A: Same directory (modifies upstream - NOT RECOMMENDED)
# Copy and modify .claude/agents/coder.md

# Option B: vladks override (RECOMMENDED - requires loader modification)
# 1. Modify agent-loader.ts to scan vladks/agents/ first
# 2. Create vladks/agents/coder.md
# 3. Same name → vladks version loads instead of upstream
```

**Pattern 3: New Agent Category**
```bash
# Create new subdirectory
mkdir -p .claude/agents/vladks-category
# Add agents in that directory
# Category appears in help system automatically
```

#### Expected Findings
1. **Agent Loading Sequence Diagram**
   ```
   process.cwd()
   ├─> Walk up directories
   ├─> Find .claude/agents/
   ├─> Glob **/*.md (recursive)
   ├─> Filter (exclude README, MIGRATION)
   ├─> Parse YAML frontmatter
   ├─> Extract name, metadata, content
   ├─> Cache (60s expiry)
   └─> Build categories from paths
   ```

2. **Frontmatter Schema Specification** (complete YAML schema)
3. **Override Precedence Rules** (table format)
4. **Agent Extension Template** (working .md template)
5. **Category Organizational Patterns** (naming conventions)

#### Deliverables
- `agent-system-architecture.md` (500 lines)
  - Discovery mechanism detailed documentation
  - Frontmatter schema with all fields and validation rules
  - Loading sequence with timing and caching
  - Category inference algorithm
  - Error handling and validation

- `agent-template.md` (working template)
  - Complete frontmatter with all optional fields
  - Example markdown content structure
  - Capability taxonomy (suggested capabilities)
  - Hook integration examples

- `agent-override-patterns.md` (examples)
  - Pattern 1: New agent (step-by-step)
  - Pattern 2: Override agent (comparison of methods)
  - Pattern 3: New category (use cases)
  - Testing checklist for each pattern
  - Common errors and solutions

---

### Area 2: Slash Command System ⭐ CRITICAL

**Priority**: High - User-facing feature for custom workflows

#### Source Files
- `.claude/commands/**/*.md` (command definitions)
- Command loader code (need to find in `src/cli/`)
- `src/cli/help-formatter.ts` (help text generation)
- `src/cli/completion.ts` (shell completion)

#### Research Questions

**2.1 Command Discovery**
- Where are commands discovered?
  - Directory: `.claude/commands/`
  - Recursive scanning for *.md files
  - Subdirectory organization (e.g., `swarm/swarm-init.md`)

- File structure requirements?
  - Markdown format
  - Title (# command-name)
  - Description text
  - Usage section (## Usage)
  - Options section (## Options)
  - Examples section (## Examples)

- Command registration mechanism?
  - Parsed at CLI startup
  - Cached or loaded on-demand?
  - Help text extraction from markdown

**2.2 Command Definition Schema**
```markdown
# command-name

Brief one-line description.

## Usage
\`\`\`bash
command [options]
\`\`\`

## Options
- `--option1 <value>` - Description of option1
- `--option2` - Description of option2
- `--flag` - Boolean flag

## Examples
\`\`\`bash
# Example 1: Basic usage
command --option1 value

# Example 2: With multiple options
command --option1 value --option2 --flag
\`\`\`

## Notes
Additional information, caveats, or related commands.
```

**2.3 Command Namespacing**
- Current structure: Flat with subdirectories
  - `swarm/swarm-init.md` → `/swarm:init` or `/swarm-init`
  - Subdirectory determines namespace

- vladks namespace strategy:
  - Option A: `vladks/` subdirectory → `/vladks:command-name`
  - Option B: Prefix in filename → `/vladks-command-name`
  - Option C: Custom namespace in frontmatter (if supported)

**2.4 Help System Integration**
- Help text extracted from markdown
- Command listing (shows all commands)
- Search/filter by description
- Category grouping by subdirectory

#### Extension Patterns

**Pattern 1: Add New Command**
```bash
# 1. Create command markdown file
mkdir -p .claude/commands/vladks
cat > .claude/commands/vladks/my-command.md <<'EOF'
# my-command

Brief description of what this command does.

## Usage
\`\`\`bash
npx claude-flow vladks:my-command [options]
\`\`\`

## Options
- `--input <file>` - Input file path
- `--output <file>` - Output file path
- `--verbose` - Enable verbose output

## Examples
\`\`\`bash
# Example 1: Basic usage
npx claude-flow vladks:my-command --input file.txt --output result.txt

# Example 2: With verbose
npx claude-flow vladks:my-command --input file.txt --verbose
\`\`\`
EOF

# 2. Test command discovery
npx claude-flow@alpha help | grep my-command

# 3. Invoke command (if implementation exists)
npx claude-flow@alpha vladks:my-command --help
```

**Pattern 2: Command with Implementation**
- Markdown defines interface (help text)
- Implementation in `src/cli/commands/` (TypeScript)
- Registration in command router
- Validation and execution logic

**Pattern 3: Command Aliases**
- Multiple names for same command
- Symlinks or duplicate markdown files?
- Alias mapping in configuration

#### Expected Findings
1. **Command Discovery Mechanism** (code walkthrough)
2. **Markdown Structure Specification** (required/optional sections)
3. **Command Organization Patterns** (subdirectories, naming)
4. **Namespace Strategies** (how to namespace vladks commands)
5. **Help Text Generation** (extraction algorithm)

#### Deliverables
- `command-system-architecture.md` (400 lines)
  - Discovery and loading mechanism
  - Markdown structure specification
  - Namespace and organization patterns
  - Help system integration
  - Command lifecycle (registration → invocation)

- `command-template.md` (working template)
  - Complete markdown structure
  - All sections with examples
  - Common option patterns
  - Documentation best practices

- `command-naming-patterns.md` (200 lines)
  - Naming conventions
  - Namespace strategies
  - Category organization
  - Alias patterns

---

### Area 3: Hooks Extension Architecture ⭐ CRITICAL

**Priority**: High - Core automation and customization point

#### Source Files
- `src/cli/commands/hook.ts` (primary - 14 hook types)
- `src/cli/commands/hook-types.ts` (TypeScript type definitions)
- `src/cli/commands/hook-validator.ts` (validation logic)
- Hook execution examples in documentation

#### Research Questions

**3.1 Hook Type Catalog (14 Types)**

```typescript
// Pre-operation hooks
1. pre-task         // Before task execution
2. pre-edit         // Before file edit
3. pre-command      // Before CLI command
4. pre-search       // Before file search

// Post-operation hooks
5. post-task        // After task completion
6. post-edit        // After file edit
7. post-command     // After CLI command

// Session management hooks
8. session-start    // Session initialization
9. session-end      // Session termination
10. session-restore // Resume from saved state

// System hooks
11. notification    // User notifications
12. performance     // Performance tracking
13. memory-sync     // Memory coordination
14. telemetry       // Event tracking
```

**Hook Parameters by Type**:

```typescript
// pre-task
interface PreTaskOptions {
  description?: string;
  taskId?: string;
  agent?: string;
}

// post-task
interface PostTaskOptions {
  taskId: string;        // REQUIRED
  status?: string;
  duration?: number;
  result?: string;
}

// pre-edit / post-edit
interface EditOptions {
  file: string;          // REQUIRED
  operation?: string;
  memoryKey?: string;
}

// pre-command / post-command
interface CommandOptions {
  command: string;       // REQUIRED
  args?: string[];
  cwd?: string;
}

// session-start
interface SessionStartOptions {
  sessionId?: string;
  projectPath?: string;
  timestamp?: string;
}

// session-end
interface SessionEndOptions {
  sessionId?: string;
  duration?: number;
  exportMetrics?: boolean;
}

// session-restore
interface SessionRestoreOptions {
  sessionId: string;     // REQUIRED
  timestamp?: string;
}

// notification
interface NotificationOptions {
  message: string;       // REQUIRED
  level?: 'info' | 'warning' | 'error';
  channel?: string;
}

// performance
interface PerformanceOptions {
  operation?: string;
  duration?: number;
  metric?: string;
}

// memory-sync
interface MemorySyncOptions {
  memoryKey?: string;
  operation?: 'store' | 'retrieve' | 'sync';
  data?: any;
}

// telemetry
interface TelemetryOptions {
  event: string;         // REQUIRED
  properties?: Record<string, any>;
  timestamp?: string;
}
```

**3.2 Hook Handler Registration**

Current implementation in `hook.ts`:
```typescript
const hookHandlers: Record<string, (args: string[]) => Promise<void>> = {
  'pre-task': async (args) => { /* ... */ },
  'post-task': async (args) => { /* ... */ },
  // ... etc for all 14 types
}
```

**Extension question**: Can we add custom handlers without modifying source?
- Option A: Configuration file with hook script paths
- Option B: Directory scanning for hook scripts (`.claude-flow/hooks/`)
- Option C: Plugin system for hook registration

**3.3 Hook Execution Flow**
```
1. Command invoked (e.g., npx claude-flow hooks pre-task --description "task")
2. Parse hook type from args[0]
3. Lookup handler in hookHandlers map
4. Parse remaining args into options object
5. Validate required parameters
6. Execute handler function
7. Return result or error
```

**3.4 Hook Composition**
- Running multiple hooks in sequence
- Hook chaining (output of one → input of next)
- Conditional execution based on context
- Error handling and recovery

**3.5 Memory Integration**
```bash
# Hooks can interact with swarm memory
npx claude-flow hooks post-edit \
  --file "src/module.ts" \
  --memory-key "swarm/agent/edit-history"

# Memory key structure
# swarm/{agent-id}/{data-type}
```

#### Extension Patterns

**Pattern 1: Custom Hook Script (File-based)**
```bash
# 1. Create hook script directory
mkdir -p .claude-flow/hooks

# 2. Create pre-task hook
cat > .claude-flow/hooks/pre-task.sh <<'EOF'
#!/bin/bash
# Custom pre-task hook
# Receives: --description, --task-id, --agent

DESCRIPTION="$1"
TASK_ID="$2"
AGENT="$3"

echo "[CUSTOM] Starting task: $DESCRIPTION"
echo "[CUSTOM] Task ID: $TASK_ID"
echo "[CUSTOM] Agent: $AGENT"

# Custom logic here
# - Log to custom location
# - Notify external system
# - Prepare resources
# - etc.

exit 0
EOF
chmod +x .claude-flow/hooks/pre-task.sh

# 3. Hook system discovers and executes script
# (requires modification to hook.ts to scan directory)
```

**Pattern 2: Hook Composition**
```bash
# Chain multiple operations
npx claude-flow hooks pre-task --description "Build project" && \
npm run build && \
npx claude-flow hooks post-task --task-id "build-1" --status "success"
```

**Pattern 3: Memory-Aware Hooks**
```bash
# Store data in memory during hook
npx claude-flow hooks post-edit \
  --file "src/agent.ts" \
  --memory-key "swarm/coder/files-modified" \
  --operation "store"

# Retrieve in another hook
npx claude-flow hooks session-end \
  --export-metrics true \
  --memory-key "swarm/*/files-modified"
```

#### Expected Findings
1. **Complete Hook Type Reference Table**
   - Hook name, when triggered, parameters, use cases

2. **Hook Handler Extension Mechanism**
   - How to add custom handlers
   - Directory scanning approach
   - Configuration-based registration

3. **Parameter Specification for Each Hook**
   - Required vs optional parameters
   - Type definitions
   - Validation rules

4. **Hook Composition Patterns**
   - Chaining hooks
   - Conditional execution
   - Error handling

5. **Memory Integration Guide**
   - Memory key conventions
   - Store/retrieve patterns
   - Cross-agent communication

#### Deliverables
- `hooks-system-complete.md` (600 lines)
  - All 14 hook types documented
  - Parameter specifications
  - Execution flow diagram
  - Integration with other systems
  - Error handling and validation

- `hook-extension-patterns.md` (400 lines)
  - File-based custom hooks
  - Hook composition techniques
  - Memory integration patterns
  - Testing and debugging hooks
  - Common use cases

- `custom-hook-template.sh` (shell script template)
  - Parameter parsing
  - Error handling
  - Logging
  - Exit codes
  - Documentation comments

---

### Area 4: MCP Tools Extension ⭐ HIGH PRIORITY

**Priority**: High - Expanding tool capabilities

#### Background Context
Based on Investigation 07 (MCP Context Mystery):
- **216 total tools** across 5 MCP servers
- **claude-flow**: 46 tools (swarm coordination)
- **ruv-swarm**: 46 tools (advanced swarm)
- **flow-nexus**: 106 tools (cloud features)
- **agentic-payments**: 9 tools (payment processing)
- **roo-mcp**: 9 tools (caching, browser, search)

Tool control is at **server level** (all or nothing per server), not individual tool level.

#### Source Files
- MCP server implementation (need to locate)
- Tool registration code
- Tool discovery and listing
- Integration with Claude Code

#### Research Questions

**4.1 MCP Server Architecture**
- Where is MCP server implemented?
  - Entry point: `bin/claude-flow.js` or similar
  - Server initialization code
  - Tool registration system

- Tool registration API?
  ```typescript
  // Hypothetical API
  server.tool('tool-name', {
    description: 'What tool does',
    inputSchema: {
      type: 'object',
      properties: {
        param1: { type: 'string', description: '...' },
        param2: { type: 'number', description: '...' }
      },
      required: ['param1']
    }
  }, async (params) => {
    // Tool implementation
    return { result: '...' };
  });
  ```

- Tool discovery mechanism?
  - How does Claude Code see tools?
  - Tool listing and documentation
  - Parameter validation

**4.2 Adding Tools to Existing Servers**

Can we extend claude-flow MCP server with custom tools?
- Option A: Modify server code (not ideal for maintenance)
- Option B: Plugin system for tool registration
- Option C: Separate vladks MCP server

Tool definition requirements:
- Name (unique identifier)
- Description (for Claude's understanding)
- Input schema (JSON Schema format)
- Implementation function
- Response schema (optional)

**4.3 Creating New MCP Servers**

vladks-specific MCP server for custom tools:
```json
// In Claude Code settings
{
  "mcpServers": {
    "claude-flow": {
      "command": "npx",
      "args": ["claude-flow@alpha", "mcp", "start"]
    },
    "vladks-tools": {
      "command": "npx",
      "args": ["vladks-mcp-server", "start"]
    }
  }
}
```

Server implementation structure:
```typescript
// vladks-mcp-server/src/index.ts
import { Server } from '@modelcontextprotocol/sdk/server/index.js';

const server = new Server({
  name: 'vladks-tools',
  version: '1.0.0'
}, {
  capabilities: {
    tools: {}
  }
});

// Register custom tools
server.tool('vladks-custom-tool', {
  description: 'My custom tool',
  inputSchema: { /* ... */ }
}, async (params) => {
  // Implementation
});

// Start server
server.listen();
```

**4.4 Tool Namespace Management**
- Naming conventions: `vladks_tool_name` or `vladks:tool-name`
- Avoiding conflicts with upstream tools
- Tool categorization and discovery

**4.5 Testing and Validation**
- Unit tests for tool implementations
- Integration tests with Claude Code
- Validation of input/output schemas
- Error handling and edge cases

#### Extension Patterns

**Pattern 1: Extend Existing MCP Server (if supported)**
```typescript
// In claude-flow codebase (requires modification)
// src/mcp/tools/vladks/my-tool.ts

export const myCustomTool = {
  name: 'my_custom_tool',
  description: 'Does something custom',
  inputSchema: {
    type: 'object',
    properties: {
      input: { type: 'string', description: 'Input text' }
    },
    required: ['input']
  },
  handler: async (params: { input: string }) => {
    // Implementation
    return { result: `Processed: ${params.input}` };
  }
};

// Register in server initialization
server.tool(myCustomTool.name, myCustomTool.inputSchema, myCustomTool.handler);
```

**Pattern 2: Separate vladks MCP Server (RECOMMENDED)**
```bash
# 1. Create new MCP server package
mkdir vladks-mcp-server
cd vladks-mcp-server
npm init -y

# 2. Install MCP SDK
npm install @modelcontextprotocol/sdk

# 3. Implement server (see structure above)

# 4. Add to Claude Code settings
# Edit ~/.config/claude-code/settings.json

# 5. Test tool availability
# Claude should see vladks tools in context
```

**Pattern 3: Tool Wrapper Pattern**
```typescript
// Wrap existing functionality as MCP tool
// vladks-mcp-server/src/tools/build-wrapper.ts

server.tool('vladks_build_project', {
  description: 'Build project with vladks customizations',
  inputSchema: {
    type: 'object',
    properties: {
      profile: {
        type: 'string',
        enum: ['minimal', 'development', 'full'],
        description: 'Build profile'
      },
      clean: {
        type: 'boolean',
        description: 'Clean before build'
      }
    }
  }
}, async ({ profile = 'development', clean = false }) => {
  // Call build script
  const result = await executeBuild({ profile, clean });
  return { success: true, output: result };
});
```

#### Expected Findings
1. **MCP Server Implementation Details**
   - Entry point and initialization
   - Tool registration API
   - Server lifecycle

2. **Tool Registration API Documentation**
   - Function signatures
   - Schema requirements
   - Handler implementation patterns

3. **Tool Definition Schema**
   - Name conventions
   - Description best practices
   - Input/output schema format
   - Validation rules

4. **Extension Patterns for MCP Tools**
   - Extending existing servers (if possible)
   - Creating new servers
   - Tool wrapper patterns
   - Testing strategies

#### Deliverables
- `mcp-tools-architecture.md` (500 lines)
  - MCP server architecture overview
  - Tool registration system
  - Discovery and listing mechanism
  - Integration with Claude Code
  - Tool lifecycle (registration → invocation → response)

- `mcp-server-extension-guide.md` (400 lines)
  - Adding tools to existing servers (if supported)
  - Creating new MCP servers (step-by-step)
  - Tool definition best practices
  - Testing and validation
  - Common patterns and use cases

- `mcp-tool-template.ts` (working code template)
  - Complete tool definition
  - Input/output schemas
  - Handler implementation
  - Error handling
  - Documentation comments

---

### Area 5: Settings & Configuration Hierarchy ⭐ HIGH PRIORITY

**Priority**: High - Foundation for customization

#### Source Files
- `src/core/config.ts` (primary config system)
- `src/config/config-manager.ts` (config loading and management)
- `.claude/settings.json` (project-level settings)
- `~/.claude/settings.json` (user-level settings)
- Environment variables documentation (70+ variables)

#### Research Questions

**5.1 Config Loading Precedence**

Understanding the complete hierarchy:
```
Priority Order (highest to lowest):
1. Environment variables (CLAUDE_FLOW_*, CF_*, etc.)
2. CLI arguments (--flag values)
3. Project settings (.claude/settings.json in current directory)
4. User settings (~/.claude/settings.json)
5. Profile settings (vladks/profiles/*.json) - PLANNED
6. Default values (hardcoded in source)
```

Questions to answer:
- Exact precedence algorithm?
- How are configs merged (override vs merge)?
- Environment variable naming conventions?
- CLI argument parsing and mapping to config keys?

**5.2 Configuration Schema**

What settings are available?
```json
// .claude/settings.json structure
{
  "agents": {
    "enabled": ["agent1", "agent2"],
    "disabled": ["agent3"]
  },
  "commands": {
    "enabled": ["command1", "command2"],
    "disabled": ["command3"]
  },
  "mcpServers": {
    "claude-flow": { "enabled": true },
    "flow-nexus": { "enabled": false }
  },
  "hooks": {
    "enabled": true,
    "directory": ".claude-flow/hooks"
  },
  "profiles": {
    "active": "development"
  },
  "build": {
    "target": "node20",
    "minify": false
  },
  "context": {
    "maxTokens": 100000,
    "autoCompact": true
  }
}
```

**5.3 Adding New Settings**

How to add settings without modifying source?
- Option A: Settings are read dynamically (any key works)
- Option B: Schema validation (only known keys allowed)
- Option C: Extension section for custom settings

Extension settings namespace:
```json
{
  "vladks": {
    "customSetting1": "value",
    "customSetting2": 123
  }
}
```

**5.4 Profile-Based Overrides**

Profile system integration:
```json
// vladks/profiles/minimal.json
{
  "name": "minimal",
  "extends": "base",  // Profile inheritance
  "settings": {
    "agents": {
      "enabled": ["coder", "tester", "reviewer"]
    },
    "mcpServers": {
      "claude-flow": { "enabled": true },
      "flow-nexus": { "enabled": false },
      "ruv-swarm": { "enabled": false }
    }
  }
}
```

Profile precedence in hierarchy:
- Loaded after user settings, before project settings?
- Or project settings can specify which profile to use?

**5.5 Configuration Validation**

- Type checking (string, number, boolean, array, object)
- Value validation (enums, ranges, patterns)
- Required vs optional settings
- Default value specification
- Validation error messages

**5.6 Environment Variable Integration**

Mapping environment variables to config:
```bash
# Environment variable naming
CLAUDE_FLOW_AGENT_ENABLED="coder,tester,reviewer"
CF_MCP_SERVERS="claude-flow"
VLADKS_PROFILE="minimal"

# How are these parsed?
# How do they map to config keys?
# What's the transformation logic?
```

#### Extension Patterns

**Pattern 1: Add Custom Settings (No Code Changes)**
```json
// .claude/settings.json
{
  "vladks": {
    "buildCaching": true,
    "customFeature1": "enabled",
    "debugMode": false
  }
}
```

Read settings in custom code:
```typescript
import { config } from './config';

const vladksSettings = config.get('vladks') || {};
if (vladksSettings.buildCaching) {
  // Use cached build
}
```

**Pattern 2: Profile-Based Configuration**
```bash
# Set active profile via environment
export VLADKS_PROFILE="minimal"

# Or via CLI flag
claude code --profile=minimal

# Or in settings
cat > .claude/settings.json <<'EOF'
{
  "vladks": {
    "profile": "minimal"
  }
}
EOF
```

**Pattern 3: Environment Variable Override**
```bash
# Override specific settings for session
CLAUDE_FLOW_AGENT_ENABLED="coder" \
CF_MCP_SERVERS="claude-flow" \
claude code "write hello world"
```

**Pattern 4: Settings Inheritance**
```json
// .claude/settings.json (project)
{
  "extends": "~/.claude/settings.json",  // Inherit user settings
  "agents": {
    "enabled": ["coder", "tester"]  // Override for this project
  }
}
```

#### Expected Findings
1. **Complete Settings Hierarchy Documentation**
   - Precedence order with examples
   - Merge algorithm (override vs deep merge)
   - Environment variable mapping
   - CLI argument mapping

2. **Settings Schema Specification**
   - All available settings documented
   - Type definitions
   - Validation rules
   - Default values

3. **Extension Mechanisms**
   - Custom settings namespace
   - Dynamic property access
   - Type safety considerations

4. **Profile System Integration**
   - Profile loading mechanism
   - Profile precedence in hierarchy
   - Profile inheritance and composition
   - Profile validation

#### Deliverables
- `settings-hierarchy-complete.md` (500 lines)
  - Complete precedence documentation
  - Settings loading algorithm
  - Environment variable integration
  - CLI argument mapping
  - Configuration merging logic

- `settings-schema-reference.md` (400 lines)
  - All available settings
  - Type definitions
  - Validation rules
  - Default values
  - Examples for each setting

- `profile-system-design.md` (600 lines)
  - Profile architecture
  - Profile JSON schema
  - Loading and application mechanism
  - Inheritance and composition
  - Profile management (switching, validation)

- `profile-schema.json` (template)
  - Complete JSON schema for profiles
  - All fields documented
  - Validation rules
  - Example profiles

---

## 🔬 Research Methodology

This section details the complete research process across 5 phases with 37-51 hours of work.

### Phase 1: Source Code Archaeology (8-12 hours)

**Objective**: Deep understanding of 6 critical subsystems through code analysis

#### Task 1.1: Agent Loading System (2 hours)

**Files to Analyze**:
- `src/agents/agent-loader.ts` (primary - 275 lines)
  - `AgentLoader` class implementation
  - `parseAgentFile()` method
  - `loadAgents()` discovery logic
  - Cache mechanism

- `src/agents/agent-manager.ts` (agent lifecycle)
  - Agent spawning
  - Agent coordination
  - State management

- `src/agents/agent-registry.ts` (registration)
  - Registry pattern
  - Agent lookup
  - Validation

- `.claude/agents/**/*.md` (54+ examples)
  - Sample agent structures
  - Frontmatter patterns
  - Content organization

**Analysis Approach**:
1. **Read agent-loader.ts line-by-line** (45 min)
   - Understand class structure
   - Trace discovery flow
   - Document caching strategy
   - Identify extension points

2. **Map discovery process** (30 min)
   - Glob pattern analysis
   - Directory scanning algorithm
   - File filtering logic
   - Path resolution

3. **Document frontmatter parsing** (20 min)
   - YAML extraction regex
   - Required vs optional fields
   - Error handling
   - Validation logic

4. **Trace category inference** (15 min)
   - Path parsing algorithm
   - Category naming conventions
   - Category ordering

5. **Test override scenarios** (10 min)
   - Create test agents
   - Test discovery
   - Test loading
   - Test precedence

**Verification Activities**:
- Create test agent with all frontmatter fields
- Test agent discovery with `agent list` command
- Test agent invocation
- Test category organization
- Test cache refresh

**Documentation Output**:
- Discovery mechanism flow diagram
- Frontmatter schema specification
- Loading sequence with timing
- Category inference algorithm
- Cache invalidation rules

**Output File**: `research/agent-system-architecture.md` (500 lines)

---

#### Task 1.2: Command Discovery System (1.5 hours)

**Files to Analyze**:
- `.claude/commands/**/*.md` (example commands)
  - Structure patterns
  - Metadata formats
  - Organization schemes

- Command loader code (search in `src/cli/`)
  - Find loader implementation
  - Registration mechanism
  - Parsing logic

- `src/cli/help-formatter.ts`
  - Help text extraction
  - Command listing
  - Search and filter

**Analysis Approach**:
1. **Find command loading code** (30 min)
   - Search for command loader
   - Identify entry point
   - Trace initialization

2. **Document command structure requirements** (25 min)
   - Required markdown sections
   - Optional sections
   - Metadata extraction

3. **Map help text generation** (20 min)
   - Markdown parsing
   - Text extraction
   - Formatting logic

4. **Test custom command directories** (15 min)
   - Create test command
   - Test discovery
   - Test help display

**Verification Activities**:
- Create test command markdown
- Verify help text appears correctly
- Test command invocation
- Test namespace handling

**Documentation Output**:
- Command discovery flow
- Markdown structure specification
- Help generation algorithm
- Namespace patterns

**Output File**: `research/command-system-architecture.md` (400 lines)

---

#### Task 1.3: Hooks Execution System (2 hours)

**Files to Analyze**:
- `src/cli/commands/hook.ts` (primary - 150+ lines)
  - `hookHandlers` object (14 handlers)
  - Parameter parsing
  - Validation logic

- `src/cli/commands/hook-types.ts`
  - TypeScript interfaces
  - Parameter definitions
  - Type constraints

- `src/cli/commands/hook-validator.ts`
  - Validation functions
  - Error messages
  - Required parameter checks

**Analysis Approach**:
1. **Map all 14 hook types** (30 min)
   - List each hook type
   - Document when triggered
   - Identify parameters
   - Note required vs optional

2. **Document hook handler registration** (25 min)
   - `hookHandlers` object structure
   - Handler function signature
   - Registration pattern
   - Extension possibilities

3. **Trace parameter parsing and validation** (30 min)
   - `parseArgs()` function
   - `buildArgs()` function
   - Flag name conversion
   - Type coercion

4. **Test hook execution with examples** (35 min)
   - Test each hook type
   - Verify parameter passing
   - Test validation errors
   - Test memory integration

**Verification Activities**:
- Execute each of 14 hook types
- Test with valid parameters
- Test with invalid parameters (verify validation)
- Test memory-sync integration
- Test hook chaining

**Documentation Output**:
- Complete hook type catalog
- Parameter reference table
- Validation rules
- Execution flow diagram

**Output File**: `research/hooks-system-complete.md` (600 lines)

---

(Continued in Part 2...)
#### Task 1.4: MCP Integration System (2 hours)

**Files to Analyze**:
- MCP server entry point (need to locate)
  - Search for `@modelcontextprotocol/sdk` usage
  - Find server initialization
  - Locate tool registration

- Tool registration code
  - Registration API
  - Tool handler pattern
  - Schema validation

- Integration with Claude Code
  - Communication protocol
  - Tool discovery
  - Response handling

**Analysis Approach**:
1. **Locate MCP server entry point** (30 min)
   - Search codebase for MCP SDK imports
   - Find `server.tool()` calls
   - Identify initialization code
   - Map server lifecycle

2. **Document tool registration API** (30 min)
   - Function signatures
   - Parameter requirements
   - Schema format (JSON Schema)
   - Handler function pattern

3. **Map tool discovery mechanism** (30 min)
   - How Claude Code discovers tools
   - Tool listing protocol
   - Documentation extraction
   - Parameter introspection

4. **Test adding custom tools** (30 min)
   - Create test tool
   - Register in server
   - Test from Claude Code
   - Verify parameter passing

**Verification Activities**:
- Add simple test tool to MCP server
- Verify tool appears in Claude Code
- Test tool invocation
- Test error handling
- Test parameter validation

**Documentation Output**:
- MCP server architecture diagram
- Tool registration API reference
- Tool definition schema
- Discovery protocol documentation

**Output File**: `research/mcp-tools-architecture.md` (500 lines)

---

#### Task 1.5: Configuration Hierarchy (1.5 hours)

**Files to Analyze**:
- `src/core/config.ts`
  - Config class implementation
  - Loading mechanism
  - Merge algorithm

- `src/config/config-manager.ts`
  - Manager class
  - File loading
  - Environment variable parsing
  - CLI argument handling

- Settings JSON files
  - `.claude/settings.json` (project)
  - `~/.claude/settings.json` (user)

**Analysis Approach**:
1. **Trace config loading sequence** (25 min)
   - Initialization order
   - File loading
   - Merge operations
   - Final config object

2. **Document precedence rules** (20 min)
   - Priority order
   - Override vs merge
   - Deep merge strategy
   - Array handling

3. **Map environment variable integration** (20 min)
   - Naming conventions
   - Parsing logic
   - Type conversion
   - Config key mapping

4. **Test settings overrides** (25 min)
   - Create test settings at each level
   - Verify precedence
   - Test merge behavior
   - Test environment variables

**Verification Activities**:
- Set same setting at multiple levels
- Verify precedence order
- Test environment variable override
- Test CLI argument override
- Test merge vs override behavior

**Documentation Output**:
- Precedence order diagram
- Merge algorithm specification
- Environment variable reference
- CLI argument mapping

**Output File**: `research/settings-hierarchy-complete.md` (500 lines)

---

#### Task 1.6: Build Pipeline Analysis (1 hour)

**Files to Analyze**:
- `package.json` (build scripts)
  ```json
  {
    "scripts": {
      "build": "npm run clean && npm run update-version && npm run build:esm && npm run build:cjs && npm run build:binary",
      "clean": "rm -rf dist dist-cjs",
      "update-version": "node scripts/update-bin-version.js",
      "build:esm": "swc src -d dist --config-file .swcrc",
      "build:cjs": "swc src -d dist-cjs --config-file .swcrc",
      "build:binary": "pkg dist/src/cli/main.js --targets node18-linux-x64,node18-macos-x64,node18-win-x64 --output bin/claude-flow"
    }
  }
  ```

- `.swcrc` (SWC configuration)
  - Compilation options
  - Target platform
  - Module format
  - Transformations

- `tsconfig.json` (TypeScript config)
  - Compiler options
  - Target ES version
  - Module resolution
  - Type checking

**Analysis Approach**:
1. **Trace build execution** (15 min)
   - Build script sequence
   - Dependencies between steps
   - Critical vs optional steps
   - Timing estimates

2. **Map input → output files** (15 min)
   - Source: `src/**/*.ts`
   - Output ESM: `dist/**/*.js`
   - Output CJS: `dist-cjs/**/*.js`
   - Binary: `bin/claude-flow`

3. **Identify customization injection points** (15 min)
   - Pre-build (before compilation)
   - During build (SWC plugins?)
   - Post-build (after compilation)
   - Package time (file selection)

4. **Test incremental builds** (15 min)
   - Measure clean build time
   - Measure incremental build time
   - Test cache behavior
   - Identify bottlenecks

**Verification Activities**:
- Run clean build and measure time
- Make small change and rebuild (incremental)
- Test each build step independently
- Verify output files
- Test binary execution

**Documentation Output**:
- Build pipeline flow diagram
- Build step documentation
- Timing and performance data
- Customization injection points

**Output File**: `research/build-system-complete.md` (500 lines)

---

### Phase 2: Pattern Discovery & Synthesis (6-8 hours)

**Objective**: Extract reusable patterns and create decision frameworks from Phase 1 findings

#### Task 2.1: Extension Pattern Catalog (3 hours)

**Activities**:

1. **Identify successful extension patterns** (1 hour)
   - Review all findings from Phase 1
   - Extract working patterns
   - Document prerequisites
   - List required steps
   - Note potential issues

   Categories:
   - **Agent Extension Patterns**
     - Add new agent (no code changes)
     - Override existing agent
     - Create agent category
   
   - **Command Extension Patterns**
     - Add new command (markdown only)
     - Command with implementation
     - Namespaced commands
   
   - **Hook Extension Patterns**
     - File-based hook scripts
     - Hook composition
     - Memory-integrated hooks
   
   - **MCP Tool Extension Patterns**
     - Extend existing server
     - Create new MCP server
     - Tool wrappers
   
   - **Settings Extension Patterns**
     - Custom settings namespace
     - Profile-based configuration
     - Environment variable integration

2. **Categorize by type and complexity** (45 min)
   - Simple patterns (< 15 min to implement)
   - Medium patterns (15-60 min to implement)
   - Complex patterns (> 1 hour to implement)
   
   By maintenance cost:
   - Zero-maintenance (no code changes)
   - Low-maintenance (isolated changes)
   - Medium-maintenance (requires tracking)
   - High-maintenance (frequent updates needed)

3. **Document prerequisites, steps, validation** (1 hour)
   For each pattern:
   - **Prerequisites**: What's needed before starting
   - **Steps**: Numbered, detailed procedure
   - **Example**: Working code sample
   - **Validation**: How to verify it works
   - **Testing**: Test checklist
   - **Common Issues**: Known problems and solutions

4. **Create decision tree** (15 min)
   ```
   Want to extend claude-flow?
   ├─ Adding functionality?
   │  ├─ Agent-based? → Agent Extension Pattern
   │  ├─ CLI command? → Command Extension Pattern
   │  ├─ Automation? → Hook Extension Pattern
   │  ├─ Tool for Claude? → MCP Tool Extension Pattern
   │  └─ Configuration? → Settings Extension Pattern
   │
   ├─ Modifying behavior?
   │  ├─ Change agent behavior? → Agent Override Pattern
   │  ├─ Change build? → Build Patch Pattern
   │  └─ Change runtime? → Runtime Override Pattern
   │
   └─ Optimizing?
      ├─ Reduce context? → Profile Pattern
      ├─ Faster builds? → Build Caching Pattern
      └─ Better performance? → See perf-analyzer agent
   ```

**Output File**: `research/zero-modification-patterns.md` (700 lines)

**Structure**:
- Pattern catalog (15-20 patterns)
- Each pattern: description, prerequisites, steps, example, validation
- Complexity matrix (simple/medium/complex × zero/low/medium/high maintenance)
- Decision tree (which pattern for which scenario)

---

#### Task 2.2: Maintenance Strategy Design (2 hours)

**Activities**:

1. **Analyze upstream change patterns** (30 min)
   ```bash
   # Analyze recent upstream changes
   git log --oneline --stat upstream/main | head -100
   
   # Identify frequently changed files
   git log --pretty=format: --name-only | sort | uniq -c | sort -rg | head -20
   
   # Categorize change types
   # - New features (new files)
   # - Bug fixes (existing files)
   # - Refactoring (file moves/renames)
   # - Documentation (*.md files)
   ```

2. **Categorize files by conflict risk** (45 min)
   
   **Safe Files** (auto-merge):
   - Documentation not customized (most `docs/**`)
   - Tests not modified (`src/**/*.test.ts`)
   - New files added by upstream (no conflict possible)
   - Examples (`examples/**`)
   
   **Moderate Risk** (review required):
   - Build configuration (`package.json`, `tsconfig.json`)
   - Dependencies (could affect vladks features)
   - Core utilities (if using in custom code)
   
   **High Risk** (manual resolution):
   - CLAUDE.md (heavily customized)
   - Files in vladks-enhancements.md "Modified" list
   - Agent loader (if modified for override support)
   - Config system (if modified for profile support)

3. **Design resolution workflows** (45 min)
   
   **Workflow A: Safe Files (Automated)**
   ```bash
   1. git fetch upstream
   2. For each safe file in conflict:
      - Accept upstream version (theirs)
      - No review needed
   3. Continue merge
   ```
   
   **Workflow B: Moderate Risk (Review)**
   ```bash
   1. git fetch upstream
   2. For each moderate risk file:
      - Compare changes (git diff)
      - Assess impact on vladks features
      - Merge if safe, or manual resolution
   3. Test build after merge
   ```
   
   **Workflow C: High Risk (Manual with Hints)**
   ```bash
   1. git fetch upstream
   2. For each high risk file:
      - Read vladks-enhancements.md for guidance
      - Extract vladks sections
      - Accept upstream as base
      - Re-apply vladks changes
      - Verify both sets of changes work together
   3. Test all vladks features after merge
   ```

**Output File**: `research/upstream-sync-patterns.md` (500 lines)

**Structure**:
- File categorization (safe/moderate/high risk)
- Resolution workflows (3 workflows detailed)
- Conflict examples with solutions
- Testing checklist after sync
- Automated sync script design

---

#### Task 2.3: Decision Matrices Creation (1.5 hours)

**Matrices to Create**:

1. **Extension Type → Implementation Strategy** (30 min)
   
   | Extension Type | Zero-Mod Pattern | Code Mod Pattern | Maintenance Cost | Upstream Risk |
   |---|---|---|---|---|
   | New Agent | ✅ Add .md file | ❌ Not needed | Zero | None |
   | Override Agent | ⚠️ Requires loader mod | ✅ Modify loader | Medium | Low |
   | New Command | ✅ Add .md file | ⚠️ If has implementation | Zero/Low | None/Low |
   | Extend Hook | ⚠️ If supported | ✅ Modify hook.ts | Medium | Medium |
   | New MCP Tool | ✅ New server | ⚠️ Extend existing | Low | Low |
   | New Setting | ✅ Custom namespace | ⚠️ If needs validation | Zero | None |
   | Change Build | ❌ Needs patch | ✅ Build script patch | High | Medium |

2. **Code Location → Override Method → Maintenance Cost** (25 min)
   
   | File Location | Override Method | Merge Complexity | Maintenance Cost | Testing Burden |
   |---|---|---|---|---|
   | .claude/agents/ | Add vladks agent | Low | Zero | Low |
   | src/agents/agent-loader.ts | Patch for override support | Medium | Medium | Medium |
   | src/core/config.ts | Patch for profile support | High | High | High |
   | .swcrc | Override in vladks | Low | Zero | Low |
   | package.json scripts | Add vladks scripts | Medium | Low | Low |

3. **Feature Complexity → Build/Runtime Choice** (20 min)
   
   | Feature Complexity | Build-Time | Runtime | Recommended | Why |
   |---|---|---|---|---|
   | Profile filtering | ✅ Remove code | ✅ Skip loading | Hybrid | Best performance + flexibility |
   | Agent override | ❌ Not applicable | ✅ Load vladks first | Runtime | Zero code changes |
   | Build optimization | ✅ Compiler flags | ❌ Not applicable | Build-time | Performance |
   | Feature toggle | ⚠️ Dead code | ✅ If checks | Runtime | Easier maintenance |
   | Custom MCP server | ❌ Not applicable | ✅ Separate process | Runtime | Modularity |

4. **Conflict Risk → Resolution Pattern** (15 min)
   
   | Conflict Type | Risk Level | Auto-Resolve? | Pattern to Use | Review Needed? |
   |---|---|---|---|---|
   | New upstream file | None | ✅ Yes | Accept (add file) | ❌ No |
   | Modified doc | Low | ✅ Yes | Accept upstream | ❌ No |
   | Modified test | Low | ✅ Yes | Accept upstream | ⚠️ If test our features |
   | Modified build | Medium | ❌ No | Merge + test | ✅ Yes |
   | Modified CLAUDE.md | High | ❌ No | Extract + reapply | ✅ Yes |
   | Modified loader | High | ❌ No | Custom resolution | ✅ Yes |

**Output File**: `research/extension-pattern-decision-tree.md` (300 lines)

**Structure**:
- 4 comprehensive matrices
- Usage guide for each matrix
- Examples applying matrices to real scenarios
- Quick reference summary

---

#### Task 2.4: Anti-Pattern Documentation (30 min)

**Activities**:

1. **Document what breaks on upstream updates** (15 min)
   
   **Anti-Pattern 1: Modifying Core Files Directly**
   ```typescript
   // ❌ BAD: Modify src/core/config.ts directly
   // Will conflict on every upstream update
   
   // ✅ GOOD: Create wrapper or extend
   // vladks/config-extension.ts
   import { config as upstreamConfig } from '../src/core/config';
   export const config = {
     ...upstreamConfig,
     vladksSettings: { /* ... */ }
   };
   ```
   
   **Anti-Pattern 2: Hardcoding Paths**
   ```typescript
   // ❌ BAD: Hardcode vladks paths
   const agentsDir = '/Users/vmks/vladks/agents';
   
   // ✅ GOOD: Discover dynamically
   const agentsDir = path.resolve(process.cwd(), 'vladks', 'agents');
   ```
   
   **Anti-Pattern 3: Monkey-Patching Without Tracking**
   ```typescript
   // ❌ BAD: Patch at runtime without documentation
   AgentLoader.prototype.loadAgents = function() { /* custom */ };
   
   // ✅ GOOD: Documented patch with version tracking
   // See vladks-enhancements.md for patch details
   // Patch version: compatible with v2.5.0-alpha.131
   ```

2. **List maintenance-heavy approaches** (10 min)
   - Extensive code modifications (many files changed)
   - Deep coupling to upstream internals (breaks on refactoring)
   - No version tracking (don't know when patch breaks)
   - Manual dependency management (version mismatches)

3. **Suggest alternatives** (5 min)
   - Prefer composition over modification
   - Use wrapper patterns
   - Leverage existing extension points
   - Keep patches minimal and tracked
   - Use feature flags for toggles

**Output File**: Section in `research/zero-modification-patterns.md`

---

### Phase 3: Template & Tool Creation (4-6 hours)

**Objective**: Create production-ready templates for all extension types

#### Task 3.1: Agent Templates (1.5 hours)

**Templates to Create**:

1. **agent-template.md** - Complete skeleton (30 min)
   ```markdown
   ---
   name: template-agent
   type: category-name
   color: blue
   metadata:
     description: "Brief one-line description of what this agent does"
     capabilities:
       - "Capability 1: What it can do"
       - "Capability 2: Another capability"
       - "Capability 3: Yet another capability"
   priority: medium
   hooks:
     pre: "pre-task-hook"
     post: "post-task-hook"
   ---
   
   # Agent Name - Detailed Role Description
   
   You are a [Role Name], an expert in [domain/skill]. Your primary responsibility is [main purpose].
   
   ## Core Responsibilities
   - Responsibility 1: Description
   - Responsibility 2: Description
   - Responsibility 3: Description
   
   ## Approach
   1. **Step 1**: What to do first
   2. **Step 2**: What to do next
   3. **Step 3**: What to do last
   
   ## Capabilities
   - **Capability 1**: Detailed description of what this enables
   - **Capability 2**: Detailed description
   - **Capability 3**: Detailed description
   
   ## Quality Standards
   - Standard 1: What quality means for this agent
   - Standard 2: Another quality criterion
   - Standard 3: Yet another criterion
   
   ## Examples
   
   <example>
   Context: [Scenario description]
   user: '[User request]'
   assistant: '[How agent responds]'
   <commentary>[Why this is the right approach]</commentary>
   </example>
   
   ## Integration
   - Works with: [Related agents]
   - Produces: [Outputs for other agents]
   - Consumes: [Inputs from other agents]
   
   ## Limitations
   - Limitation 1: What this agent doesn't do
   - Limitation 2: When to use a different agent
   ```

2. **agent-override-example.md** - Override pattern (30 min)
   ```markdown
   # Overriding Existing Agent: Step-by-Step
   
   ## Scenario
   You want to customize the `coder` agent to follow vladks-specific patterns.
   
   ## Method 1: Extend via New Agent (RECOMMENDED)
   
   Create a new agent that wraps the original:
   
   ```markdown
   ---
   name: vladks-coder
   type: development
   metadata:
     description: "vladks-customized coder with additional patterns"
   ---
   
   You are the vladks coder, extending the standard coder agent with:
   - vladks file organization patterns
   - Custom error handling templates
   - Additional documentation requirements
   
   When coding, first consider the standard coder approach, then apply these customizations:
   [customizations here]
   ```
   
   ## Method 2: Override Existing (requires loader modification)
   
   1. Modify `agent-loader.ts` to scan `vladks/agents/` first
   2. Create `vladks/agents/coder.md` with same `name: coder`
   3. vladks version loads instead of upstream
   
   **Pros**: Clean override, no name changes
   **Cons**: Requires code modification, merge conflicts
   
   ## Testing Override
   ```bash
   # Verify which agent loads
   npx claude-flow agent list | grep coder
   
   # Test invocation
   claude code "use coder to write hello world"
   # Should use your override
   ```
   ```

3. **agent-category-example/** - New category (30 min)
   ```
   vladks-drafts/examples/agent-category/
   ├── README.md (explains category purpose)
   ├── agent1.md (first agent in category)
   └── agent2.md (second agent in category)
   ```

**Validation**:
- Create test agent using each template
- Verify discovery and loading
- Test agent invocation
- Confirm help text displays correctly

**Output Files**:
- `templates/agent-template.md`
- `templates/agent-override-example.md`
- `templates/agent-category-example/` (directory)

---

#### Task 3.2: Command Templates (1 hour)

**Templates to Create**:

1. **command-template.md** - Complete command (30 min)
   ```markdown
   # command-name
   
   Brief one-line description of what this command does.
   
   ## Usage
   ```bash
   npx claude-flow [namespace:]command-name [options]
   ```
   
   ## Options
   - `--option1 <value>` - Description of option1 (required)
   - `--option2 <value>` - Description of option2 (optional, default: value)
   - `--flag` - Boolean flag description
   - `--verbose` - Enable verbose output
   
   ## Examples
   
   ### Example 1: Basic usage
   ```bash
   npx claude-flow command-name --option1 value1
   ```
   
   ### Example 2: With multiple options
   ```bash
   npx claude-flow command-name \
     --option1 value1 \
     --option2 value2 \
     --flag
   ```
   
   ### Example 3: Advanced usage
   ```bash
   # With environment variables
   OPTION1=value1 npx claude-flow command-name --option2 value2
   ```
   
   ## Notes
   - Note 1: Important information
   - Note 2: Caveats or limitations
   - Note 3: Related commands
   
   ## See Also
   - `related-command` - Related functionality
   - `other-command` - Alternative approach
   ```

2. **command-namespace-example.md** - Namespaced command (30 min)
   ```markdown
   # vladks:custom-command
   
   vladks-specific custom command for [purpose].
   
   ## Usage
   ```bash
   npx claude-flow vladks:custom-command [options]
   ```
   
   ## Purpose
   This command is part of the vladks enhancement suite and provides:
   - Feature 1
   - Feature 2
   - Feature 3
   
   ## Installation
   Ensure vladks commands are in `.claude/commands/vladks/` directory.
   
   ## Options
   [Standard options format]
   
   ## Examples
   [Standard examples format]
   
   ## Implementation
   This command is implemented in `vladks/scripts/custom-command.sh`.
   See implementation for details.
   ```

**Validation**:
- Create test command using template
- Verify help text displays
- Test if command appears in listings
- Confirm examples work

**Output Files**:
- `templates/command-template.md`
- `templates/command-namespace-example.md`

---

#### Task 3.3: Hook Extension Templates (1 hour)

**Templates to Create**:

1. **hook-extension-example.sh** - Custom hook logic (30 min)
   ```bash
   #!/bin/bash
   # Custom Hook Template
   # Hook Type: [pre-task, post-task, pre-edit, post-edit, etc.]
   
   set -euo pipefail
   
   # ============================================
   # Configuration
   # ============================================
   HOOK_NAME="custom-hook"
   LOG_DIR="${LOG_DIR:-.claude-flow/logs}"
   MEMORY_DIR="${MEMORY_DIR:-.claude-flow/memory}"
   
   # ============================================
   # Logging Functions
   # ============================================
   log_info() {
       echo "[INFO] $*" | tee -a "$LOG_DIR/$HOOK_NAME.log"
   }
   
   log_error() {
       echo "[ERROR] $*" | tee -a "$LOG_DIR/$HOOK_NAME.log" >&2
   }
   
   # ============================================
   # Parse Arguments
   # ============================================
   parse_args() {
       while [[ $# -gt 0 ]]; do
           case $1 in
               --param1)
                   PARAM1="$2"
                   shift 2
                   ;;
               --param2)
                   PARAM2="$2"
                   shift 2
                   ;;
               --flag)
                   FLAG=true
                   shift
                   ;;
               *)
                   log_error "Unknown argument: $1"
                   exit 1
                   ;;
           esac
       done
   }
   
   # ============================================
   # Main Hook Logic
   # ============================================
   main() {
       log_info "Hook starting: $HOOK_NAME"
       
       # Parse arguments
       parse_args "$@"
       
       # Validate required parameters
       if [[ -z "${PARAM1:-}" ]]; then
           log_error "Missing required parameter: --param1"
           exit 1
       fi
       
       # Custom logic here
       log_info "Processing with PARAM1=$PARAM1"
       
       # Example: Store in memory
       if [[ -n "${MEMORY_KEY:-}" ]]; then
           mkdir -p "$MEMORY_DIR"
           echo "$PARAM1" > "$MEMORY_DIR/$MEMORY_KEY"
           log_info "Stored in memory: $MEMORY_KEY"
       fi
       
       # Example: Call external service
       # curl -X POST https://api.example.com/hook \
       #      -H "Content-Type: application/json" \
       #      -d "{\"event\": \"$HOOK_NAME\", \"data\": \"$PARAM1\"}"
       
       log_info "Hook completed successfully"
   }
   
   # ============================================
   # Execute
   # ============================================
   mkdir -p "$LOG_DIR"
   main "$@"
   ```

2. **hook-composition-example.sh** - Chaining hooks (30 min)
   ```bash
   #!/bin/bash
   # Hook Composition Example
   # Demonstrates chaining multiple hooks together
   
   set -euo pipefail
   
   HOOK_DIR=".claude-flow/hooks"
   
   # ============================================
   # Hook Chain: pre-task workflow
   # ============================================
   pre_task_chain() {
       local description="$1"
       local task_id="$2"
       
       # Hook 1: Log to custom system
       "$HOOK_DIR/log-to-custom-system.sh" \
           --event "task-start" \
           --description "$description" \
           --task-id "$task_id"
       
       # Hook 2: Prepare resources
       "$HOOK_DIR/prepare-resources.sh" \
           --task-id "$task_id"
       
       # Hook 3: Notify team
       "$HOOK_DIR/notify-team.sh" \
           --message "Task started: $description" \
           --task-id "$task_id"
       
       # Hook 4: Start timing
       date +%s > ".claude-flow/timing/$task_id.start"
   }
   
   # ============================================
   # Hook Chain: post-task workflow
   # ============================================
   post_task_chain() {
       local task_id="$1"
       local status="$2"
       
       # Calculate duration
       local start_time=$(cat ".claude-flow/timing/$task_id.start")
       local end_time=$(date +%s)
       local duration=$((end_time - start_time))
       
       # Hook 1: Record metrics
       "$HOOK_DIR/record-metrics.sh" \
           --task-id "$task_id" \
           --duration "$duration" \
           --status "$status"
       
       # Hook 2: Generate report
       "$HOOK_DIR/generate-report.sh" \
           --task-id "$task_id" \
           --duration "$duration"
       
       # Hook 3: Cleanup resources
       "$HOOK_DIR/cleanup-resources.sh" \
           --task-id "$task_id"
       
       # Hook 4: Notify completion
       "$HOOK_DIR/notify-team.sh" \
           --message "Task completed: $task_id ($duration seconds)" \
           --status "$status"
   }
   
   # ============================================
   # Main
   # ============================================
   case "${1:-}" in
       pre-task)
           pre_task_chain "$2" "$3"
           ;;
       post-task)
           post_task_chain "$2" "$3"
           ;;
       *)
           echo "Usage: $0 {pre-task|post-task} <args>"
           exit 1
           ;;
   esac
   ```

**Validation**:
- Test hooks with sample parameters
- Verify logging works
- Test error handling
- Test hook chaining
- Verify memory integration

**Output Files**:
- `templates/hook-extension-example.sh`
- `templates/hook-composition-example.sh`

---

(Continuing in next message due to length...)
