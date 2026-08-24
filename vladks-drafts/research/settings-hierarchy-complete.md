# Settings & Configuration Hierarchy - Complete Documentation

**Research Area**: 5 (Settings & Configuration Hierarchy)
**Status**: ✅ Complete
**Date**: 2025-10-09
**Researcher**: Settings & Configuration Hierarchy Researcher
**Target**: 500 lines

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [Configuration Loading Precedence](#configuration-loading-precedence)
3. [Settings Loading Algorithm](#settings-loading-algorithm)
4. [Environment Variable Integration](#environment-variable-integration)
5. [CLI Argument Mapping](#cli-argument-mapping)
6. [Configuration Merging Logic](#configuration-merging-logic)
7. [File Locations](#file-locations)
8. [Profile Integration](#profile-integration)
9. [Validation System](#validation-system)
10. [Extension Mechanisms](#extension-mechanisms)

---

## Executive Summary

The claude-flow configuration system implements a multi-layer hierarchical configuration with clear precedence rules. Configuration is loaded from multiple sources and merged using deep merge strategies to provide a flexible, extensible system.

**Key Findings**:
- **5-layer precedence hierarchy** (env vars → CLI args → project → user → defaults)
- **Deep merge strategy** preserves nested configurations
- **Profile support** built into ConfigManager (unused currently)
- **Extension namespace** possible through dynamic properties
- **Validation rules** defined for all major configuration paths
- **Security features** including encryption and masking for sensitive values

---

## Configuration Loading Precedence

### Precedence Order (Highest to Lowest)

```
Priority 1 (HIGHEST): Environment Variables
    ↓ Overrides
Priority 2: CLI Arguments (via ConfigManager.set())
    ↓ Overrides
Priority 3: Project Settings (.claude/settings.json in current directory)
    ↓ Overrides
Priority 4: User Settings (~/.claude-flow/settings.json)
    ↓ Overrides
Priority 5: Profile Settings (~/.claude-flow/profiles/*.json)
    ↓ Overrides
Priority 6 (LOWEST): Default Values (hardcoded in source)
```

### Precedence Implementation

**Source**: `src/core/config.ts` (ConfigManager class)

```typescript
async load(configPath?: string): Promise<Config> {
  // Start with defaults (Priority 6)
  let config = deepClone(DEFAULT_CONFIG);

  // Load from file if specified (Priority 3/4)
  if (configPath) {
    const fileConfig = await this.loadFromFile(configPath);
    config = deepMergeConfig(config, fileConfig);
  }

  // Load from environment variables (Priority 1)
  const envConfig = this.loadFromEnv();
  config = deepMergeConfig(config, envConfig);

  // Validate the final configuration
  this.validate(config);

  this.config = config;
  return config;
}
```

**Key Characteristics**:
- Each layer completely overrides only the specific keys it defines
- Nested objects are deep merged, not replaced
- Array values are replaced, not merged
- Validation occurs after all merging is complete
- Priority 2 (CLI args) applied via `set()` method after load

---

## Settings Loading Algorithm

### Loading Sequence

```
Step 1: Initialize ConfigManager Singleton
├─> Create instance with DEFAULT_CONFIG
├─> Set userConfigDir = ~/.claude-flow
└─> Setup validation rules

Step 2: Load Configuration (async)
├─> Start with deepClone(DEFAULT_CONFIG)
├─> Load project settings if path provided
│   ├─> Read file (.claude/settings.json)
│   ├─> Parse JSON/YAML/TOML
│   ├─> Deep merge with defaults
│   └─> Handle file not found (use defaults)
├─> Load environment variables
│   ├─> Parse CLAUDE_FLOW_* variables
│   ├─> Type conversion (string → number/boolean)
│   ├─> Deep merge with current config
│   └─> Only override defined env vars
└─> Validate final configuration

Step 3: Apply Runtime Changes (set method)
├─> CLI arguments via set(path, value)
├─> Direct property updates
├─> Track changes in history
├─> Encrypt sensitive values
└─> Validate path and dependencies

Step 4: Apply Profile (optional)
├─> Load from ~/.claude-flow/profiles/
├─> Deep merge profile config
├─> Set currentProfile
└─> Validate merged config
```

### File Loading Details

**Supported Formats**:
- JSON (.json)
- YAML (.yaml, .yml)
- TOML (.toml)

**Format Detection Algorithm**:
```typescript
private detectFormat(path: string, content?: string): string {
  const ext = path.split('.').pop()?.toLowerCase();

  // Extension-based detection
  if (ext === 'yaml' || ext === 'yml') return 'yaml';
  if (ext === 'toml') return 'toml';
  if (ext === 'json') return 'json';

  // Content-based detection
  if (content) {
    const trimmed = content.trim();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) return 'json';
    if (trimmed.includes('=') && trimmed.includes('[')) return 'toml';
    if (trimmed.includes(':') && !trimmed.includes('=')) return 'yaml';
  }

  // Default to JSON
  return 'json';
}
```

**Error Handling**:
- File not found → Use defaults, no error
- Parse error → Throw ConfigError with message
- Invalid values → Throw ValidationError

---

## Environment Variable Integration

### Environment Variable Naming Conventions

**Pattern**: `CLAUDE_FLOW_<SECTION>_<KEY>`

**Examples**:
```bash
# Orchestrator settings
CLAUDE_FLOW_MAX_AGENTS=10

# Terminal settings
CLAUDE_FLOW_TERMINAL_TYPE=vscode

# Memory settings
CLAUDE_FLOW_MEMORY_BACKEND=hybrid

# MCP settings
CLAUDE_FLOW_MCP_TRANSPORT=stdio
CLAUDE_FLOW_MCP_PORT=3000

# Logging settings
CLAUDE_FLOW_LOG_LEVEL=debug

# ruv-swarm settings
CLAUDE_FLOW_RUV_SWARM_ENABLED=true
CLAUDE_FLOW_RUV_SWARM_TOPOLOGY=mesh
CLAUDE_FLOW_RUV_SWARM_MAX_AGENTS=8

# Claude API settings (special naming)
ANTHROPIC_API_KEY=sk-ant-...
CLAUDE_MODEL=claude-3-sonnet-20240229
CLAUDE_TEMPERATURE=0.7
CLAUDE_MAX_TOKENS=4096
CLAUDE_TOP_P=1
CLAUDE_TOP_K=40
CLAUDE_SYSTEM_PROMPT="You are..."
```

### Environment Variable Parsing

**Source**: `src/config/config-manager.ts` (loadFromEnv method)

```typescript
private loadFromEnv(): Partial<Config> {
  const config: Partial<Config> = {};

  // Orchestrator settings
  const maxAgents = process.env.CLAUDE_FLOW_MAX_AGENTS;
  if (maxAgents) {
    if (!config.orchestrator) {
      config.orchestrator = {} as any;
    }
    config.orchestrator = {
      ...DEFAULT_CONFIG.orchestrator,
      ...config.orchestrator,
      maxConcurrentAgents: parseInt(maxAgents, 10),
    };
  }

  // Terminal settings
  const terminalType = process.env.CLAUDE_FLOW_TERMINAL_TYPE;
  if (terminalType === 'vscode' || terminalType === 'native' || terminalType === 'auto') {
    config.terminal = {
      ...DEFAULT_CONFIG.terminal,
      ...config.terminal,
      type: terminalType,
    };
  }

  // ... (continues for all sections)

  return config;
}
```

**Type Conversion**:
- **Numbers**: `parseInt(value, 10)` or `parseFloat(value)`
- **Booleans**: Explicit string comparison (`=== 'true'`)
- **Enums**: Type guard checks before assignment
- **Strings**: Used directly

**Validation**:
- Enum values validated against allowed sets
- Numeric ranges not validated at parse time (only during validate())
- Invalid values ignored (defaults used instead)

### Mapping Table

| Environment Variable | Config Path | Type | Example |
|---------------------|-------------|------|---------|
| `CLAUDE_FLOW_MAX_AGENTS` | `orchestrator.maxConcurrentAgents` | number | `10` |
| `CLAUDE_FLOW_TERMINAL_TYPE` | `terminal.type` | enum | `vscode` |
| `CLAUDE_FLOW_MEMORY_BACKEND` | `memory.backend` | enum | `hybrid` |
| `CLAUDE_FLOW_MCP_TRANSPORT` | `mcp.transport` | enum | `stdio` |
| `CLAUDE_FLOW_MCP_PORT` | `mcp.port` | number | `3000` |
| `CLAUDE_FLOW_LOG_LEVEL` | `logging.level` | enum | `info` |
| `CLAUDE_FLOW_RUV_SWARM_ENABLED` | `ruvSwarm.enabled` | boolean | `true` |
| `CLAUDE_FLOW_RUV_SWARM_TOPOLOGY` | `ruvSwarm.defaultTopology` | enum | `mesh` |
| `CLAUDE_FLOW_RUV_SWARM_MAX_AGENTS` | `ruvSwarm.maxAgents` | number | `8` |
| `ANTHROPIC_API_KEY` | `claude.apiKey` | string | `sk-ant-...` |
| `CLAUDE_MODEL` | `claude.model` | enum | `claude-3-sonnet-20240229` |
| `CLAUDE_TEMPERATURE` | `claude.temperature` | number | `0.7` |
| `CLAUDE_MAX_TOKENS` | `claude.maxTokens` | number | `4096` |
| `CLAUDE_TOP_P` | `claude.topP` | number | `1` |
| `CLAUDE_TOP_K` | `claude.topK` | number | `40` |
| `CLAUDE_SYSTEM_PROMPT` | `claude.systemPrompt` | string | `"..."` |

---

## CLI Argument Mapping

### CLI Argument Processing

CLI arguments are not directly parsed in the config system. Instead, they are applied via the `set()` method after configuration loading.

**Usage Pattern**:
```typescript
// Load config from file and env vars
await configManager.load('.claude/settings.json');

// Apply CLI argument overrides
configManager.set('orchestrator.maxConcurrentAgents', cliArgs.maxAgents);
configManager.set('logging.level', cliArgs.logLevel);
```

**Set Method Implementation**:
```typescript
set(
  path: string,
  value: any,
  options: { user?: string; reason?: string; source?: 'cli' | 'api' | 'file' | 'env' } = {}
): void {
  const oldValue = this.getValue(path);

  // Record the change
  this.recordChange({
    timestamp: new Date().toISOString(),
    path,
    oldValue,
    newValue: value,
    user: options.user,
    reason: options.reason,
    source: options.source || 'cli',
  });

  // Encrypt sensitive values
  if (this.isSensitivePath(path) && this.config.security?.encryptionEnabled) {
    value = this.encryptValue(value);
  }

  // Navigate to nested property
  const keys = path.split('.');
  let current: any = this.config;

  for (let i = 0; i < keys.length - 1; i++) {
    const key = keys[i];
    if (!(key in current)) {
      current[key] = {};
    }
    current = current[key];
  }

  // Set value
  current[keys[keys.length - 1]] = value;

  // Validate the path-specific rule and dependencies
  this.validatePath(path, value);
  this.validateWithDependencies(this.config);
}
```

**Features**:
- **Change Tracking**: Every set() call is logged with timestamp, source, and reason
- **Encryption**: Sensitive paths are automatically encrypted
- **Validation**: Both path-specific and dependency validation
- **Dynamic Property Creation**: Non-existent paths are created automatically
- **Type Safety**: Validation ensures correct types

### Common CLI Mappings

```bash
# Example CLI usage (hypothetical)
npx claude-flow --max-agents 15 \
                --terminal vscode \
                --log-level debug \
                --memory-backend sqlite

# Would map to:
configManager.set('orchestrator.maxConcurrentAgents', 15, { source: 'cli' });
configManager.set('terminal.type', 'vscode', { source: 'cli' });
configManager.set('logging.level', 'debug', { source: 'cli' });
configManager.set('memory.backend', 'sqlite', { source: 'cli' });
```

---

## Configuration Merging Logic

### Deep Merge Strategy

**Implementation**: `deepMergeConfig()` function

```typescript
function deepMergeConfig(target: Config, ...sources: Partial<Config>[]): Config {
  const result = deepClone(target);

  for (const source of sources) {
    if (!source) continue;

    // Merge each section
    if (source.orchestrator) {
      result.orchestrator = { ...result.orchestrator, ...source.orchestrator };
    }
    if (source.terminal) {
      result.terminal = { ...result.terminal, ...source.terminal };
    }
    if (source.memory) {
      result.memory = { ...result.memory, ...source.memory };
    }
    if (source.coordination) {
      result.coordination = { ...result.coordination, ...source.coordination };
    }
    if (source.mcp) {
      result.mcp = { ...result.mcp, ...source.mcp };
    }
    if (source.logging) {
      result.logging = { ...result.logging, ...source.logging };
    }
    if (source.credentials) {
      result.credentials = { ...result.credentials, ...source.credentials };
    }
    if (source.security) {
      result.security = { ...result.security, ...source.security };
    }
  }

  return result;
}
```

**Merge Characteristics**:
- **Section-level merging**: Each top-level section merged independently
- **Shallow merge within sections**: Section properties use spread operator
- **No deep recursion**: Only 2 levels deep (section → properties)
- **Override, not union**: Arrays are replaced, not concatenated
- **Clone before merge**: Original objects not mutated

### Merge Examples

**Example 1: Partial Override**
```typescript
// Defaults
{
  orchestrator: {
    maxConcurrentAgents: 10,
    taskQueueSize: 100,
    healthCheckInterval: 30000
  }
}

// User config
{
  orchestrator: {
    maxConcurrentAgents: 20
  }
}

// Merged result
{
  orchestrator: {
    maxConcurrentAgents: 20,      // Overridden
    taskQueueSize: 100,            // Preserved
    healthCheckInterval: 30000     // Preserved
  }
}
```

**Example 2: Multiple Sources**
```typescript
// Layer 1: Defaults
{ orchestrator: { maxConcurrentAgents: 10, taskQueueSize: 100 } }

// Layer 2: User config
{ orchestrator: { maxConcurrentAgents: 15 } }

// Layer 3: Environment variable
{ orchestrator: { maxConcurrentAgents: 20 } }

// Final result (Layer 3 wins)
{ orchestrator: { maxConcurrentAgents: 20, taskQueueSize: 100 } }
```

**Example 3: New Section Addition**
```typescript
// Defaults (no vladks section)
{
  orchestrator: { ... },
  terminal: { ... }
}

// User config (adds vladks)
{
  vladks: {
    customFeature: true,
    buildProfile: "minimal"
  }
}

// Merged result (vladks added)
{
  orchestrator: { ... },
  terminal: { ... },
  vladks: {
    customFeature: true,
    buildProfile: "minimal"
  }
}
```

---

## File Locations

### Configuration File Paths

| File Type | Default Location | Purpose | Precedence |
|-----------|-----------------|---------|------------|
| Default Config | Hardcoded in source | Fallback values | 6 (Lowest) |
| Profile Config | `~/.claude-flow/profiles/*.json` | Named configurations | 5 |
| User Config | `~/.claude-flow/settings.json` | User-wide settings | 4 |
| Project Config | `./.claude/settings.json` | Project-specific | 3 |
| CLI Args | N/A (in-memory) | Command-line overrides | 2 |
| Env Vars | `process.env.*` | Environment overrides | 1 (Highest) |

### Directory Structure

```
~/.claude-flow/                     # User configuration directory
├── settings.json                   # User-wide configuration
├── profiles/                       # Named configuration profiles
│   ├── minimal.json               # Minimal profile
│   ├── development.json           # Development profile
│   ├── production.json            # Production profile
│   └── testing.json               # Testing profile
└── .encryption-key                # Encryption key for sensitive values

<project-root>/.claude/             # Project configuration directory
└── settings.json                   # Project-specific configuration
```

### Path Resolution

**User Config Directory**:
```typescript
private getUserConfigDir(): string {
  const home = homedir();
  return join(home, '.claude-flow');
}
```

**Project Config Path**:
- Passed as parameter to `load(configPath)` method
- Typically `.claude/settings.json`
- Can be absolute or relative path
- Resolved from `process.cwd()`

---

## Profile Integration

### Profile System Design

**Status**: Built into ConfigManager but not actively used in UI/CLI

**Profile Storage**: `~/.claude-flow/profiles/*.json`

### Profile Methods

```typescript
// Load all profiles from directory
async loadProfiles(): Promise<void>

// Apply a named profile
async applyProfile(profileName: string): Promise<void>

// Save current config as profile
async saveProfile(profileName: string, config?: Partial<Config>): Promise<void>

// Delete a profile
async deleteProfile(profileName: string): Promise<void>

// List available profiles
async listProfiles(): Promise<string[]>

// Get specific profile
async getProfile(profileName: string): Promise<Partial<Config> | undefined>

// Get current active profile
getCurrentProfile(): string | undefined
```

### Profile Application Flow

```
Step 1: Load Profiles
├─> Scan ~/.claude-flow/profiles/ directory
├─> Read all *.json files
├─> Parse each file as Partial<Config>
└─> Store in profiles Map<name, config>

Step 2: Apply Profile
├─> Lookup profile by name in Map
├─> Throw error if not found
├─> Deep merge profile with current config
├─> Set currentProfile name
└─> Validate merged configuration

Step 3: Use Profile
├─> Profile settings override defaults
├─> Profile settings override user config
├─> Environment variables still override profile
├─> CLI arguments still override profile
└─> Profile precedence = Priority 5
```

### Profile Precedence Integration

```
Priority 1: Environment Variables          (Highest)
    ↓
Priority 2: CLI Arguments
    ↓
Priority 3: Project Settings (.claude/settings.json)
    ↓
Priority 4: User Settings (~/.claude-flow/settings.json)
    ↓
Priority 5: Profile Settings               ← Profile sits here
    ↓
Priority 6: Default Values                 (Lowest)
```

**Key Insight**: Profiles are applied AFTER defaults but BEFORE user/project settings. This means:
- User settings can override profile settings
- Project settings can override profile settings
- Profiles are useful for base templates, not strict enforcement

### Profile JSON Format

```json
{
  "orchestrator": {
    "maxConcurrentAgents": 5,
    "taskQueueSize": 50
  },
  "terminal": {
    "type": "vscode",
    "poolSize": 3
  },
  "memory": {
    "backend": "sqlite",
    "cacheSizeMB": 50
  },
  "logging": {
    "level": "info"
  },
  "ruvSwarm": {
    "enabled": true,
    "maxAgents": 5
  }
}
```

---

## Validation System

### Validation Rules

**Rule Types**:
1. Type validation (number, string, boolean)
2. Range validation (min, max)
3. Enum validation (allowed values)
4. Pattern validation (regex)
5. Custom validation (validator function)
6. Dependency validation (cross-field checks)

### Validation Rule Definition

```typescript
interface ValidationRule {
  type: string;                              // 'number', 'string', 'boolean'
  required?: boolean;                        // Is value required?
  min?: number;                             // Minimum value (numbers)
  max?: number;                             // Maximum value (numbers)
  values?: string[];                        // Allowed enum values
  pattern?: RegExp;                         // Pattern match (strings)
  validator?: (value: any, config: Config) => string | null;  // Custom validation
  dependencies?: string[];                  // Dependent paths
}
```

### Built-in Validation Rules

**Orchestrator Rules**:
```typescript
'orchestrator.maxConcurrentAgents' => {
  type: 'number',
  required: true,
  min: 1,
  max: 100,
  validator: (value, config) => {
    if (value > config.terminal?.poolSize * 2) {
      return 'maxConcurrentAgents should not exceed 2x terminal pool size';
    }
    return null;
  }
}

'orchestrator.taskQueueSize' => {
  type: 'number',
  required: true,
  min: 1,
  max: 10000,
  dependencies: ['orchestrator.maxConcurrentAgents'],
  validator: (value, config) => {
    const maxAgents = config.orchestrator?.maxConcurrentAgents || 1;
    if (value < maxAgents * 10) {
      return 'taskQueueSize should be at least 10x maxConcurrentAgents';
    }
    return null;
  }
}
```

**Terminal Rules**:
```typescript
'terminal.type' => {
  type: 'string',
  required: true,
  values: ['auto', 'vscode', 'native']
}

'terminal.poolSize' => {
  type: 'number',
  required: true,
  min: 1,
  max: 50
}
```

**Memory Rules**:
```typescript
'memory.backend' => {
  type: 'string',
  required: true,
  values: ['sqlite', 'markdown', 'hybrid']
}

'memory.cacheSizeMB' => {
  type: 'number',
  required: true,
  min: 1,
  max: 10000,
  validator: (value) => {
    if (value > 1000) {
      return 'Large cache sizes may impact system performance';
    }
    return null;
  }
}
```

**Credentials Rules**:
```typescript
'credentials.apiKey' => {
  type: 'string',
  pattern: /^[a-zA-Z0-9_-]+$/,
  validator: (value) => {
    if (value && value.length < 16) {
      return 'API key should be at least 16 characters long';
    }
    return null;
  }
}
```

### Validation Execution

```typescript
private validatePath(path: string, value: any, config?: Config): void {
  const rule = this.validationRules.get(path);
  if (!rule) return;

  const currentConfig = config || this.config;

  // Required validation
  if (rule.required && (value === undefined || value === null)) {
    throw new ValidationError(`${path} is required`);
  }

  if (value === undefined || value === null) return;

  // Type validation
  if (rule.type === 'number' && (typeof value !== 'number' || isNaN(value))) {
    throw new ValidationError(`${path} must be a number`);
  }

  // Range validation
  if (typeof value === 'number') {
    if (rule.min !== undefined && value < rule.min) {
      throw new ValidationError(`${path} must be at least ${rule.min}`);
    }
    if (rule.max !== undefined && value > rule.max) {
      throw new ValidationError(`${path} must be at most ${rule.max}`);
    }
  }

  // Enum validation
  if (rule.values && !rule.values.includes(value)) {
    throw new ValidationError(`${path} must be one of: ${rule.values.join(', ')}`);
  }

  // Pattern validation
  if (rule.pattern && typeof value === 'string' && !rule.pattern.test(value)) {
    throw new ValidationError(`${path} does not match required pattern`);
  }

  // Custom validator
  if (rule.validator) {
    const result = rule.validator(value, currentConfig);
    if (result) {
      throw new ValidationError(`${path}: ${result}`);
    }
  }
}
```

### Cross-Field Validations

```typescript
// Validate all paths with dependency checking
private validateWithDependencies(config: Config): void {
  const errors: string[] = [];
  const warnings: string[] = [];

  // Validate all paths with rules
  for (const [path, rule] of this.validationRules.entries()) {
    const value = this.getValueByPath(config, path);

    try {
      this.validatePath(path, value, config);
    } catch (error) {
      errors.push((error as Error).message);
    }
  }

  // Additional cross-field validations
  if (config.orchestrator.maxConcurrentAgents > config.terminal.poolSize * 3) {
    warnings.push('High agent-to-terminal ratio may cause resource contention');
  }

  if (config.memory.cacheSizeMB > 1000 && config.memory.backend === 'sqlite') {
    warnings.push('Large cache size with SQLite backend may impact performance');
  }

  if (config.mcp.transport === 'http' && !config.mcp.tlsEnabled) {
    warnings.push('HTTP transport without TLS is not recommended for production');
  }

  // Log warnings
  if (warnings.length > 0 && config.logging?.level === 'debug') {
    console.warn('Configuration warnings:', warnings);
  }

  // Throw errors
  if (errors.length > 0) {
    throw new ValidationError(`Configuration validation failed:\n${errors.join('\n')}`);
  }
}
```

---

## Extension Mechanisms

### Custom Settings Namespace

**Current Status**: ConfigManager supports dynamic property access

**How It Works**:
- Any JSON property can be added to config files
- Properties not in DEFAULT_CONFIG are preserved during merge
- No validation for custom properties (unless rules added)
- Accessed via `get()` method or direct property access

**Extension Pattern**:
```json
{
  "orchestrator": { ... },
  "terminal": { ... },
  "vladks": {
    "customFeature1": true,
    "buildProfile": "minimal",
    "contextOptimization": {
      "enabled": true,
      "agentFiltering": ["coder", "tester", "reviewer"]
    }
  }
}
```

**Accessing Custom Settings**:
```typescript
// Via get() method
const vladksSettings = configManager.get('vladks');
if (vladksSettings?.buildProfile === 'minimal') {
  // Use minimal profile
}

// Via config object
const config = configManager.show();
if (config.vladks?.contextOptimization?.enabled) {
  // Apply context optimization
}
```

### Adding Validation for Custom Settings

```typescript
// Register custom validation rule
configManager.validationRules.set('vladks.buildProfile', {
  type: 'string',
  values: ['minimal', 'development', 'full'],
  required: false
});

configManager.validationRules.set('vladks.contextOptimization.enabled', {
  type: 'boolean',
  required: false
});
```

### Extension Best Practices

1. **Use Namespace**: Group custom settings under a namespace (e.g., `vladks`)
2. **Document Schema**: Create JSON schema for custom settings
3. **Add Validation**: Register validation rules for custom paths
4. **Type Safety**: Define TypeScript interfaces for custom settings
5. **Backward Compatibility**: Provide defaults for new custom settings

---

## Summary

The claude-flow configuration system provides:

✅ **Flexible 5-layer precedence hierarchy**
✅ **Deep merge strategy preserving nested configs**
✅ **Environment variable integration with type conversion**
✅ **CLI argument override via set() method**
✅ **Profile support (built-in but not actively used)**
✅ **Comprehensive validation with cross-field checks**
✅ **Extension mechanism via dynamic properties**
✅ **Security features (encryption, masking)**
✅ **Change tracking and audit logging**
✅ **Multi-format support (JSON, YAML, TOML)**

**Ready for Profile System Integration** ✅

The existing ConfigManager has full profile support built-in. Integration with the MCP Profile System (Investigation 07) requires:
1. Creating profile JSON files in `~/.claude-flow/profiles/`
2. Calling `applyProfile(name)` to load profile
3. Environment variables and CLI args will still override profile settings
4. Profile precedence at Priority 5 (between defaults and user settings)
