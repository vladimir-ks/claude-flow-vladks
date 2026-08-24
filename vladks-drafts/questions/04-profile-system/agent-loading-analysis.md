# Agent Loading Mechanism Analysis

**Investigation**: 04-profile-system
**Date**: 2025-10-08
**Source**: `src/agents/agent-loader.ts`

---

## 🎯 Key Findings

### How Agents Are Loaded

**1. Directory-Based Discovery**
```typescript
// Scans .claude/agents/ directory
private getAgentsDirectory(): string {
  // Walks up from cwd to find .claude/agents
  let currentDir = process.cwd();
  while (currentDir !== '/') {
    const claudeAgentsPath = resolve(currentDir, '.claude', 'agents');
    if (existsSync(claudeAgentsPath)) {
      return claudeAgentsPath;
    }
    currentDir = dirname(currentDir);
  }
  return resolve(process.cwd(), '.claude', 'agents');
}
```

**2. Glob-Based File Discovery**
```typescript
// Finds all .md files in agents directory
const agentFiles = await glob('**/*.md', {
  cwd: agentsDir,
  ignore: ['**/README.md', '**/MIGRATION_SUMMARY.md'],
  absolute: true,
});
```

**3. Frontmatter Parsing**
Each agent is a markdown file with YAML frontmatter:
```yaml
---
name: coder
type: implementation
color: blue
metadata:
  description: "Implementation specialist"
  capabilities: ["coding", "debugging"]
priority: high
hooks:
  pre: "pre-task-hook"
  post: "post-task-hook"
---
# Agent content here...
```

### When Agents Are Loaded

**Lazy Loading with Caching:**
```typescript
private cacheExpiry = 60000; // 1 minute cache

private async ensureLoaded(): Promise<void> {
  if (this.agentCache.size === 0 || this.needsRefresh()) {
    await this.loadAgents();
  }
}
```

- **Initial Load**: First call to any agent function
- **Cache Duration**: 60 seconds
- **Auto-Refresh**: If cache expired or empty
- **Manual Refresh**: Via `agentLoader.refresh()`

---

## 🔧 Extension Points for Profile System

### 1. Filter Agents by Profile (Recommended Approach)

**Option A: Extend AgentLoader Class**
```typescript
// Add to agent-loader.ts
export interface ProfileConfig {
  enabledAgents?: string[];
  disabledAgents?: string[];
  categories?: string[];
}

class AgentLoader {
  private profileConfig: ProfileConfig | null = null;

  setProfile(config: ProfileConfig): void {
    this.profileConfig = config;
    this.refresh(); // Reload with new filter
  }

  private async loadAgents(): Promise<void> {
    // ... existing code ...

    for (const filePath of agentFiles) {
      const agent = this.parseAgentFile(filePath);
      if (agent && this.isAgentEnabled(agent)) {
        this.agentCache.set(agent.name, agent);
      }
    }
  }

  private isAgentEnabled(agent: AgentDefinition): boolean {
    if (!this.profileConfig) return true;

    // Whitelist approach
    if (this.profileConfig.enabledAgents) {
      return this.profileConfig.enabledAgents.includes(agent.name);
    }

    // Blacklist approach
    if (this.profileConfig.disabledAgents) {
      return !this.profileConfig.disabledAgents.includes(agent.name);
    }

    return true;
  }
}
```

**Option B: Environment Variable Filter**
```bash
# Set enabled agents via env var
export CLAUDE_FLOW_ENABLED_AGENTS="coder,tester,reviewer"

# In agent-loader.ts
private getEnabledAgents(): string[] | null {
  const env = process.env.CLAUDE_FLOW_ENABLED_AGENTS;
  return env ? env.split(',') : null;
}
```

### 2. Profile-Based Agent Directory

**Option C: Multiple Agent Directories**
```typescript
// Support multiple agent directories
private getAgentsDirectories(): string[] {
  const profile = process.env.CLAUDE_FLOW_PROFILE || 'default';

  return [
    `.claude/agents`,           // Core agents (always loaded)
    `.claude/agents/${profile}`, // Profile-specific agents
    `vladks/agents`,             // Custom vladks agents
  ].filter(existsSync);
}
```

---

## 📋 Key Interfaces

### AgentDefinition
```typescript
export interface AgentDefinition {
  name: string;               // Agent identifier
  type?: string;              // Agent type/category
  color?: string;             // UI color
  description: string;        // What agent does
  capabilities?: string[];    // Agent capabilities
  priority?: 'low' | 'medium' | 'high' | 'critical';
  hooks?: {
    pre?: string;             // Pre-task hook
    post?: string;            // Post-task hook
  };
  content?: string;           // Markdown content
}
```

### AgentCategory
```typescript
export interface AgentCategory {
  name: string;               // Category name (from directory structure)
  agents: AgentDefinition[];  // Agents in this category
}
```

---

## 🎯 Profile Integration Recommendations

### For MCP Profile System

**Agents are NOT loaded via MCP** - they're loaded by claude-flow itself. The profile system should focus on:

1. **MCP Tool Groups** (primary optimization)
   - 60-89% context savings
   - Already analyzed in Investigation 07

2. **Agent Filtering** (secondary optimization)
   - Minor additional savings (~2.8k tokens for custom agents)
   - Can be added later
   - Use environment variables or config file

### Current Agent Context Cost

From `/context` reports:
```
Custom agents: 2.8k tokens (1.4%)
```

**Analysis**:
- Agents already have minimal context impact
- MCP tools (132.9k) are the real optimization target
- Agent filtering is nice-to-have, not critical

---

## ✅ Conclusions

### Agent Loading is Well-Designed
1. ✅ Clean separation (file-based definitions)
2. ✅ Lazy loading with caching
3. ✅ Easy to extend for filtering
4. ✅ Directory-based organization

### Profile System Integration
**Recommendation**:
- **Phase 1**: Focus on MCP tool groups (Investigation 07)
- **Phase 2**: Add agent filtering if needed (low priority)
- **Method**: Environment variable or config file filter

### No Upstream Modification Needed
- Agent loader can be extended via configuration
- No need to fork or modify `agent-loader.ts`
- Use environment variables or external config

---

**Analysis Complete**: 2025-10-08
**Impact**: Low priority (agents are 1.4% of context)
**Recommendation**: Defer agent filtering until after MCP optimization
