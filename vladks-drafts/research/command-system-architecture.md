# Slash Command System Architecture

**Research Date**: 2025-10-09
**Project**: claude-flow (vladks fork)
**Scope**: Area 2 - Command System Research

## Executive Summary

Claude-flow uses a **hybrid command architecture** combining:

1. **CLI Commands**: Registered in `src/cli/command-registry.js` (48+ core commands)
2. **Slash Commands**: Markdown files in `.claude/commands/**/*.md` (~100+ commands)

The slash command system leverages **Claude Code's native markdown parsing** - commands are discovered directly from the filesystem without explicit loader code in claude-flow.

## 1. Command Discovery

### 1.1 Directory Structure

```
.claude/commands/
├── analysis/
│   ├── README.md
│   ├── bottleneck-detect.md
│   ├── performance-report.md
│   └── token-usage.md
├── automation/
│   ├── README.md
│   ├── auto-agent.md
│   ├── smart-spawn.md
│   └── workflow-select.md
├── coordination/
│   ├── README.md
│   ├── agent-spawn.md
│   ├── swarm-init.md
│   └── task-orchestrate.md
├── flow-nexus/
│   ├── app-store.md
│   ├── sandbox.md
│   ├── neural-network.md
│   └── [6 more...]
├── github/
│   ├── README.md
│   ├── code-review-swarm.md
│   ├── github-modes.md
│   └── [12 more...]
├── hooks/
│   ├── README.md
│   ├── pre-task.md
│   ├── post-task.md
│   ├── setup.md
│   └── overview.md
├── memory/
│   ├── usage.md
│   └── neural.md
├── monitoring/
│   ├── status.md
│   └── agents.md
├── optimization/
│   ├── auto-topology.md
│   └── parallel-execution.md
├── pair/
│   ├── commands.md
│   ├── config.md
│   ├── examples.md
│   ├── modes.md
│   ├── session.md
│   └── start.md
├── sparc/
│   ├── architect.md
│   ├── coder.md
│   ├── tdd.md
│   ├── debugger.md
│   └── [10 more...]
├── stream-chain/
│   ├── pipeline.md
│   └── run.md
├── swarm/
│   ├── analysis.md
│   ├── development.md
│   ├── examples.md
│   ├── maintenance.md
│   ├── optimization.md
│   ├── research.md
│   └── testing.md
├── training/
│   ├── neural-patterns.md
│   └── specialization.md
└── verify/
    ├── check.md
    └── start.md
```

**Total**: 100+ command files organized into 20+ categories

### 1.2 Discovery Mechanism

**Key Finding**: Claude-flow does **NOT** implement a custom command loader. Instead:

1. Commands are created during `npx claude-flow init` by:
   - `src/cli/simple-commands/init/agent-copier.js` - Copies from npm package
   - `src/cli/simple-commands/init/template-copier.js` - Copies from templates
   - `src/cli/simple-commands/init/copy-revised-templates.js` - Copies revised templates

2. Claude Code **natively discovers** `.md` files in `.claude/commands/`:
   - No registration required
   - No explicit loader code
   - Filesystem-based discovery
   - Automatic namespace mapping

### 1.3 Command Sources

Commands are copied from three locations:

```javascript
// From src/cli/simple-commands/init/agent-copier.js
const packageCommandsDir = join(__dirname, '../../../../.claude/commands'); // npm package
const localCommandsDir = '/workspaces/claude-code-flow/.claude/commands';   // dev environment
const cwdCommandsDir = join(process.cwd(), '.claude/commands');             // current directory

// Priority: Check each location in order
// Copy all .md files recursively
```

**Copy Process**:
1. Detect source directory (npm package or local dev)
2. Create target `.claude/commands/` structure
3. Recursively copy all `.md` files
4. Preserve directory structure for namespacing

## 2. Markdown Structure Specification

### 2.1 Required Sections

All command files follow this structure:

```markdown
# command-name

Brief description (1-2 sentences)

## Usage

```bash
npx claude-flow <category> <command> [options]
```

## Options

- `--option-name, -o <type>` - Description (default: value)
- `--flag-name` - Boolean flag description

## Examples

### Example category 1

```bash
npx claude-flow example command --option value
```

### Example category 2

```bash
npx claude-flow example command --other-option value
```

## Features (optional)

### Feature 1

Description with details

### Feature 2

Description with details

## Integration (optional)

How this command integrates with Claude Code or MCP

## Output (optional)

Expected output format or structure

## See Also (optional)

- `other command` - Related command
```

### 2.2 Markdown Parsing Convention

**Command Name**: Extracted from `# heading` (H1)
- Format: `# command-name` or `# command name`
- Maps to: `/command-name` or `/command-name-from-parent`

**Namespace**: Determined by directory structure
- `analysis/bottleneck-detect.md` → `/analysis-bottleneck-detect`
- `coordination/swarm-init.md` → `/coordination-swarm-init` or `/swarm-init`
- `sparc/coder.md` → `/sparc-coder` or `/coder`

**Description**: First paragraph after H1

**Usage**: Content in `## Usage` section

**Options**: List items in `## Options` section

**Examples**: Code blocks in `## Examples` section

### 2.3 Real-World Examples

#### Example 1: hooks/pre-task.md

```markdown
# hook pre-task

Execute pre-task preparations and context loading.

## Usage

```bash
npx claude-flow hook pre-task [options]
```

## Options

- `--description, -d <text>` - Task description for context
- `--auto-spawn-agents` - Automatically spawn required agents (default: true)
- `--load-memory` - Load relevant memory from previous sessions
- `--optimize-topology` - Select optimal swarm topology

## Examples

### Basic pre-task hook

```bash
npx claude-flow hook pre-task --description "Implement user authentication"
```

### With memory loading

```bash
npx claude-flow hook pre-task -d "Continue API development" --load-memory
```
```

#### Example 2: coordination/swarm-init.md

```markdown
# swarm init

Initialize a Claude Flow swarm with specified topology and configuration.

## Usage

```bash
npx claude-flow swarm init [options]
```

## Options

- `--topology, -t <type>` - Swarm topology: mesh, hierarchical, ring, star (default: hierarchical)
- `--max-agents, -m <number>` - Maximum number of agents (default: 8)
- `--strategy, -s <type>` - Execution strategy: balanced, parallel, sequential (default: parallel)

## Examples

### Basic initialization

```bash
npx claude-flow swarm init
```

### Mesh topology for research

```bash
npx claude-flow swarm init --topology mesh --max-agents 5 --strategy balanced
```

## Topologies

### Mesh

- All agents connect to all others
- Best for: Research, exploration, brainstorming

### Hierarchical

- Tree structure with clear command chain
- Best for: Development, structured tasks, large projects
```

#### Example 3: sparc/coder.md

```markdown
# SPARC Coder Mode

## Purpose
Autonomous code generation with batch file operations.

## Activation

### Option 1: Using MCP Tools (Preferred in Claude Code)
```javascript
mcp__claude-flow__sparc_mode {
  mode: "coder",
  task_description: "implement user authentication",
  options: {
    test_driven: true,
    parallel_edits: true
  }
}
```

### Option 2: Using NPX CLI (Fallback when MCP not available)
```bash
npx claude-flow sparc run coder "implement user authentication"
```

## Core Capabilities
- Feature implementation
- Code refactoring
- Bug fixes
- API development
```

### 2.4 Special Patterns

#### README.md Files

Used for category documentation:

```markdown
# Analysis Commands

Commands for analysis operations in Claude Flow.

## Available Commands

- [bottleneck-detect](./bottleneck-detect.md)
- [token-usage](./token-usage.md)
- [performance-report](./performance-report.md)
```

**Purpose**:
- Category overview
- Command index
- May or may not map to a slash command

#### Nested Directories

```
sparc/
├── README.md               # Category overview
├── architect.md            # /sparc-architect
├── coder.md               # /sparc-coder
└── batch-executor.md      # /sparc-batch-executor
```

**Namespace Mapping**:
- Parent directory becomes command prefix
- Maintains clear organization
- Prevents name collisions

## 3. Command Namespacing

### 3.1 Namespace Rules

**Pattern 1: Category Prefix**
```
Directory: .claude/commands/coordination/swarm-init.md
Command: /coordination-swarm-init OR /swarm-init
Namespace: coordination
```

**Pattern 2: Direct Mapping**
```
Directory: .claude/commands/pair/start.md
Command: /pair-start OR /start
Namespace: pair
```

**Pattern 3: Nested Categories**
```
Directory: .claude/commands/flow-nexus/sandbox.md
Command: /flow-nexus-sandbox
Namespace: flow-nexus
```

### 3.2 Namespace Ambiguity

**Claude Code Behavior** (inferred from structure):

1. **Full Path Preferred**: `/category-command` is unambiguous
2. **Short Name Available**: `/command` may work if unique
3. **Context Sensitive**: Claude Code may use context to resolve ambiguity

**Example Ambiguities**:
- `swarm/development.md` and `workflows/development.md` both exist
- Full paths recommended: `/swarm-development` vs `/workflows-development`

### 3.3 Organization Patterns

**By Function**:
```
analysis/     - Performance and diagnostics
automation/   - Intelligent automation
coordination/ - Swarm orchestration
github/       - GitHub workflows
hooks/        - Lifecycle events
memory/       - Memory management
monitoring/   - Real-time monitoring
optimization/ - Performance tuning
training/     - Neural learning
```

**By Agent Type**:
```
sparc/        - SPARC development modes
pair/         - Pair programming
swarm/        - Swarm strategies
```

**By Integration**:
```
flow-nexus/   - Flow Nexus platform
stream-chain/ - Multi-agent pipelines
verify/       - Verification system
```

## 4. Help System Integration

### 4.1 Help Text Extraction

**CLI Commands** (`src/cli/help-formatter.js` + `src/cli/help-text.js`):

```javascript
export class HelpFormatter {
  static formatHelp(info) {
    const sections = [];
    sections.push(this.formatSection('NAME', [`${info.name} - ${info.description}`]));
    sections.push(this.formatSection('SYNOPSIS', [info.usage]));
    sections.push(this.formatSection('OPTIONS', this.formatOptions(info.options)));
    sections.push(this.formatSection('EXAMPLES', info.examples));
    // ...
  }
}
```

**Key Methods**:
- `formatHelp(info)` - Generate formatted help output
- `formatSection(title, content)` - Format help sections
- `formatCommands(commands)` - Format command lists
- `formatOptions(options)` - Format option descriptions
- `stripFormatting(text)` - Remove ANSI codes and emojis

**Usage**:
```javascript
// In command-registry.js
export function showCommandHelp(name) {
  const command = commandRegistry.get(name);
  const helpInfo = {
    name: `claude-flow ${name}`,
    description: command.description,
    usage: `claude-flow ${command.usage}`,
    examples: command.examples,
    options: command.options
  };
  console.log(HelpFormatter.formatHelp(helpInfo));
}
```

### 4.2 Slash Command Help

**No Explicit Help System Found** for `.claude/commands/**/*.md`

**Inferred Behavior**:
- Claude Code likely parses markdown directly
- Uses `## Usage`, `## Options`, `## Examples` sections
- May display inline in chat or via `/help` command

**Evidence**:
- No help extraction code in claude-flow
- Markdown structure is self-documenting
- Follows common documentation patterns

### 4.3 Help Command Structure

From `src/cli/help-text.js`:

```javascript
export const MAIN_HELP = `
🌊 Claude-Flow v${VERSION} - Enterprise-Grade AI Agent Orchestration Platform

USAGE:
  npx claude-flow <command> [options]

📋 CORE COMMANDS:
  init                     Initialize Claude Flow
  start [--swarm]          Start orchestration system
  swarm <objective>        Multi-agent swarm coordination
  agent <action>           Agent management
  sparc <mode>             SPARC development modes
  // ...
`;

export const COMMAND_HELP = {
  verify: `...`,
  truth: `...`,
  pair: `...`,
  // ...
};
```

**CLI Help Structure**:
1. Main help: Overview + command list
2. Command help: Detailed usage per command
3. Formatted output using `HelpFormatter`

**Slash Command Help Structure** (inferred):
1. Parsed from markdown sections
2. Displayed in chat context
3. May support `/help <command>` syntax

## 5. Command Lifecycle

### 5.1 Registration Lifecycle (CLI Commands)

```javascript
// 1. Define command in command-registry.js
commandRegistry.set('swarm', {
  handler: swarmCommand,
  description: 'Swarm-based AI agent coordination',
  usage: 'swarm <objective> [options]',
  examples: ['swarm "Build a REST API"'],
});

// 2. Register at startup
registerCoreCommands();

// 3. Execute via CLI
executeCommand('swarm', ['Build a REST API'], { parallel: true });

// 4. Track performance
await trackCommandExecution(name, command.handler, subArgs, flags);
```

### 5.2 Discovery Lifecycle (Slash Commands)

```javascript
// 1. Created during init
// src/cli/simple-commands/init/agent-copier.js
async function copyCommandFiles(targetDir) {
  const sourceCommandsDir = detectSourceLocation();
  const targetCommandsDir = join(targetDir, '.claude/commands');

  await copyRecursive(sourceCommandsDir, targetCommandsDir);
}

// 2. Discovered by Claude Code
// (No explicit code - handled by Claude Code runtime)
// Claude Code scans .claude/commands/**/*.md

// 3. Parsed on access
// (No explicit code - handled by Claude Code runtime)
// Markdown sections extracted for display

// 4. Invoked in chat
// User types: /swarm-init --topology mesh
// Claude Code executes based on parsed usage
```

### 5.3 Command Invocation Flow

**CLI Command Flow**:
```
User Input: claude-flow swarm "Build API"
    ↓
Parse args: command="swarm", args=["Build API"]
    ↓
Look up in registry: getCommand("swarm")
    ↓
Execute handler: swarmCommand(["Build API"], {})
    ↓
Track performance: trackCommandExecution(...)
    ↓
Return result
```

**Slash Command Flow** (inferred):
```
User Input: /swarm-init --topology mesh
    ↓
Claude Code parses: command="swarm-init", options={topology:"mesh"}
    ↓
Locate file: .claude/commands/coordination/swarm-init.md
    ↓
Extract usage: Parse ## Usage and ## Options sections
    ↓
Construct CLI call: npx claude-flow swarm init --topology mesh
    ↓
Execute via subprocess
    ↓
Display output in chat
```

### 5.4 Update Lifecycle

**CLI Commands**:
- Modified in source code: `src/cli/command-registry.js`
- Rebuilt: `npm run build`
- Published: `npm publish`
- Updated: `npm update claude-flow@alpha`

**Slash Commands**:
- Modified in npm package: `.claude/commands/**/*.md`
- Copied during: `npx claude-flow init --force`
- Or manually: Copy files to project's `.claude/commands/`
- No rebuild required (markdown files)

## 6. Command Creation Integration

### 6.1 Init Process

```javascript
// src/cli/simple-commands/init/index.js
export async function initCommand(args, flags) {
  const workingDir = process.cwd();

  // 1. Copy agents (includes commands)
  await copyAgentSystem(workingDir, {
    force: flags.force,
    quiet: flags.quiet
  });

  // 2. Create slash commands
  await createClaudeSlashCommands(workingDir);

  // 3. Create SPARC modes
  if (flags.sparc) {
    await createSparcStructure(workingDir);
  }

  // 4. Validate installation
  await validatePostInit(workingDir);
}
```

### 6.2 Agent Copier Integration

```javascript
// src/cli/simple-commands/init/agent-copier.js
export async function copyAgentSystem(targetDir, options = {}) {
  // Copy agents
  await copyAgentFiles(targetDir);

  // Copy commands (recursive)
  await copyCommandFiles(targetDir);

  // Report results
  const agentCount = await countAgents(targetDir);
  const commandCount = await countCommands(targetDir);

  console.log(`✓ Copied ${agentCount} agents and ${commandCount} commands`);
}
```

### 6.3 Template Copier Integration

```javascript
// src/cli/simple-commands/init/copy-revised-templates.js
export async function copyRevisedTemplates(targetDir) {
  const REPO_TEMPLATES_DIR = path.join(__dirname, '../../../../.claude/commands');
  const targetCommandsDir = path.join(targetDir, '.claude/commands');

  const categories = await fs.readdir(REPO_TEMPLATES_DIR);

  for (const category of categories) {
    const sourceCategoryDir = path.join(REPO_TEMPLATES_DIR, category);
    const targetCategoryDir = path.join(targetDir, '.claude/commands', category);

    await copyRecursive(sourceCategoryDir, targetCategoryDir);
  }
}
```

## 7. Extension Points

### 7.1 Adding New Commands (CLI)

**Step 1**: Create handler in `src/cli/simple-commands/<name>.js`:
```javascript
export async function myCommand(args, flags) {
  // Implementation
}
```

**Step 2**: Register in `src/cli/command-registry.js`:
```javascript
commandRegistry.set('my-command', {
  handler: myCommand,
  description: 'Description of my command',
  usage: 'my-command [options]',
  examples: ['my-command --option value'],
});
```

**Step 3**: Build and test:
```bash
npm run build
./claude-flow my-command --option value
```

### 7.2 Adding New Commands (Slash)

**Step 1**: Create markdown file:
```bash
mkdir -p .claude/commands/mycategory
cat > .claude/commands/mycategory/mycommand.md << 'EOF'
# my-command

Description

## Usage
```bash
npx claude-flow my-category my-command [options]
```

## Options
- `--option <value>` - Description

## Examples
```bash
npx claude-flow my-category my-command --option value
```
EOF
```

**Step 2**: Test in Claude Code:
```
/my-category-my-command --option value
```

**No build or restart required**

### 7.3 Modifying Existing Commands

**CLI Commands**:
1. Edit `src/cli/command-registry.js`
2. Update handler in `src/cli/simple-commands/<name>.js`
3. Update help text in `src/cli/help-text.js` (if needed)
4. Rebuild: `npm run build`

**Slash Commands**:
1. Edit `.claude/commands/<category>/<command>.md`
2. Update markdown sections
3. Save file
4. Immediately available (no rebuild)

## 8. Best Practices

### 8.1 Command Design

**CLI Commands**:
- Single responsibility
- Clear naming: verb-noun pattern
- Consistent option naming
- Comprehensive help text
- Error handling

**Slash Commands**:
- Consistent markdown structure
- Clear examples
- Option defaults documented
- See Also section for related commands

### 8.2 Naming Conventions

**CLI Commands**:
- Lowercase with hyphens: `swarm-init`, `agent-spawn`
- Subcommands supported: `memory query`, `config set`

**Slash Commands**:
- Lowercase with hyphens: `swarm-init`, `sparc-coder`
- Category prefix recommended: `/coordination-swarm-init`
- Avoid conflicts with short names

### 8.3 Documentation Standards

**Required Sections**:
1. H1 with command name
2. Brief description (1-2 sentences)
3. ## Usage section with bash example
4. ## Options section with list
5. ## Examples section with real examples

**Optional Sections**:
- ## Features - Detailed capabilities
- ## Integration - MCP/Claude Code integration
- ## Output - Expected output format
- ## See Also - Related commands

### 8.4 Organization Principles

**By Functionality**:
- Related commands grouped together
- Clear category boundaries
- Consistent naming within category

**By User Workflow**:
- Common tasks easily discoverable
- Related commands linked via "See Also"
- Progressive complexity (simple → advanced)

## 9. Advanced Patterns

### 9.1 Dynamic Command Generation

Commands can be generated programmatically:

```javascript
// From src/cli/simple-commands/init/claude-commands/slash-commands.js
const roomodesContent = await fs.readFile(roomodesPath, 'utf8');
const roomodes = JSON.parse(roomodesContent);

for (const mode of roomodes.customModes) {
  const commandPath = join(workingDir, '.claude', 'commands', 'sparc', `${mode.slug}.md`);
  const commandContent = createSparcSlashCommand(mode);
  await fs.writeFile(commandPath, commandContent);
}
```

**Use Cases**:
- SPARC modes from `.roomodes` config
- Project-specific commands
- Template-based generation

### 9.2 Command Composition

Commands can reference each other:

```markdown
# swarm init

## See Also

- `agent spawn` - Create swarm agents
- `task orchestrate` - Coordinate task execution
- `swarm status` - Check swarm state
```

**Benefits**:
- Discoverability
- Workflow guidance
- Context-aware help

### 9.3 Multi-Format Support

Commands support multiple invocation formats:

```markdown
### Option 1: Using MCP Tools (Preferred in Claude Code)
```javascript
mcp__claude-flow__sparc_mode { mode: "coder", ... }
```

### Option 2: Using NPX CLI (Fallback when MCP not available)
```bash
npx claude-flow sparc run coder "..."
```

### Option 3: Local Installation
```bash
./claude-flow sparc run coder "..."
```
```

**Use Cases**:
- MCP integration preferred
- CLI fallback for scripting
- Local dev environments

## 10. Future Considerations

### 10.1 Potential Improvements

1. **Command Validation**:
   - Schema-based validation
   - Type checking for options
   - Example testing

2. **Interactive Help**:
   - `/help <command>` with autocomplete
   - Option suggestions
   - Example selection

3. **Command Search**:
   - Fuzzy search across commands
   - Tag-based filtering
   - Keyword search

4. **Version Management**:
   - Command versioning
   - Deprecation warnings
   - Migration guides

### 10.2 Extension System

**Custom Command Loaders**:
```javascript
// Potential future API
commandLoader.register('.mdc', markdownCompilerLoader);
commandLoader.register('.yml', yamlCommandLoader);
```

**Plugin Support**:
```javascript
// Potential future API
claudeFlow.plugins.register('my-plugin', {
  commands: ['custom-command'],
  namespace: 'myplugin'
});
```

## Conclusion

Claude-flow's slash command system is:

1. **File-Based**: Commands are markdown files in `.claude/commands/`
2. **Self-Documenting**: Markdown structure provides help text
3. **Namespace-Aware**: Directory structure maps to command namespaces
4. **Zero-Registration**: Claude Code discovers commands without loader code
5. **Extension-Friendly**: Add commands by creating markdown files

The hybrid architecture (CLI + Slash) provides:
- **CLI**: Programmatic control, testing, automation
- **Slash**: Natural language interface, context-aware execution, no build step

This design enables rapid command creation while maintaining consistency through markdown conventions.
