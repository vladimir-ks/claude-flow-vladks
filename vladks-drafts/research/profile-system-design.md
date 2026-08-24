# Profile System Design - Complete Architecture

**Research Area**: 5 (Settings & Configuration Hierarchy)
**Status**: ✅ Complete
**Date**: 2025-10-09
**Researcher**: Settings & Configuration Hierarchy Researcher
**Target**: 600 lines

---

## Executive Summary

This document specifies the complete profile system architecture for claude-flow, designed to integrate with the existing ConfigManager and provide flexible, composable configuration profiles.

**Key Design Decisions**:
- **Leverage Existing Infrastructure**: Use ConfigManager's built-in profile support
- **Profile Precedence**: Priority 5 (between defaults and user settings)
- **Composition Support**: Profiles can extend other profiles
- **Validation Integration**: Full validation on profile application
- **MCP Integration**: Profiles control MCP server enablement

---

## Table of Contents

1. [Profile Architecture](#profile-architecture)
2. [Profile JSON Schema](#profile-json-schema)
3. [Loading & Application Mechanism](#loading--application-mechanism)
4. [Inheritance & Composition](#inheritance--composition)
5. [Profile Management](#profile-management)
6. [Integration with MCP Profile System](#integration-with-mcp-profile-system)
7. [Implementation Roadmap](#implementation-roadmap)

---

## Profile Architecture

### System Overview

```
Profile System Architecture
├── Profile Storage (~/.claude-flow/profiles/)
│   ├── minimal.json
│   ├── development.json
│   ├── api-free.json
│   └── full.json
│
├── Profile Manager (ConfigManager)
│   ├── loadProfiles() - Scan and load all profiles
│   ├── applyProfile(name) - Apply named profile
│   ├── saveProfile(name, config) - Save as profile
│   └── listProfiles() - List available profiles
│
├── Precedence System
│   └── Priority 5: Profiles (between defaults and user settings)
│
└── Validation System
    └── Full validation on profile application
```

### Profile Lifecycle

```
1. Profile Discovery
   ├─> Scan ~/.claude-flow/profiles/ directory
   ├─> Identify *.json files
   ├─> Parse profile metadata
   └─> Load into memory (Map<name, config>)

2. Profile Selection
   ├─> User specifies profile name
   ├─> Or profile auto-selected based on context
   ├─> Or profile specified in project settings
   └─> Lookup in profiles Map

3. Profile Application
   ├─> Load base profile (if extends specified)
   ├─> Deep merge profile with current config
   ├─> Apply precedence rules
   ├─> Validate merged configuration
   ├─> Set as active profile
   └─> Store currentProfile name

4. Profile Override
   ├─> User settings override profile
   ├─> Project settings override profile
   ├─> CLI args override profile
   └─> Environment variables override profile
```

---

## Profile JSON Schema

### Complete Schema Definition

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "properties": {
    "name": {
      "type": "string",
      "description": "Profile name (unique identifier)",
      "pattern": "^[a-z0-9-]+$"
    },
    "description": {
      "type": "string",
      "description": "Human-readable profile description"
    },
    "version": {
      "type": "string",
      "description": "Profile schema version",
      "default": "1.0.0"
    },
    "extends": {
      "type": "string",
      "description": "Name of base profile to extend",
      "pattern": "^[a-z0-9-]+$"
    },
    "tags": {
      "type": "array",
      "description": "Tags for profile categorization",
      "items": { "type": "string" }
    },
    "context": {
      "type": "object",
      "description": "Context optimization settings",
      "properties": {
        "targetSavings": {
          "type": "string",
          "description": "Expected context savings (e.g., '60%')"
        },
        "priorityLevel": {
          "type": "string",
          "enum": ["minimal", "low", "medium", "high", "full"]
        }
      }
    },
    "mcpServers": {
      "type": "object",
      "description": "MCP server enable/disable configuration",
      "properties": {
        "claude-flow": { "type": "boolean" },
        "ruv-swarm": { "type": "boolean" },
        "flow-nexus": { "type": "boolean" },
        "agentic-payments": { "type": "boolean" },
        "roo-mcp": { "type": "boolean" }
      }
    },
    "agents": {
      "type": "object",
      "description": "Agent filtering configuration",
      "properties": {
        "enabled": {
          "type": "array",
          "description": "List of enabled agent names",
          "items": { "type": "string" }
        },
        "disabled": {
          "type": "array",
          "description": "List of disabled agent names",
          "items": { "type": "string" }
        },
        "categories": {
          "type": "array",
          "description": "Enabled agent categories",
          "items": { "type": "string" }
        }
      }
    },
    "settings": {
      "type": "object",
      "description": "Configuration overrides (follows Config schema)",
      "properties": {
        "orchestrator": { "$ref": "#/definitions/orchestrator" },
        "terminal": { "$ref": "#/definitions/terminal" },
        "memory": { "$ref": "#/definitions/memory" },
        "coordination": { "$ref": "#/definitions/coordination" },
        "mcp": { "$ref": "#/definitions/mcp" },
        "logging": { "$ref": "#/definitions/logging" },
        "ruvSwarm": { "$ref": "#/definitions/ruvSwarm" },
        "claude": { "$ref": "#/definitions/claude" }
      }
    }
  },
  "required": ["name", "description"],
  "definitions": {
    "orchestrator": {
      "type": "object",
      "properties": {
        "maxConcurrentAgents": { "type": "number", "minimum": 1, "maximum": 100 },
        "taskQueueSize": { "type": "number", "minimum": 1, "maximum": 10000 },
        "healthCheckInterval": { "type": "number", "minimum": 1000, "maximum": 300000 },
        "shutdownTimeout": { "type": "number", "minimum": 1000, "maximum": 300000 }
      }
    },
    "terminal": {
      "type": "object",
      "properties": {
        "type": { "type": "string", "enum": ["auto", "vscode", "native"] },
        "poolSize": { "type": "number", "minimum": 1, "maximum": 50 }
      }
    },
    "memory": {
      "type": "object",
      "properties": {
        "backend": { "type": "string", "enum": ["sqlite", "markdown", "hybrid"] },
        "cacheSizeMB": { "type": "number", "minimum": 1, "maximum": 10000 }
      }
    },
    "coordination": {
      "type": "object",
      "properties": {
        "maxRetries": { "type": "number", "minimum": 0, "maximum": 100 },
        "retryDelay": { "type": "number", "minimum": 100, "maximum": 60000 }
      }
    },
    "mcp": {
      "type": "object",
      "properties": {
        "transport": { "type": "string", "enum": ["stdio", "http", "websocket"] },
        "port": { "type": "number", "minimum": 1, "maximum": 65535 }
      }
    },
    "logging": {
      "type": "object",
      "properties": {
        "level": { "type": "string", "enum": ["debug", "info", "warn", "error"] },
        "format": { "type": "string", "enum": ["json", "text"] }
      }
    },
    "ruvSwarm": {
      "type": "object",
      "properties": {
        "enabled": { "type": "boolean" },
        "maxAgents": { "type": "number", "minimum": 1, "maximum": 100 }
      }
    },
    "claude": {
      "type": "object",
      "properties": {
        "model": { "type": "string" },
        "temperature": { "type": "number", "minimum": 0, "maximum": 1 }
      }
    }
  }
}
```

### Profile Structure

```typescript
interface Profile {
  // Metadata
  name: string;                              // Unique identifier
  description: string;                       // Human-readable description
  version?: string;                          // Schema version (default: "1.0.0")
  extends?: string;                          // Base profile name
  tags?: string[];                           // Categorization tags

  // Context Optimization
  context?: {
    targetSavings: string;                   // Expected savings (e.g., "60%")
    priorityLevel: 'minimal' | 'low' | 'medium' | 'high' | 'full';
  };

  // MCP Server Control
  mcpServers?: {
    'claude-flow'?: boolean;
    'ruv-swarm'?: boolean;
    'flow-nexus'?: boolean;
    'agentic-payments'?: boolean;
    'roo-mcp'?: boolean;
  };

  // Agent Filtering
  agents?: {
    enabled?: string[];                      // Whitelist
    disabled?: string[];                     // Blacklist
    categories?: string[];                   // Category filter
  };

  // Configuration Overrides
  settings?: Partial<Config>;                // See Config schema
}
```

---

## Loading & Application Mechanism

### Profile Loading Algorithm

```typescript
async function loadProfiles(): Promise<Map<string, Profile>> {
  const profilesDir = '~/.claude-flow/profiles/';
  const profiles = new Map<string, Profile>();

  // Scan directory for *.json files
  const files = await fs.readdir(profilesDir);

  for (const file of files) {
    if (!file.endsWith('.json')) continue;

    const name = file.replace('.json', '');
    const content = await fs.readFile(join(profilesDir, file), 'utf8');

    try {
      const profile = JSON.parse(content) as Profile;

      // Validate profile schema
      validateProfileSchema(profile);

      // Store in map
      profiles.set(name, profile);
    } catch (error) {
      console.warn(`Failed to load profile ${name}: ${error.message}`);
    }
  }

  return profiles;
}
```

### Profile Application Algorithm

```typescript
async function applyProfile(profileName: string): Promise<void> {
  // Load all profiles if not already loaded
  if (profiles.size === 0) {
    profiles = await loadProfiles();
  }

  // Lookup profile
  const profile = profiles.get(profileName);
  if (!profile) {
    throw new Error(`Profile '${profileName}' not found`);
  }

  // Handle inheritance (extends)
  let mergedProfile = profile;
  if (profile.extends) {
    const baseProfile = profiles.get(profile.extends);
    if (!baseProfile) {
      throw new Error(`Base profile '${profile.extends}' not found`);
    }
    mergedProfile = mergeProfiles(baseProfile, profile);
  }

  // Apply profile settings to configuration
  if (mergedProfile.settings) {
    config = deepMergeConfig(config, mergedProfile.settings);
  }

  // Store active profile metadata
  currentProfile = {
    name: profileName,
    ...mergedProfile.context
  };

  // Validate merged configuration
  validate(config);

  console.log(`✅ Profile '${profileName}' applied successfully`);
}
```

### Precedence Integration

```typescript
async function loadConfiguration(): Promise<Config> {
  let config = deepClone(DEFAULT_CONFIG);        // Priority 6: Defaults

  // Apply profile if specified
  const profileName = getProfileName();           // From CLI, env, or settings
  if (profileName) {
    const profile = await getProfile(profileName);
    if (profile?.settings) {
      config = deepMergeConfig(config, profile.settings);  // Priority 5: Profile
    }
  }

  // Load user settings
  const userSettings = await loadUserSettings();  // ~/.claude-flow/settings.json
  if (userSettings) {
    config = deepMergeConfig(config, userSettings);        // Priority 4: User
  }

  // Load project settings
  const projectSettings = await loadProjectSettings();  // .claude/settings.json
  if (projectSettings) {
    config = deepMergeConfig(config, projectSettings);    // Priority 3: Project
  }

  // Load environment variables
  const envConfig = loadFromEnv();
  config = deepMergeConfig(config, envConfig);            // Priority 1: Env vars

  // Apply CLI arguments (via set() method)                // Priority 2: CLI args

  return config;
}
```

---

## Inheritance & Composition

### Profile Extension

Profiles can extend other profiles using the `extends` field:

```json
{
  "name": "my-custom-profile",
  "description": "Custom profile based on minimal",
  "extends": "minimal",
  "settings": {
    "logging": {
      "level": "debug"
    }
  }
}
```

Result: Inherits all settings from `minimal` profile, then overrides logging level.

### Merge Strategy

```typescript
function mergeProfiles(base: Profile, derived: Profile): Profile {
  return {
    // Metadata from derived profile
    name: derived.name,
    description: derived.description,
    version: derived.version || base.version,
    tags: [...(base.tags || []), ...(derived.tags || [])],

    // Context from derived (overrides base)
    context: derived.context || base.context,

    // MCP servers: merge with override
    mcpServers: {
      ...base.mcpServers,
      ...derived.mcpServers
    },

    // Agents: merge arrays
    agents: {
      enabled: [...(base.agents?.enabled || []), ...(derived.agents?.enabled || [])],
      disabled: [...(base.agents?.disabled || []), ...(derived.agents?.disabled || [])],
      categories: [...(base.agents?.categories || []), ...(derived.agents?.categories || [])]
    },

    // Settings: deep merge
    settings: deepMergeConfig(base.settings || {}, derived.settings || {})
  };
}
```

### Multi-Level Inheritance

```
base-profile.json (Level 1)
    ↓ extends
development-profile.json (Level 2)
    ↓ extends
my-project-profile.json (Level 3)
```

Merge order: base → development → my-project

---

## Profile Management

### Profile Creation

```bash
# Via API
configManager.saveProfile('my-profile', {
  orchestrator: { maxConcurrentAgents: 5 },
  logging: { level: 'debug' }
});

# Or create file directly
cat > ~/.claude-flow/profiles/my-profile.json <<'EOF'
{
  "name": "my-profile",
  "description": "My custom profile",
  "settings": {
    "orchestrator": { "maxConcurrentAgents": 5 },
    "logging": { "level": "debug" }
  }
}
EOF
```

### Profile Listing

```bash
# Via API
const profiles = await configManager.listProfiles();
// ['minimal', 'development', 'api-free', 'full', 'my-profile']

# Via CLI (hypothetical)
npx claude-flow config list-profiles
```

### Profile Switching

```bash
# Via API
await configManager.applyProfile('minimal');

# Via CLI (hypothetical)
npx claude-flow config use-profile minimal

# Via environment variable
export CLAUDE_FLOW_PROFILE=minimal
npx claude-flow ...

# Via project settings
{
  "profile": "minimal"
}
```

### Profile Deletion

```bash
# Via API
await configManager.deleteProfile('my-profile');

# Or delete file directly
rm ~/.claude-flow/profiles/my-profile.json
```

### Profile Validation

```typescript
function validateProfile(profile: Profile): void {
  // Required fields
  if (!profile.name || !profile.description) {
    throw new ValidationError('Profile must have name and description');
  }

  // Name format
  if (!/^[a-z0-9-]+$/.test(profile.name)) {
    throw new ValidationError('Profile name must be lowercase alphanumeric with hyphens');
  }

  // Extends validation
  if (profile.extends && !profiles.has(profile.extends)) {
    throw new ValidationError(`Base profile '${profile.extends}' not found`);
  }

  // Settings validation
  if (profile.settings) {
    validateConfig(profile.settings);
  }

  // Circular dependency check
  checkCircularInheritance(profile);
}
```

---

## Integration with MCP Profile System

### Coordinated Profile Application

The Configuration Profile System works in tandem with the MCP Profile System (Investigation 07):

```
Configuration Profile
├─> Loads claude-flow settings (orchestrator, terminal, memory, etc.)
├─> Specifies which MCP servers to enable/disable
└─> Triggers MCP Profile Application

MCP Profile Application
├─> Reads enabledMcpjsonServers from .claude/settings.json
├─> Loads tools from enabled servers only
└─> Claude Code sees only enabled tools in context
```

### Example: Minimal Profile

**Configuration Profile** (`~/.claude-flow/profiles/minimal.json`):
```json
{
  "name": "minimal",
  "description": "Minimal configuration for lightweight development",
  "context": {
    "targetSavings": "60%",
    "priorityLevel": "minimal"
  },
  "mcpServers": {
    "claude-flow": true,      ← Enable claude-flow only
    "ruv-swarm": false,       ← Disable advanced swarm
    "flow-nexus": false,      ← Disable cloud features
    "agentic-payments": false,← Disable payments
    "roo-mcp": false          ← Disable caching/search
  },
  "agents": {
    "enabled": ["coder", "tester", "reviewer"]
  },
  "settings": {
    "orchestrator": {
      "maxConcurrentAgents": 5
    },
    "ruvSwarm": {
      "enabled": false
    },
    "logging": {
      "level": "info"
    }
  }
}
```

**Result**:
- ConfigManager loads settings (maxConcurrentAgents: 5, etc.)
- MCP Profile System reads mcpServers config
- Only claude-flow MCP server tools loaded
- Context reduced by ~60% (80k → 32k tokens)

### Profile Application Flow

```
User Command: npx claude-flow --profile minimal

Step 1: Configuration Profile Application
├─> ConfigManager.applyProfile('minimal')
├─> Load minimal.json
├─> Apply settings to config
├─> Write mcpServers to .claude/settings.json
└─> Validate configuration

Step 2: MCP Profile Application (Automatic)
├─> Claude Code reads .claude/settings.json
├─> enabledMcpjsonServers = ["claude-flow"]
├─> Load tools from claude-flow only
└─> Context includes only 46 tools (not 216)

Step 3: Agent Filtering (Future Enhancement)
├─> Agent loader reads profile.agents
├─> Filter agent discovery to enabled list
└─> Only load coder, tester, reviewer agents
```

---

## Implementation Roadmap

### Phase 1: Core Profile Loading (2-4 hours)

**Tasks**:
1. Implement `loadProfiles()` method
2. Implement `validateProfile()` method
3. Add profile schema validation
4. Test profile discovery and loading

**Deliverables**:
- Profile loader functional
- Validation working
- Unit tests passing

### Phase 2: Profile Application (2-4 hours)

**Tasks**:
1. Implement `applyProfile()` method
2. Integrate with precedence system
3. Test profile merging
4. Handle inheritance (extends)

**Deliverables**:
- Profile application working
- Precedence correctly implemented
- Inheritance tested

### Phase 3: Profile Management (2-3 hours)

**Tasks**:
1. Implement `saveProfile()` method
2. Implement `deleteProfile()` method
3. Add profile metadata management
4. Create profile CLI commands

**Deliverables**:
- CRUD operations working
- CLI commands functional

### Phase 4: MCP Integration (2-3 hours)

**Tasks**:
1. Connect profile.mcpServers to settings.json
2. Test MCP server enable/disable
3. Verify context reduction
4. Document integration

**Deliverables**:
- MCP profiles working
- Context reduction validated
- Documentation complete

### Phase 5: Standard Profiles (2-3 hours)

**Tasks**:
1. Create 30+ standard profiles
2. Test each profile
3. Measure context savings
4. Document usage

**Deliverables**:
- 30+ profiles available
- Tested and validated
- Usage guide complete

**Total Estimated Time**: 10-17 hours

---

## Summary

The Profile System provides:

✅ **Flexible architecture** using existing ConfigManager infrastructure
✅ **Clear precedence** (Priority 5: between defaults and user settings)
✅ **Composition support** via profile inheritance (extends)
✅ **Full validation** integrated with existing validation system
✅ **MCP integration** controlling server enablement
✅ **Standard profiles** for common scenarios
✅ **Easy management** with create/list/apply/delete operations

**Ready for Implementation** ✅

All design decisions made, schema defined, algorithms specified. Implementation can begin immediately following the 5-phase roadmap.
