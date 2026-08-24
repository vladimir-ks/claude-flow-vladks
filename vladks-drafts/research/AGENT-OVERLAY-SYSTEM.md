# Agent Overlay System - Flexible Per-Project Customization

## Executive Summary

The Agent Overlay System enables per-project agent customization without modifying the core claude-flow repository. Users can add custom agents, override upstream agents, disable specific agents, and create project-specific profiles—all while maintaining compatibility with upstream updates.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    Agent Loading Priority                    │
│                                                               │
│  1. Project Override (.claude/agents-override/*)             │
│                        ↓                                      │
│  2. Project Custom (.claude/agents-custom/*)                 │
│                        ↓                                      │
│  3. Upstream Core (.claude/agents/*)                         │
│                        ↓                                      │
│  4. Profile Filter (profiles/*.json)                         │
│                        ↓                                      │
│  5. Final Agent Set                                          │
└─────────────────────────────────────────────────────────────┘
```

## Directory Structure

### Recommended Layout

```
.claude/
├── agents/                    # Upstream agents (DO NOT MODIFY)
│   ├── core/
│   ├── consensus/
│   ├── swarm/
│   └── ...
│
├── agents-custom/             # User-created custom agents
│   ├── documentation-writer.md
│   ├── api-doc-generator.md
│   └── custom-reviewer.md
│
├── agents-override/           # Modified versions of upstream agents
│   ├── coder.md              # Override core/coder.md
│   └── tester.md             # Override core/tester.md
│
└── profiles/                  # Agent loading profiles
    ├── default.json          # Default agent set
    ├── frontend.json         # Frontend project profile
    ├── backend.json          # Backend/API profile
    ├── data-science.json     # ML/Data projects
    └── minimal.json          # Minimal agent set
```

### Git Configuration

```bash
# Add to .gitignore (project-level)
.claude/agents-custom/
.claude/agents-override/
.claude/profiles/*.local.json

# Add to .git/info/exclude (user-level, not committed)
.claude/agents-custom/
.claude/agents-override/
```

### Skip-Worktree for Safety

```bash
# Prevent accidental commits of custom directories
git update-index --skip-worktree .claude/agents-custom/**
git update-index --skip-worktree .claude/agents-override/**
```

## Profile System

### Profile JSON Schema

```json
{
  "$schema": "https://claude-flow.dev/schemas/agent-profile.json",
  "version": "1.0.0",
  "name": "frontend-react",
  "description": "Optimized for React/TypeScript frontend development",
  "extends": "default",

  "agents": {
    "include": [
      "coder",
      "reviewer",
      "tester",
      "mobile-dev",
      "api-docs"
    ],

    "exclude": [
      "byzantine-coordinator",
      "raft-manager",
      "gossip-coordinator",
      "quorum-manager",
      "ml-developer"
    ],

    "override": {
      "coder": "agents-override/coder-react.md",
      "tester": "agents-override/tester-jest.md"
    },

    "custom": {
      "storybook-generator": "agents-custom/storybook-generator.md",
      "component-documenter": "agents-custom/component-docs.md"
    }
  },

  "context": {
    "framework": "react",
    "language": "typescript",
    "testFramework": "jest",
    "maxAgents": 5,
    "topology": "mesh"
  },

  "metadata": {
    "author": "your-name",
    "created": "2024-01-15",
    "lastModified": "2024-01-20"
  }
}
```

### Profile Examples

#### 1. Minimal Profile (`minimal.json`)

```json
{
  "name": "minimal",
  "description": "Essential agents only",
  "agents": {
    "include": ["coder", "reviewer", "tester"],
    "exclude": ["*-coordinator", "*-manager"]
  },
  "context": {
    "maxAgents": 3,
    "topology": "sequential"
  }
}
```

#### 2. Backend API Profile (`backend.json`)

```json
{
  "name": "backend-api",
  "description": "Backend development with API focus",
  "agents": {
    "include": [
      "coder",
      "reviewer",
      "tester",
      "dev-backend-api",
      "docs-api-openapi",
      "ops-cicd-github",
      "security-manager"
    ],
    "exclude": ["mobile-*", "ml-*"],
    "override": {
      "coder": "agents-override/coder-api.md"
    },
    "custom": {
      "graphql-generator": "agents-custom/graphql-gen.md"
    }
  },
  "context": {
    "framework": "express",
    "language": "typescript",
    "database": "postgresql",
    "maxAgents": 6
  }
}
```

#### 3. Data Science Profile (`data-science.json`)

```json
{
  "name": "data-science",
  "description": "ML and data analysis projects",
  "agents": {
    "include": [
      "researcher",
      "coder",
      "ml-developer",
      "code-analyzer",
      "performance-benchmarker",
      "tester"
    ],
    "exclude": ["*-coordinator", "mobile-*", "github-*"],
    "custom": {
      "jupyter-optimizer": "agents-custom/jupyter-opt.md",
      "model-validator": "agents-custom/model-val.md"
    }
  },
  "context": {
    "language": "python",
    "frameworks": ["pytorch", "tensorflow"],
    "maxAgents": 4
  }
}
```

## Implementation Strategy

### 1. Enhanced Agent Loader (`src/agents/agent-loader-v2.ts`)

```typescript
/**
 * Agent Loader v2 - With Overlay Support
 */

import { readFileSync, existsSync } from 'node:fs';
import { glob } from 'glob';
import { resolve } from 'node:path';
import { parse as parseYaml } from 'yaml';

interface AgentProfile {
  name: string;
  description: string;
  extends?: string;
  agents: {
    include?: string[];
    exclude?: string[];
    override?: Record<string, string>;
    custom?: Record<string, string>;
  };
  context?: Record<string, any>;
}

class AgentLoaderV2 {
  private claudeDir: string;
  private currentProfile: AgentProfile | null = null;

  constructor() {
    this.claudeDir = this.findClaudeDirectory();
  }

  /**
   * Load profile and apply overlay logic
   */
  async loadProfile(profileName: string = 'default'): Promise<void> {
    const profilePath = resolve(
      this.claudeDir,
      'profiles',
      `${profileName}.json`
    );

    if (!existsSync(profilePath)) {
      console.warn(`Profile ${profileName} not found, using all agents`);
      return;
    }

    const profileContent = readFileSync(profilePath, 'utf-8');
    this.currentProfile = JSON.parse(profileContent);

    // Handle profile inheritance
    if (this.currentProfile.extends) {
      await this.loadProfile(this.currentProfile.extends);
    }
  }

  /**
   * Get agent with overlay priority
   */
  async getAgent(name: string): Promise<AgentDefinition | null> {
    // Priority 1: Project Override
    const overridePath = this.findAgentInDirectory(
      resolve(this.claudeDir, 'agents-override'),
      name
    );
    if (overridePath) {
      return this.parseAgentFile(overridePath);
    }

    // Priority 2: Custom Agent
    const customPath = this.findAgentInDirectory(
      resolve(this.claudeDir, 'agents-custom'),
      name
    );
    if (customPath) {
      return this.parseAgentFile(customPath);
    }

    // Priority 3: Upstream Core
    const corePath = this.findAgentInDirectory(
      resolve(this.claudeDir, 'agents'),
      name
    );
    if (corePath) {
      return this.parseAgentFile(corePath);
    }

    return null;
  }

  /**
   * Get all agents with profile filtering
   */
  async getAllAgents(): Promise<AgentDefinition[]> {
    const allAgents = new Map<string, AgentDefinition>();

    // Step 1: Load all upstream agents
    const upstreamAgents = await this.loadFromDirectory(
      resolve(this.claudeDir, 'agents')
    );
    upstreamAgents.forEach(agent => allAgents.set(agent.name, agent));

    // Step 2: Apply custom agents (add new)
    const customAgents = await this.loadFromDirectory(
      resolve(this.claudeDir, 'agents-custom')
    );
    customAgents.forEach(agent => allAgents.set(agent.name, agent));

    // Step 3: Apply overrides (replace)
    const overrideAgents = await this.loadFromDirectory(
      resolve(this.claudeDir, 'agents-override')
    );
    overrideAgents.forEach(agent => allAgents.set(agent.name, agent));

    // Step 4: Apply profile filtering
    if (this.currentProfile) {
      return this.applyProfileFilter(Array.from(allAgents.values()));
    }

    return Array.from(allAgents.values());
  }

  /**
   * Apply profile include/exclude logic
   */
  private applyProfileFilter(agents: AgentDefinition[]): AgentDefinition[] {
    if (!this.currentProfile?.agents) return agents;

    const { include, exclude } = this.currentProfile.agents;
    let filtered = agents;

    // Apply include filter (whitelist)
    if (include && include.length > 0) {
      filtered = filtered.filter(agent => {
        return include.some(pattern => this.matchPattern(agent.name, pattern));
      });
    }

    // Apply exclude filter (blacklist)
    if (exclude && exclude.length > 0) {
      filtered = filtered.filter(agent => {
        return !exclude.some(pattern => this.matchPattern(agent.name, pattern));
      });
    }

    return filtered;
  }

  /**
   * Match agent name against pattern (supports wildcards)
   */
  private matchPattern(name: string, pattern: string): boolean {
    // Convert glob pattern to regex
    const regex = new RegExp(
      '^' + pattern.replace(/\*/g, '.*').replace(/\?/g, '.') + '$'
    );
    return regex.test(name);
  }

  /**
   * Find agent file in directory (searches recursively)
   */
  private findAgentInDirectory(dir: string, name: string): string | null {
    if (!existsSync(dir)) return null;

    const candidates = [
      resolve(dir, `${name}.md`),
      resolve(dir, name, `${name}.md`),
    ];

    // Check direct paths first
    for (const path of candidates) {
      if (existsSync(path)) return path;
    }

    // Search recursively
    const allFiles = glob.sync('**/*.md', {
      cwd: dir,
      absolute: true,
      ignore: ['**/README.md']
    });

    for (const file of allFiles) {
      const agent = this.parseAgentFile(file);
      if (agent?.name === name) return file;
    }

    return null;
  }

  /**
   * Load all agents from directory
   */
  private async loadFromDirectory(dir: string): Promise<AgentDefinition[]> {
    if (!existsSync(dir)) return [];

    const files = await glob('**/*.md', {
      cwd: dir,
      absolute: true,
      ignore: ['**/README.md']
    });

    const agents: AgentDefinition[] = [];
    for (const file of files) {
      const agent = this.parseAgentFile(file);
      if (agent) agents.push(agent);
    }

    return agents;
  }

  /**
   * Get current profile context
   */
  getProfileContext(): Record<string, any> {
    return this.currentProfile?.context || {};
  }

  /**
   * List available profiles
   */
  async listProfiles(): Promise<string[]> {
    const profilesDir = resolve(this.claudeDir, 'profiles');
    if (!existsSync(profilesDir)) return [];

    const files = await glob('*.json', {
      cwd: profilesDir,
      ignore: ['*.local.json', '*.backup.json']
    });

    return files.map(f => f.replace('.json', ''));
  }

  // ... (keep existing parseAgentFile and other methods)
}

export const agentLoaderV2 = new AgentLoaderV2();
```

### 2. CLI Commands (`src/cli/commands/agent-profile.ts`)

```typescript
/**
 * CLI commands for agent profile management
 */

import { Command } from 'commander';
import { agentLoaderV2 } from '../../agents/agent-loader-v2.js';
import chalk from 'chalk';

export function createAgentProfileCommands(): Command {
  const profile = new Command('profile')
    .description('Manage agent profiles');

  // List profiles
  profile
    .command('list')
    .description('List available agent profiles')
    .action(async () => {
      const profiles = await agentLoaderV2.listProfiles();
      console.log(chalk.bold('\nAvailable Profiles:\n'));

      for (const name of profiles) {
        await agentLoaderV2.loadProfile(name);
        const context = agentLoaderV2.getProfileContext();
        console.log(chalk.cyan(`  ${name}`) +
                   ` - ${context.description || 'No description'}`);
      }
    });

  // Activate profile
  profile
    .command('activate <name>')
    .description('Activate an agent profile')
    .action(async (name: string) => {
      try {
        await agentLoaderV2.loadProfile(name);

        // Save to environment/config
        process.env.CLAUDE_FLOW_PROFILE = name;

        console.log(chalk.green(`✓ Activated profile: ${name}`));

        const agents = await agentLoaderV2.getAllAgents();
        console.log(chalk.gray(`  ${agents.length} agents loaded`));
      } catch (error) {
        console.error(chalk.red(`✗ Failed to activate profile: ${error}`));
      }
    });

  // Create profile
  profile
    .command('create <name>')
    .description('Create a new agent profile')
    .option('-t, --template <template>', 'Use template (minimal|frontend|backend)')
    .action(async (name: string, options) => {
      // Interactive profile creation
      // ... implementation
    });

  // Show profile details
  profile
    .command('show <name>')
    .description('Show profile details')
    .action(async (name: string) => {
      await agentLoaderV2.loadProfile(name);
      const agents = await agentLoaderV2.getAllAgents();
      const context = agentLoaderV2.getProfileContext();

      console.log(chalk.bold(`\nProfile: ${name}\n`));
      console.log(chalk.gray('Context:'));
      console.log(JSON.stringify(context, null, 2));

      console.log(chalk.gray('\nAgents:'));
      agents.forEach(agent => {
        console.log(`  ${agent.name} - ${agent.description}`);
      });
    });

  return profile;
}

// Agent management commands
export function createAgentManageCommands(): Command {
  const agent = new Command('agent')
    .description('Manage agents');

  // Add custom agent
  agent
    .command('add <name>')
    .description('Create a new custom agent')
    .option('-t, --template <template>', 'Use agent template')
    .action(async (name: string, options) => {
      // Create custom agent from template
      // ... implementation
    });

  // Override agent
  agent
    .command('override <name>')
    .description('Create an override for an existing agent')
    .action(async (name: string) => {
      // Copy agent to override directory for editing
      // ... implementation
    });

  // Disable agent
  agent
    .command('disable <name>')
    .description('Disable an agent in current profile')
    .action(async (name: string) => {
      // Add to profile exclude list
      // ... implementation
    });

  // List agents
  agent
    .command('list')
    .option('-p, --profile <profile>', 'Show agents for specific profile')
    .option('-c, --custom', 'Show only custom agents')
    .option('-o, --overrides', 'Show only overrides')
    .action(async (options) => {
      if (options.profile) {
        await agentLoaderV2.loadProfile(options.profile);
      }

      const agents = await agentLoaderV2.getAllAgents();

      console.log(chalk.bold(`\nAgents (${agents.length}):\n`));
      agents.forEach(agent => {
        const indicator = agent.isCustom ? '🔧' : agent.isOverride ? '📝' : '  ';
        console.log(`${indicator} ${chalk.cyan(agent.name)} - ${agent.description}`);
      });
    });

  return agent;
}
```

### 3. Environment Variable Support

```bash
# Set default profile globally
export CLAUDE_FLOW_PROFILE=frontend

# Set profile for single command
CLAUDE_FLOW_PROFILE=backend npx claude-flow sparc run coder "build API"

# Use local profile (not committed)
CLAUDE_FLOW_PROFILE=my-custom.local npx claude-flow agent list
```

### 4. Package.json Scripts

```json
{
  "scripts": {
    "agents:list": "claude-flow agent list",
    "agents:custom": "claude-flow agent list --custom",
    "profile:show": "claude-flow profile show $npm_config_name",
    "profile:activate": "claude-flow profile activate $npm_config_name",
    "profile:frontend": "CLAUDE_FLOW_PROFILE=frontend claude-flow sparc run",
    "profile:backend": "CLAUDE_FLOW_PROFILE=backend claude-flow sparc run"
  }
}
```

## Real-World Scenarios

### Scenario 1: Create Custom API Documentation Generator

```bash
# Step 1: Create custom agent
claude-flow agent add api-doc-generator --template documenter

# Step 2: Edit agent file
# File: .claude/agents-custom/api-doc-generator.md
---
name: api-doc-generator
type: documentation
color: "#4CAF50"
description: Generates comprehensive API documentation from OpenAPI specs
capabilities:
  - openapi
  - swagger
  - rest_api_docs
  - postman_collections
priority: medium
---

# API Documentation Generator

You are specialized in generating comprehensive API documentation...

# Step 3: Add to profile
# File: .claude/profiles/backend.json
{
  "agents": {
    "custom": {
      "api-doc-generator": "agents-custom/api-doc-generator.md"
    }
  }
}

# Step 4: Activate and use
claude-flow profile activate backend
claude-flow sparc run api-doc-generator "Document the user API"
```

### Scenario 2: Override Coder Agent with Custom Style Guide

```bash
# Step 1: Create override
claude-flow agent override coder

# This copies .claude/agents/core/coder.md
# to .claude/agents-override/coder.md

# Step 2: Edit override
# File: .claude/agents-override/coder.md
---
name: coder
type: developer
color: "#FF6B35"
description: Company-specific coding standards
# ... (modify as needed)
---

# Code Implementation Agent - Company Standards

You follow our specific style guide:

1. **Naming Conventions**
   - Use PascalCase for classes: `UserService`
   - Use camelCase for functions: `getUserById`
   - Use SCREAMING_SNAKE_CASE for constants: `MAX_RETRY_ATTEMPTS`

2. **Error Handling**
   - Always use custom error classes
   - Include error codes and context
   - Log all errors to DataDog

# ... (company-specific rules)

# Step 3: Apply to projects
# The override is automatically used when 'coder' agent is requested
```

### Scenario 3: Disable Consensus Agents for Simple Projects

```bash
# Step 1: Create minimal profile
cat > .claude/profiles/minimal.json << 'EOF'
{
  "name": "minimal",
  "description": "Minimal agents for simple projects",
  "agents": {
    "include": [
      "coder",
      "reviewer",
      "tester",
      "planner",
      "researcher"
    ],
    "exclude": [
      "*-coordinator",
      "*-manager",
      "byzantine-*",
      "raft-*",
      "gossip-*",
      "quorum-*",
      "mesh-*"
    ]
  },
  "context": {
    "maxAgents": 3,
    "topology": "sequential"
  }
}
EOF

# Step 2: Activate minimal profile
claude-flow profile activate minimal

# Step 3: Verify
claude-flow agent list
# Output shows only: coder, reviewer, tester, planner, researcher
```

### Scenario 4: Switch Between Project Types

```bash
# Working on frontend
cd ~/projects/react-app
export CLAUDE_FLOW_PROFILE=frontend
claude-flow sparc run coder "build login component"
# Uses: coder-react, tester-jest, storybook-generator

# Switch to backend work
cd ~/projects/api-server
export CLAUDE_FLOW_PROFILE=backend
claude-flow sparc run coder "build auth endpoint"
# Uses: coder-api, tester-api, api-doc-generator, security-manager

# Switch to data science
cd ~/projects/ml-model
export CLAUDE_FLOW_PROFILE=data-science
claude-flow sparc run ml-developer "optimize model"
# Uses: ml-developer, jupyter-optimizer, model-validator
```

## Migration Guide

### Step 1: Setup Directories

```bash
# Create directory structure
cd /path/to/your/project
mkdir -p .claude/agents-custom
mkdir -p .claude/agents-override
mkdir -p .claude/profiles

# Add to .gitignore
cat >> .gitignore << 'EOF'

# Claude Flow - Custom Agents (user-specific)
.claude/agents-custom/
.claude/agents-override/
.claude/profiles/*.local.json
EOF
```

### Step 2: Create Base Profile

```bash
# Create default profile
cat > .claude/profiles/default.json << 'EOF'
{
  "name": "default",
  "description": "Default agent configuration",
  "agents": {
    "exclude": []
  },
  "context": {
    "maxAgents": 5
  }
}
EOF
```

### Step 3: Migrate Existing Customizations

```bash
# If you have modified agents in .claude/agents/, move them
mv .claude/agents/core/coder.md .claude/agents-override/coder.md

# Reset to upstream
cd .claude/agents
git checkout core/coder.md
```

### Step 4: Update Integration Points

```typescript
// Update imports in your codebase
// Old:
import { agentLoader } from './agents/agent-loader.js';

// New:
import { agentLoaderV2 as agentLoader } from './agents/agent-loader-v2.js';

// Load profile on startup
await agentLoader.loadProfile(process.env.CLAUDE_FLOW_PROFILE || 'default');
```

### Step 5: Test Migration

```bash
# Verify all agents load correctly
claude-flow agent list

# Test custom agent
claude-flow agent add test-agent
claude-flow sparc run test-agent "test task"

# Test profile switching
claude-flow profile activate minimal
claude-flow agent list  # Should show fewer agents
```

## Testing Strategy

### Unit Tests

```typescript
// tests/agent-loader-v2.test.ts

describe('AgentLoaderV2', () => {
  describe('Overlay Priority', () => {
    it('should prioritize override over core', async () => {
      // Setup: Create override
      const overridePath = '.claude/agents-override/coder.md';
      writeFileSync(overridePath, '--- name: coder ...');

      const agent = await agentLoader.getAgent('coder');

      expect(agent.source).toBe('override');
    });

    it('should prioritize custom over core', async () => {
      const agent = await agentLoader.getAgent('my-custom-agent');

      expect(agent.source).toBe('custom');
    });

    it('should fallback to core', async () => {
      const agent = await agentLoader.getAgent('reviewer');

      expect(agent.source).toBe('core');
    });
  });

  describe('Profile Filtering', () => {
    it('should filter by include list', async () => {
      await agentLoader.loadProfile('minimal');
      const agents = await agentLoader.getAllAgents();

      expect(agents.map(a => a.name)).toEqual(['coder', 'reviewer', 'tester']);
    });

    it('should filter by exclude patterns', async () => {
      await agentLoader.loadProfile('no-consensus');
      const agents = await agentLoader.getAllAgents();

      const coordinators = agents.filter(a => a.name.includes('coordinator'));
      expect(coordinators).toHaveLength(0);
    });

    it('should support wildcard patterns', async () => {
      const profile = { agents: { exclude: ['*-manager'] } };
      const agents = await agentLoader.applyProfileFilter(allAgents);

      expect(agents.every(a => !a.name.endsWith('-manager'))).toBe(true);
    });
  });

  describe('Profile Inheritance', () => {
    it('should extend parent profile', async () => {
      // profiles/frontend.json extends default.json
      await agentLoader.loadProfile('frontend');

      const context = agentLoader.getProfileContext();
      expect(context).toMatchObject({
        framework: 'react',
        maxAgents: 5  // inherited from default
      });
    });
  });
});
```

### Integration Tests

```typescript
// tests/integration/agent-workflow.test.ts

describe('Agent Workflow with Profiles', () => {
  it('should complete full workflow with custom agents', async () => {
    // Activate profile
    await agentLoader.loadProfile('backend');

    // Spawn agents
    const task = await orchestrator.executeTask({
      description: 'Build REST API',
      agents: ['coder', 'api-doc-generator', 'tester']
    });

    // Verify custom agent was used
    expect(task.agentsUsed).toContain('api-doc-generator');
    expect(task.results.documentation).toBeDefined();
  });

  it('should respect agent overrides', async () => {
    // Setup override with specific behavior
    const override = `
      ---
      name: coder
      test-mode: true
      ---
      # Test Coder
    `;
    writeFileSync('.claude/agents-override/coder.md', override);

    const agent = await agentLoader.getAgent('coder');

    expect(agent.testMode).toBe(true);
  });
});
```

### E2E Tests

```bash
#!/bin/bash
# tests/e2e/profile-switching.sh

set -e

echo "Testing profile switching..."

# Test 1: Default profile
claude-flow agent list > agents.txt
assert_contains agents.txt "byzantine-coordinator"

# Test 2: Minimal profile
claude-flow profile activate minimal
claude-flow agent list > agents.txt
assert_not_contains agents.txt "byzantine-coordinator"

# Test 3: Custom agent
claude-flow agent add e2e-test-agent
claude-flow sparc run e2e-test-agent "test"
assert_exit_code 0

# Test 4: Override
claude-flow agent override coder
assert_file_exists .claude/agents-override/coder.md

echo "All tests passed!"
```

## Performance Considerations

### Caching Strategy

```typescript
class AgentLoaderV2 {
  private profileCache = new Map<string, AgentProfile>();
  private agentCache = new Map<string, AgentDefinition>();
  private cacheExpiry = 60000; // 1 minute

  async loadProfile(name: string): Promise<void> {
    // Check cache first
    if (this.profileCache.has(name)) {
      const cached = this.profileCache.get(name)!;
      if (Date.now() - cached.timestamp < this.cacheExpiry) {
        this.currentProfile = cached.profile;
        return;
      }
    }

    // Load and cache
    const profile = await this.loadProfileFromDisk(name);
    this.profileCache.set(name, {
      profile,
      timestamp: Date.now()
    });
  }
}
```

### Lazy Loading

```typescript
// Only load agents when needed
class LazyAgentLoader {
  private loadedAgents = new Set<string>();

  async getAgent(name: string): Promise<AgentDefinition> {
    if (this.loadedAgents.has(name)) {
      return this.agentCache.get(name)!;
    }

    const agent = await this.loadAgentFromDisk(name);
    this.agentCache.set(name, agent);
    this.loadedAgents.add(name);

    return agent;
  }
}
```

## Security Considerations

### 1. Validation

```typescript
// Validate agent files before loading
function validateAgentFile(content: string): boolean {
  // Check for malicious code patterns
  const dangerousPatterns = [
    /rm\s+-rf\s+\//,
    /eval\(/,
    /exec\(/,
    /child_process/
  ];

  return !dangerousPatterns.some(pattern => pattern.test(content));
}
```

### 2. Sandboxing

```typescript
// Execute custom agents in sandbox
async function executeCustomAgent(agent: AgentDefinition, task: string) {
  if (agent.isCustom) {
    return await executeSandboxed(agent, task);
  }
  return await executeNormal(agent, task);
}
```

### 3. Permission System

```json
{
  "agents": {
    "custom": {
      "my-agent": {
        "path": "agents-custom/my-agent.md",
        "permissions": {
          "fileSystem": "read-only",
          "network": false,
          "memory": ["coordination"]
        }
      }
    }
  }
}
```

## Troubleshooting

### Issue 1: Profile Not Loading

```bash
# Check profile exists
ls .claude/profiles/

# Validate JSON
cat .claude/profiles/frontend.json | jq .

# Check environment variable
echo $CLAUDE_FLOW_PROFILE

# Debug loading
CLAUDE_FLOW_DEBUG=true claude-flow profile activate frontend
```

### Issue 2: Agent Not Found

```bash
# Verify agent file
ls .claude/agents-custom/my-agent.md

# Check agent name in frontmatter
head -20 .claude/agents-custom/my-agent.md

# List all agents
claude-flow agent list --all

# Search for agent
claude-flow agent search "my-agent"
```

### Issue 3: Override Not Applied

```bash
# Verify override directory
ls -la .claude/agents-override/

# Check loading order
CLAUDE_FLOW_DEBUG=true claude-flow agent list | grep coder

# Compare files
diff .claude/agents/core/coder.md .claude/agents-override/coder.md
```

## Best Practices

### 1. Profile Organization

- **default.json**: Base configuration for all projects
- **{framework}.json**: Framework-specific profiles (react, vue, angular)
- **{role}.json**: Role-specific profiles (frontend, backend, devops)
- **{project}.local.json**: Project-specific, not committed

### 2. Custom Agent Naming

- Use descriptive names: `api-doc-generator` not `agent1`
- Follow kebab-case convention
- Prefix with domain: `frontend-component-generator`
- Avoid conflicts with core agents

### 3. Override Sparingly

- Only override when truly necessary
- Document why override exists
- Keep overrides minimal
- Sync with upstream when possible

### 4. Version Control

```bash
# Commit profiles (team-shared)
git add .claude/profiles/frontend.json
git add .claude/profiles/backend.json

# Don't commit personal customizations
# (already in .gitignore)
# .claude/agents-custom/
# .claude/agents-override/
# .claude/profiles/*.local.json
```

### 5. Documentation

```markdown
# Project .claude/README.md

## Agent Setup

This project uses custom agents and profiles:

**Profiles:**
- `frontend` - React/TypeScript development
- `backend` - Node.js API development

**Custom Agents:**
- `api-doc-generator` - OpenAPI documentation
- `component-tester` - React component tests

**Overrides:**
- `coder` - Company coding standards
- `reviewer` - Custom review checklist

## Setup

\`\`\`bash
# Activate profile
claude-flow profile activate frontend

# List agents
claude-flow agent list
\`\`\`
```

## Future Enhancements

### 1. Agent Marketplace

```typescript
// Download community agents
claude-flow agent install community/graphql-expert

// Publish your agent
claude-flow agent publish api-doc-generator
```

### 2. Profile Templates

```bash
# Generate profile from project structure
claude-flow profile generate --from-project

# Use template
claude-flow profile create my-profile --template nextjs
```

### 3. Dynamic Profile Switching

```typescript
// Auto-detect profile from project
const profile = await detectProfileFromProject();
await agentLoader.loadProfile(profile);

// Switch based on file type
if (isReactFile) {
  await agentLoader.loadProfile('frontend');
}
```

### 4. Visual Profile Editor

```bash
# Launch interactive editor
claude-flow profile edit frontend

# GUI showing:
# - Available agents (checkboxes)
# - Override editor
# - Custom agent creator
# - Context settings
```

## Conclusion

The Agent Overlay System provides:

✅ **Zero Core Modifications**: All customizations live outside `.claude/agents/`
✅ **Upstream Compatible**: Pull updates without conflicts
✅ **Per-Project Flexibility**: Different profiles for different projects
✅ **Team Sharing**: Commit profiles, keep personal agents private
✅ **Gradual Adoption**: Start with profiles, add custom agents as needed

**Next Steps:**

1. Implement `agent-loader-v2.ts` with overlay logic
2. Add CLI commands for profile/agent management
3. Create default profiles (minimal, frontend, backend, data-science)
4. Update documentation with examples
5. Add tests for overlay system
6. Release as v3.0.0 with migration guide

---

**Author**: Claude Flow Team
**Version**: 1.0.0
**Last Updated**: 2024-01-20
