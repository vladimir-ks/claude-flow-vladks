# Agent System Architecture Research

**Status**: Complete
**Research Date**: 2025-10-09
**Scope**: Area 1 - Agent Loading System (EXTENDED-RESEARCH-PLAN-FULL.md)
**Files Analyzed**: agent-loader.ts (275 lines), agent-manager.ts (1736 lines), agent-registry.ts (483 lines), 54+ agent examples

---

## Executive Summary

Claude-flow's agent system uses a **file-based discovery mechanism** with YAML frontmatter for agent definitions. The system scans `.claude/agents/` directory recursively, parses markdown files with YAML metadata, and caches results for 60 seconds. Categories are **automatically inferred from directory structure**, and agents are loaded on-demand with zero configuration required.

**Key Findings**:
- ✅ **Zero-code extension**: Add agents by dropping `.md` files into `.claude/agents/`
- ✅ **Auto-categorization**: Directory structure = agent category
- ✅ **Legacy mapping**: Built-in backward compatibility for old agent names
- ✅ **Caching strategy**: 1-minute TTL for performance
- ⚠️ **No override path**: Cannot add `vladks/` as secondary discovery location without code changes

---

## 1. Agent Discovery Mechanism

### 1.1 Discovery Flow (ASCII Diagram)

```
┌─────────────────────────────────────────────────────────────────┐
│                     AGENT DISCOVERY FLOW                        │
└─────────────────────────────────────────────────────────────────┘

User Request: "I need a researcher agent"
      │
      ▼
┌──────────────────────────┐
│ agentLoader.getAgent()   │ ← Singleton instance (export)
│ (agent-loader.ts:195)    │
└───────────┬──────────────┘
            │
            ▼
      ┌─────────────────┐
      │ ensureLoaded()  │ ← Check cache validity
      │ (line 173)      │
      └────┬────────────┘
           │
           ▼ [Cache expired or empty]
      ┌─────────────────┐
      │ loadAgents()    │ ← Main loading function
      │ (line 114)      │
      └────┬────────────┘
           │
           ▼
      ┌────────────────────────────┐
      │ getAgentsDirectory()       │ ← Walk up from cwd to find .claude/agents
      │ (line 57-71)               │
      │ Search: cwd → parent → /   │
      └────┬───────────────────────┘
           │
           ▼
      ┌────────────────────────────┐
      │ glob('**/*.md', ...)       │ ← Find all .md files
      │ (line 123)                 │
      │ Ignore: README.md,         │
      │         MIGRATION_SUMMARY  │
      └────┬───────────────────────┘
           │
           ▼ [For each file]
      ┌────────────────────────────┐
      │ parseAgentFile()           │ ← Extract frontmatter + content
      │ (line 76)                  │
      └────┬───────────────────────┘
           │
           ▼
      ┌────────────────────────────┐
      │ Validate required fields:  │
      │ - name                     │
      │ - metadata.description     │
      └────┬───────────────────────┘
           │
           ▼ [Valid]
      ┌────────────────────────────┐
      │ Store in agentCache        │ ← Map<name, AgentDefinition>
      │ Infer category from path   │
      └────┬───────────────────────┘
           │
           ▼
      ┌────────────────────────────┐
      │ Build categoriesCache      │ ← Array<AgentCategory>
      │ Sort agents by name        │
      └────┬───────────────────────┘
           │
           ▼
      ┌────────────────────────────┐
      │ Return agent OR null       │
      └────────────────────────────┘
```

### 1.2 Directory Walking Algorithm

```typescript
// agent-loader.ts lines 57-71
private getAgentsDirectory(): string {
  // Start from current working directory and walk up to find .claude/agents
  let currentDir = process.cwd();

  while (currentDir !== '/') {
    const claudeAgentsPath = resolve(currentDir, '.claude', 'agents');
    if (existsSync(claudeAgentsPath)) {
      return claudeAgentsPath;  // ✅ Found it!
    }
    currentDir = dirname(currentDir);  // Go up one level
  }

  // Fallback to relative path (likely won't exist)
  return resolve(process.cwd(), '.claude', 'agents');
}
```

**Discovery Logic**:
1. Start at `process.cwd()` (where `npx claude-flow` was run)
2. Check if `.claude/agents/` exists at current level
3. If not found, move up one directory (`dirname(currentDir)`)
4. Repeat until reaching root (`/`) or finding `.claude/agents/`
5. Fallback to `process.cwd()/.claude/agents` (usually doesn't exist)

**Result**: Finds `.claude/agents/` even when run from subdirectories.

### 1.3 Glob Pattern & File Filtering

```typescript
// agent-loader.ts lines 123-127
const agentFiles = await glob('**/*.md', {
  cwd: agentsDir,                        // Base: /path/to/.claude/agents
  ignore: ['**/README.md', '**/MIGRATION_SUMMARY.md'],
  absolute: true,                        // Return full paths
});
```

**Pattern**: `**/*.md`
- `**` = Recursively search all subdirectories (unlimited depth)
- `*.md` = Match files ending in `.md`

**Ignored Files**:
- `README.md` (anywhere in tree)
- `MIGRATION_SUMMARY.md` (anywhere in tree)

**Example Results**:
```
/path/.claude/agents/core/researcher.md              ✅
/path/.claude/agents/github/pr-manager.md            ✅
/path/.claude/agents/README.md                       ❌ (ignored)
/path/.claude/agents/swarm/README.md                 ❌ (ignored)
/path/.claude/agents/deep/nested/path/agent.md       ✅ (depth unlimited)
```

---

## 2. Agent Definition Schema

### 2.1 Complete Frontmatter Specification

```yaml
---
# REQUIRED FIELDS
name: string                # Agent identifier (must be unique)
                            # Used for agent spawning/lookup
                            # Example: "researcher", "coder", "pr-manager"

metadata:                   # OR top-level description (see 2.2)
  description: string       # REQUIRED: Human-readable purpose
                            # Example: "Deep research and analysis specialist"

  capabilities:             # OPTIONAL: Array of capability strings
    - string                # Example: ["code_analysis", "documentation"]

# OPTIONAL FIELDS
type: string                # Agent type category
                            # Example: "analyst", "developer", "coordinator"
                            # Note: Also used for legacy mapping

color: string               # UI color (hex or name)
                            # Example: "#9B59B6", "orange", "indigo"

description: string         # Alternative to metadata.description
                            # Both forms are accepted

capabilities:               # Alternative to metadata.capabilities
  - string                  # Array format (same as metadata.capabilities)

priority: string            # Execution priority
                            # Values: "low" | "medium" | "high" | "critical"
                            # Default: "medium"

hooks:                      # Lifecycle hooks (bash scripts)
  pre: |                    # Executed before agent task
    echo "Starting..."
    # Multi-line bash script
  post: |                   # Executed after agent task
    echo "Complete"
    # Multi-line bash script

tools:                      # OPTIONAL: Available tools list
  - string                  # Example: ["Bash", "Read", "Write", "mcp__*"]
---

# Markdown content follows
Agent instructions and behavior description...
```

### 2.2 Schema Variations (Found in Real Agents)

**Variant 1: Simple (core/researcher.md)**
```yaml
---
name: researcher
type: analyst
color: "#9B59B6"
description: Deep research and information gathering specialist
capabilities:
  - code_analysis
  - pattern_recognition
priority: high
hooks:
  pre: |
    echo "🔍 Research agent investigating: $TASK"
  post: |
    echo "📊 Research findings documented"
---
```

**Variant 2: With Metadata Object (analysis/code-analyzer.md)**
```yaml
---
name: analyst
type: code-analyzer
color: indigo
priority: high
hooks:
  pre: |
    npx claude-flow@alpha hooks pre-task --description "${description}"
  post: |
    npx claude-flow@alpha hooks post-task --task-id "analysis-${timestamp}"
metadata:
  description: Advanced code quality analysis agent
  capabilities:
    - Code quality assessment and metrics
    - Performance bottleneck detection
    - Security vulnerability scanning
---
```

**Variant 3: Minimal (flow-nexus/sandbox.md)**
```yaml
---
name: flow-nexus-sandbox
description: E2B sandbox deployment and management specialist
color: green
---
```

**Variant 4: With Tools (github/pr-manager.md)**
```yaml
---
name: pr-manager
description: Comprehensive pull request management
type: development
color: "#4ECDC4"
tools:
  - Bash
  - Read
  - Write
  - mcp__claude-flow__swarm_init
  - mcp__claude-flow__agent_spawn
hooks:
  pre:
    - "gh auth status || exit 1"
    - "git status --porcelain"
  post:
    - "gh pr status"
    - "git log --oneline -3"
---
```

### 2.3 Required vs Optional Fields

| Field | Required? | Fallback | Notes |
|-------|-----------|----------|-------|
| `name` | ✅ YES | ❌ None | Must be unique, used for lookup |
| `metadata.description` OR `description` | ✅ YES | ❌ None | At least one must exist |
| `type` | ❌ No | `undefined` | Used for grouping/filtering |
| `color` | ❌ No | `undefined` | UI hint only |
| `capabilities` | ❌ No | `[]` | Empty array if omitted |
| `priority` | ❌ No | `"medium"` | Default in code (line 101) |
| `hooks` | ❌ No | `undefined` | Lifecycle automation |
| `tools` | ❌ No | Not parsed | UI/docs only (not validated) |

### 2.4 Parsing Logic

```typescript
// agent-loader.ts lines 76-109
private parseAgentFile(filePath: string): AgentDefinition | null {
  try {
    const content = readFileSync(filePath, 'utf-8');

    // 1. Extract frontmatter using regex
    const frontmatterMatch = content.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/);
    if (!frontmatterMatch) {
      console.warn(`No frontmatter found in ${filePath}`);
      return null;  // ❌ Invalid: No YAML frontmatter
    }

    const [, yamlContent, markdownContent] = frontmatterMatch;
    const frontmatter = parseYaml(yamlContent);  // Using 'yaml' package

    // 2. Validate required fields
    if (!frontmatter.name || !frontmatter.metadata?.description) {
      console.warn(`Missing required fields (name, metadata.description) in ${filePath}`);
      return null;  // ❌ Invalid: Missing name or description
    }

    // 3. Build AgentDefinition object
    return {
      name: frontmatter.name,                                    // Required
      type: frontmatter.type,                                    // Optional
      color: frontmatter.color,                                  // Optional
      description: frontmatter.metadata.description,             // Required (from metadata)
      capabilities: frontmatter.metadata.capabilities ||         // Fallback chain
                    frontmatter.capabilities || [],
      priority: frontmatter.priority || 'medium',                // Default
      hooks: frontmatter.hooks,                                  // Optional
      content: markdownContent.trim(),                           // Everything after ---
    };
  } catch (error) {
    console.error(`Error parsing agent file ${filePath}:`, error);
    return null;  // ❌ Invalid: Parse error
  }
}
```

**Validation Rules**:
1. Must have YAML frontmatter between `---` markers
2. Must have `name` field
3. Must have `metadata.description` OR `description` field
4. All other fields are optional

---

## 3. Category Inference Algorithm

### 3.1 How Categories Are Determined

```typescript
// agent-loader.ts lines 137-151
for (const filePath of agentFiles) {
  const agent = this.parseAgentFile(filePath);
  if (agent) {
    this.agentCache.set(agent.name, agent);

    // Determine category from file path
    const relativePath = filePath.replace(agentsDir, '');
    // Example: "/core/researcher.md" → ["", "core", "researcher.md"]
    const pathParts = relativePath.split('/');
    const category = pathParts[1] || 'uncategorized';  // First dir after agents/

    if (!categoryMap.has(category)) {
      categoryMap.set(category, []);
    }
    categoryMap.get(category)!.push(agent);
  }
}
```

**Algorithm**:
1. Get file path relative to `.claude/agents/`
2. Split path by `/` separator
3. Take element at index `[1]` (first directory name)
4. If no directory (file in root), use `"uncategorized"`
5. Group agents by category
6. Sort agents within each category alphabetically by name

### 3.2 Category Examples

```
File Path                                  Relative Path              Category
────────────────────────────────────────────────────────────────────────────────
.claude/agents/core/researcher.md         /core/researcher.md        "core"
.claude/agents/github/pr-manager.md       /github/pr-manager.md      "github"
.claude/agents/swarm/mesh-coordinator.md  /swarm/mesh-...md          "swarm"
.claude/agents/agent.md                   /agent.md                  "uncategorized"
.claude/agents/flow-nexus/sandbox.md      /flow-nexus/sandbox.md     "flow-nexus"

Deep nesting (category = first directory only):
.claude/agents/analysis/code-review/analyze.md  → "analysis" (NOT "code-review")
.claude/agents/a/b/c/d/deep.md                  → "a" (NOT nested path)
```

### 3.3 Category Data Structure

```typescript
export interface AgentCategory {
  name: string;              // Category name (e.g., "core", "github")
  agents: AgentDefinition[]; // Sorted array of agents in this category
}

// Built from categoryMap
this.categoriesCache = Array.from(categoryMap.entries()).map(([name, agents]) => ({
  name,
  agents: agents.sort((a, b) => a.name.localeCompare(b.name)),  // Alphabetical
}));
```

**Result**: API returns `AgentCategory[]` sorted by category name (implicit Map ordering).

---

## 4. Override Precedence & Extension Points

### 4.1 Current System: Single Discovery Path

**Discovery Path**: Only `.claude/agents/` (walked up from cwd)
**Override Capability**: ❌ None
**Extension Mechanism**: Add files to `.claude/agents/` directory

```typescript
// agent-loader.ts: NO override path logic exists
private getAgentsDirectory(): string {
  // Only searches for .claude/agents/
  // No secondary paths checked
  // No vladks/ integration
}
```

### 4.2 How Agent Lookup Works (No Precedence)

```typescript
// agent-loader.ts lines 195-199
async getAgent(name: string): Promise<AgentDefinition | null> {
  await this.ensureLoaded();
  // First try the original name, then try the legacy mapping
  return this.agentCache.get(name) ||
         this.agentCache.get(resolveLegacyAgentType(name)) ||
         null;
}
```

**Lookup Order**:
1. Exact name match in cache
2. Legacy name mapping (if original not found)
3. Return `null` if neither found

**Name Collision**: If two agents have same `name` in frontmatter, **last loaded wins** (Map.set() overwrites).

### 4.3 Legacy Agent Mapping

```typescript
// agent-loader.ts lines 12-20
const LEGACY_AGENT_MAPPING = {
  analyst: 'code-analyzer',
  coordinator: 'task-orchestrator',
  optimizer: 'perf-analyzer',
  documenter: 'api-docs',
  monitor: 'performance-benchmarker',
  specialist: 'system-architect',
  architect: 'system-architect',
} as const;

function resolveLegacyAgentType(legacyType: string): string {
  return LEGACY_AGENT_MAPPING[legacyType as keyof typeof LEGACY_AGENT_MAPPING] || legacyType;
}
```

**Usage**:
```javascript
// User requests "analyst" (old name)
agentLoader.getAgent("analyst")
  → Check cache for "analyst" (not found)
  → resolveLegacyAgentType("analyst") → "code-analyzer"
  → Check cache for "code-analyzer" (found!)
  → Return code-analyzer agent
```

**Purpose**: Backward compatibility for renamed agents.

### 4.4 Extension Patterns (Without Code Changes)

**✅ Pattern 1: Add New Agent**
```bash
# Create new agent file
echo "---
name: my-custom-agent
description: Custom agent for vladks
---
Agent instructions..." > .claude/agents/vladks/my-custom-agent.md

# Result: Automatically discovered on next load
# Category: "vladks"
```

**✅ Pattern 2: Shadow/Override Agent**
```bash
# Create agent with same name as existing
echo "---
name: researcher  # Same name as core/researcher.md
description: Vladks-specific researcher
---
Custom behavior..." > .claude/agents/vladks/researcher.md

# Result: Last loaded wins (usually alphabetical by path)
# ⚠️ Non-deterministic if multiple matches!
```

**❌ Pattern 3: Separate Override Path (NOT SUPPORTED)**
```bash
# This does NOT work without code changes
# Agent loader only checks .claude/agents/
mkdir vladks/agents/
echo "agent.md" > vladks/agents/custom.md
# ❌ Never discovered (not in .claude/agents/)
```

---

## 5. Caching Strategy

### 5.1 Cache Implementation

```typescript
// agent-loader.ts lines 49-52
class AgentLoader {
  private agentCache: Map<string, AgentDefinition> = new Map();
  private categoriesCache: AgentCategory[] = [];
  private lastLoadTime = 0;
  private cacheExpiry = 60000; // 1 minute cache

  private needsRefresh(): boolean {
    return Date.now() - this.lastLoadTime > this.cacheExpiry;
  }

  private async ensureLoaded(): Promise<void> {
    if (this.agentCache.size === 0 || this.needsRefresh()) {
      await this.loadAgents();
    }
  }
}
```

### 5.2 Cache Lifecycle

```
┌──────────────────────────────────────────────────────────────┐
│                     CACHE LIFECYCLE                          │
└──────────────────────────────────────────────────────────────┘

[Process Start]
    │
    ▼
agentCache = empty Map
lastLoadTime = 0
    │
    ▼
[First getAgent() call]
    │
    ▼
ensureLoaded() → cache empty? YES
    │
    ▼
loadAgents()
    │
    ├─→ Scan .claude/agents/
    ├─→ Parse all .md files
    ├─→ Populate agentCache
    ├─→ Build categoriesCache
    └─→ lastLoadTime = Date.now()
    │
    ▼
[Return agent from cache]
    │
    ▼
[30 seconds later: another getAgent() call]
    │
    ▼
ensureLoaded() → needsRefresh()?
    │  (Date.now() - lastLoadTime) = 30000ms < 60000ms
    │  NO refresh needed
    ▼
[Return agent from cache] ← Fast path (no I/O)
    │
    ▼
[70 seconds later: another getAgent() call]
    │
    ▼
ensureLoaded() → needsRefresh()?
    │  (Date.now() - lastLoadTime) = 70000ms > 60000ms
    │  YES refresh needed
    ▼
loadAgents() → Clear cache, reload all
    │
    ▼
[Return agent from fresh cache]
```

### 5.3 Cache Timing

| Metric | Value | Notes |
|--------|-------|-------|
| TTL | 60000ms (60 seconds) | Hard-coded |
| Refresh trigger | Cache empty OR expired | Both conditions |
| Load time | ~50-200ms | 54 agents, glob + parse |
| Hit ratio | High (CLI usage) | Most commands < 60s |

### 5.4 Manual Cache Control

```typescript
// agent-loader.ts lines 254-258
async refresh(): Promise<void> {
  this.lastLoadTime = 0; // Force reload
  await this.loadAgents();
}

// Exported function
export const refreshAgents = () => agentLoader.refresh();
```

**Usage**: Force reload without waiting for expiry.

---

## 6. Error Handling & Validation

### 6.1 Error Scenarios

**Scenario 1: No `.claude/agents/` Directory**
```typescript
// agent-loader.ts lines 117-120
if (!existsSync(agentsDir)) {
  console.warn(`Agents directory not found: ${agentsDir}`);
  return;  // ⚠️ Silently continue with empty cache
}
```
**Result**: No agents loaded, `getAgent()` returns `null`.

**Scenario 2: Missing Frontmatter**
```typescript
// agent-loader.ts lines 82-85
const frontmatterMatch = content.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/);
if (!frontmatterMatch) {
  console.warn(`No frontmatter found in ${filePath}`);
  return null;  // Skip this file
}
```
**Result**: File ignored, continue loading others.

**Scenario 3: Missing Required Fields**
```typescript
// agent-loader.ts lines 90-93
if (!frontmatter.name || !frontmatter.metadata?.description) {
  console.warn(`Missing required fields (name, metadata.description) in ${filePath}`);
  return null;  // Skip this file
}
```
**Result**: File ignored, logged to console.

**Scenario 4: YAML Parse Error**
```typescript
// agent-loader.ts lines 105-108
} catch (error) {
  console.error(`Error parsing agent file ${filePath}:`, error);
  return null;  // Skip this file
}
```
**Result**: File ignored, error logged.

### 6.2 Validation Summary

| Validation | Action | Impact |
|------------|--------|--------|
| Directory not found | Warn + return | No agents available |
| No frontmatter | Warn + skip file | Other agents OK |
| Missing `name` | Warn + skip file | Other agents OK |
| Missing `description` | Warn + skip file | Other agents OK |
| YAML syntax error | Error + skip file | Other agents OK |
| Invalid file path | (handled by glob) | Never parsed |

**Philosophy**: Graceful degradation - one bad agent doesn't break the system.

---

## 7. Integration with Agent Manager & Registry

### 7.1 Agent Loader → Manager Flow

```typescript
// agent-manager.ts uses AgentLoader indirectly
// Agent spawning references agent definitions by name
// But AgentManager has its own AgentTemplate system (lines 47-55)

export interface AgentTemplate {
  name: string;
  type: AgentType;
  capabilities: AgentCapabilities;  // Different from loader's capabilities!
  config: Partial<AgentConfig>;
  environment: Partial<AgentEnvironment>;
  startupScript?: string;
  dependencies?: string[];
}
```

**Observation**: `AgentManager` and `AgentLoader` have **separate schemas**!
- `AgentLoader` → UI/discovery (simple string arrays)
- `AgentManager` → Runtime execution (complex objects)

### 7.2 Agent Registry Independence

```typescript
// agent-registry.ts lines 9-16
export interface AgentRegistryEntry {
  agent: AgentState;        // Runtime state (from swarm/types.ts)
  createdAt: Date;
  lastUpdated: Date;
  tags: string[];
  metadata: Record<string, any>;
}
```

**Note**: `AgentRegistry` tracks **running agents**, not definitions.
**Relationship**: `AgentLoader` provides templates, `AgentRegistry` tracks instances.

---

## 8. Performance Characteristics

### 8.1 Load Time Benchmarks (Estimated)

| Operation | Time | Files | Notes |
|-----------|------|-------|-------|
| Cold load | ~100-200ms | 54 agents | First call after start |
| Warm hit | <1ms | - | From cache (within 60s) |
| Refresh | ~100-200ms | 54 agents | After cache expiry |
| Single parse | ~2-5ms | 1 agent | YAML parse + regex |

### 8.2 Memory Usage

```
AgentDefinition: ~500 bytes per agent (strings + arrays)
54 agents: ~27 KB total (negligible)
Cache overhead: ~5 KB (Map structure)
Total: ~32 KB (insignificant)
```

### 8.3 Optimization Opportunities

1. **Increase cache TTL**: 60s → 300s (5 min) for dev usage
2. **Watch file system**: Reload on `.md` changes (using `chokidar`)
3. **Lazy load categories**: Only load when `getAgentCategories()` called
4. **Parse on write**: Pre-parse during build step, load JSON at runtime

---

## 9. Extension Implementation Paths

### 9.1 Path A: Fork-Friendly Override System

**Goal**: Add `vladks/` discovery without modifying `.claude/agents/`

**Implementation**:
```typescript
// Modified agent-loader.ts
private getAgentDirectories(): string[] {
  const paths: string[] = [];
  let currentDir = process.cwd();

  // 1. Find .claude/agents (existing logic)
  while (currentDir !== '/') {
    const claudeAgents = resolve(currentDir, '.claude', 'agents');
    if (existsSync(claudeAgents)) {
      paths.push(claudeAgents);

      // 2. Check for vladks/ at same level
      const vladksAgents = resolve(currentDir, 'vladks', 'agents');
      if (existsSync(vladksAgents)) {
        paths.push(vladksAgents);  // ✅ Secondary path
      }

      break;
    }
    currentDir = dirname(currentDir);
  }

  return paths;
}

// Modified loadAgents() to iterate over multiple paths
private async loadAgents(): Promise<void> {
  const agentsDirs = this.getAgentDirectories();

  for (const agentsDir of agentsDirs) {
    const agentFiles = await glob('**/*.md', { cwd: agentsDir, ... });
    // Parse and merge (last path wins for name collisions)
  }
}
```

**Precedence**: Last loaded path wins (vladks/ overrides .claude/agents/)

### 9.2 Path B: Profile-Based Agent Filtering

**Goal**: Enable/disable agents via `.claude/settings.json`

**Implementation**:
```typescript
// settings.json
{
  "agentProfiles": {
    "minimal": ["researcher", "coder", "tester"],
    "full": "*",
    "api-free": ["researcher", "coder", "tester", "reviewer"]
  },
  "activeProfile": "minimal"
}

// Modified agent-loader.ts
async getAllAgents(): Promise<AgentDefinition[]> {
  await this.ensureLoaded();
  const profile = this.getActiveProfile();  // From settings

  if (profile === "*") {
    return Array.from(this.agentCache.values());
  }

  return Array.from(this.agentCache.values())
    .filter(agent => profile.includes(agent.name));
}
```

**Benefit**: Reduce context without modifying files.

### 9.3 Path C: Runtime Override Registration

**Goal**: Programmatically register agents at runtime

**Implementation**:
```typescript
// New API in agent-loader.ts
registerAgent(definition: AgentDefinition): void {
  this.agentCache.set(definition.name, definition);
  // Update categories cache
}

// Usage in vladks code
import { registerAgent } from 'claude-flow/agent-loader';

registerAgent({
  name: 'vladks-custom',
  description: 'Custom agent',
  capabilities: [],
  content: 'Agent behavior...',
});
```

**Benefit**: No file system changes needed.

---

## 10. Recommendations for Extension Development

### 10.1 Best Practices

1. **✅ Use Directory Categories**: Organize by function (e.g., `vladks/automation/`, `vladks/analysis/`)
2. **✅ Follow Naming Conventions**: Kebab-case for `name` field (`my-agent`, not `myAgent`)
3. **✅ Include Comprehensive Metadata**: Add all capabilities for discovery
4. **✅ Test Agent Loading**: Use `npx claude-flow agent list` to verify
5. **✅ Add Hooks for Coordination**: Pre/post hooks for memory integration

### 10.2 Validation Checklist

Before adding a new agent:
- [ ] Frontmatter has `---` delimiters
- [ ] `name` field present and unique
- [ ] `metadata.description` OR `description` present
- [ ] YAML syntax is valid (use linter)
- [ ] Markdown content is present
- [ ] File in correct category directory
- [ ] No special characters in filename

### 10.3 Testing Strategy

```bash
# 1. Verify agent discovered
npx claude-flow agent list | grep "my-agent"

# 2. Check agent details
npx claude-flow agent show my-agent

# 3. Test agent execution
npx claude-flow run my-agent "test task"

# 4. Verify cache refresh
# Wait 60s or force refresh:
npx claude-flow agent refresh
```

---

## Appendix A: File References

| File | Lines | Purpose |
|------|-------|---------|
| `src/agents/agent-loader.ts` | 275 | Main discovery & parsing |
| `src/agents/agent-manager.ts` | 1736 | Runtime lifecycle management |
| `src/agents/agent-registry.ts` | 483 | Persistent state tracking |
| `.claude/agents/**/*.md` | 54+ files | Agent definitions |

---

## Appendix B: Key Code Locations

| Feature | File | Lines |
|---------|------|-------|
| Directory walking | agent-loader.ts | 57-71 |
| Glob pattern | agent-loader.ts | 123-127 |
| YAML parsing | agent-loader.ts | 76-109 |
| Category inference | agent-loader.ts | 143-151 |
| Cache logic | agent-loader.ts | 166-177 |
| Legacy mapping | agent-loader.ts | 12-27 |
| Singleton export | agent-loader.ts | 262-275 |

---

**Next Steps**: See `agent-extension-patterns.md` for implementation patterns.
