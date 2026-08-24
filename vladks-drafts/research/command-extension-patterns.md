# Slash Command Extension Patterns

**Research Date**: 2025-10-09
**Project**: claude-flow (vladks fork)
**Purpose**: Practical patterns for extending claude-flow command system

## Pattern Catalog

### Pattern 1: Add New Markdown-Only Command

**Difficulty**: ⭐ Beginner
**Build Required**: ❌ No
**Testing**: Manual in Claude Code

#### Use Case

Add a simple command that provides documentation or triggers existing functionality.

#### Implementation Steps

**Step 1**: Create directory structure
```bash
mkdir -p .claude/commands/mycommand
```

**Step 2**: Create command file
```bash
cat > .claude/commands/mycommand/hello.md << 'EOF'
# hello

Greet the user with a friendly message.

## Usage

```bash
npx claude-flow mycommand hello [options]
```

## Options

- `--name, -n <name>` - Name to greet (default: World)
- `--enthusiastic` - Add extra enthusiasm

## Examples

### Basic greeting

```bash
npx claude-flow mycommand hello
```

Output: `Hello, World!`

### Personal greeting

```bash
npx claude-flow mycommand hello --name Alice
```

Output: `Hello, Alice!`

### Enthusiastic greeting

```bash
npx claude-flow mycommand hello --name Bob --enthusiastic
```

Output: `Hello, Bob!!!`

## Integration

This command can be invoked in Claude Code:

```
/mycommand-hello --name Alice
```

Or via MCP:

```javascript
// Executes: npx claude-flow mycommand hello --name Alice
```

## See Also

- `status` - Check system status
EOF
```

**Step 3**: Test in Claude Code
```
/mycommand-hello --name Test
```

#### Result

- Command immediately available
- No build or restart required
- Claude Code parses markdown for help

#### Verification Checklist

- [ ] File exists in `.claude/commands/mycommand/hello.md`
- [ ] Markdown has required sections (Usage, Options, Examples)
- [ ] Command accessible via `/mycommand-hello` in Claude Code
- [ ] Options parsed correctly
- [ ] Examples show expected behavior

---

### Pattern 2: Add Command with Implementation

**Difficulty**: ⭐⭐ Intermediate
**Build Required**: ✅ Yes
**Testing**: Unit tests + integration tests

#### Use Case

Add a command that requires custom logic, API calls, or database operations.

#### Implementation Steps

**Step 1**: Create handler file
```javascript
// src/cli/simple-commands/mycommand.js

export async function myCommand(args, flags) {
  const subcommand = args[0];

  if (!subcommand) {
    console.log('❌ Subcommand required');
    console.log('Usage: mycommand <hello|goodbye> [options]');
    return;
  }

  switch (subcommand) {
    case 'hello':
      return await helloSubcommand(args.slice(1), flags);
    case 'goodbye':
      return await goodbyeSubcommand(args.slice(1), flags);
    default:
      console.log(`❌ Unknown subcommand: ${subcommand}`);
      return;
  }
}

async function helloSubcommand(args, flags) {
  const name = flags.name || flags.n || 'World';
  const message = `Hello, ${name}!`;
  const output = flags.enthusiastic ? `${message}!!` : message;

  console.log(output);

  // Store in memory
  if (flags.remember) {
    await storeGreeting(name, output);
  }

  return { success: true, message: output };
}

async function goodbyeSubcommand(args, flags) {
  const name = flags.name || flags.n || 'World';
  console.log(`Goodbye, ${name}!`);
  return { success: true };
}

async function storeGreeting(name, message) {
  // Store in claude-flow memory
  const { MemoryStore } = await import('../core/memory/memory-store.js');
  const memory = new MemoryStore();
  await memory.set(`greetings/${name}`, message);
}
```

**Step 2**: Register in command-registry.js
```javascript
// src/cli/command-registry.js

import { myCommand } from './simple-commands/mycommand.js';

export function registerCoreCommands() {
  // ... existing commands ...

  commandRegistry.set('mycommand', {
    handler: myCommand,
    description: 'Greeting and farewell commands',
    usage: 'mycommand <hello|goodbye> [options]',
    examples: [
      'mycommand hello --name Alice',
      'mycommand goodbye --name Bob',
      'mycommand hello --enthusiastic --remember'
    ],
    details: `
Greeting Commands:
  • hello: Greet someone by name
  • goodbye: Say farewell

Options:
  --name, -n <name>  Name to greet (default: World)
  --enthusiastic     Add extra enthusiasm (hello only)
  --remember         Store greeting in memory (hello only)
    `
  });
}
```

**Step 3**: Create markdown documentation
```bash
cat > .claude/commands/mycommand/hello.md << 'EOF'
# mycommand hello

Greet the user with a friendly message.

## Usage

```bash
npx claude-flow mycommand hello [options]
```

## Options

- `--name, -n <name>` - Name to greet (default: World)
- `--enthusiastic` - Add extra enthusiasm
- `--remember` - Store greeting in memory

## Examples

### Basic greeting

```bash
npx claude-flow mycommand hello
```

### Personal greeting with memory

```bash
npx claude-flow mycommand hello --name Alice --remember
```

## Implementation

This command is implemented in `src/cli/simple-commands/mycommand.js`.

## See Also

- `mycommand goodbye` - Say farewell
- `memory query` - View stored greetings
EOF
```

**Step 4**: Build and test
```bash
# Build
npm run build

# Test CLI
./claude-flow mycommand hello --name Test

# Test in Claude Code
# /mycommand-hello --name Test
```

#### Result

- Command available via CLI and Claude Code
- Custom logic executed
- Memory integration works

#### Verification Checklist

- [ ] Handler file exists in `src/cli/simple-commands/mycommand.js`
- [ ] Command registered in `command-registry.js`
- [ ] Markdown documentation exists
- [ ] Build succeeds without errors
- [ ] CLI execution works
- [ ] Claude Code invocation works
- [ ] Options parsed correctly
- [ ] Memory integration functional

---

### Pattern 3: Add Namespaced Command Group

**Difficulty**: ⭐⭐ Intermediate
**Build Required**: ❌ No (markdown only) or ✅ Yes (with logic)
**Testing**: Multiple commands coordinated

#### Use Case

Create a group of related commands under a common namespace (e.g., `database/*`).

#### Implementation Steps

**Step 1**: Create namespace directory
```bash
mkdir -p .claude/commands/database
```

**Step 2**: Create category README
```bash
cat > .claude/commands/database/README.md << 'EOF'
# Database Commands

Commands for database operations and management.

## Available Commands

- [connect](./connect.md) - Connect to database
- [query](./query.md) - Execute SQL queries
- [migrate](./migrate.md) - Run database migrations
- [backup](./backup.md) - Create database backups

## Quick Start

```bash
# Connect to database
npx claude-flow database connect --url postgres://localhost/mydb

# Run query
npx claude-flow database query "SELECT * FROM users"

# Run migrations
npx claude-flow database migrate --up
```

## See Also

- `config` - Database configuration
- `status` - System status
EOF
```

**Step 3**: Create individual commands
```bash
# Command 1: Connect
cat > .claude/commands/database/connect.md << 'EOF'
# database connect

Connect to a database and verify connection.

## Usage

```bash
npx claude-flow database connect [options]
```

## Options

- `--url, -u <url>` - Database connection URL (required)
- `--verify` - Verify connection with test query
- `--save` - Save connection for future use

## Examples

### Connect to PostgreSQL

```bash
npx claude-flow database connect --url postgres://localhost/mydb --verify
```

### Connect and save

```bash
npx claude-flow database connect --url postgres://user:pass@host/db --save
```

## See Also

- `database query` - Execute queries
- `config set` - Save configuration
EOF

# Command 2: Query
cat > .claude/commands/database/query.md << 'EOF'
# database query

Execute SQL queries against connected database.

## Usage

```bash
npx claude-flow database query <sql> [options]
```

## Options

- `--format <type>` - Output format: json, table, csv (default: table)
- `--limit <n>` - Limit results (default: 100)
- `--export <file>` - Export results to file

## Examples

### Simple query

```bash
npx claude-flow database query "SELECT * FROM users LIMIT 10"
```

### Export to JSON

```bash
npx claude-flow database query "SELECT * FROM orders" --format json --export orders.json
```

## See Also

- `database connect` - Connect to database
EOF

# Command 3: Migrate
cat > .claude/commands/database/migrate.md << 'EOF'
# database migrate

Run database migrations.

## Usage

```bash
npx claude-flow database migrate [options]
```

## Options

- `--up` - Run pending migrations (default)
- `--down` - Rollback last migration
- `--to <version>` - Migrate to specific version
- `--dry-run` - Show what would be executed

## Examples

### Run pending migrations

```bash
npx claude-flow database migrate --up
```

### Rollback one migration

```bash
npx claude-flow database migrate --down
```

### Dry run to version

```bash
npx claude-flow database migrate --to 20250109 --dry-run
```

## See Also

- `database connect` - Connect to database
EOF
```

**Step 4**: Test namespace commands
```
/database-connect --url postgres://localhost/test
/database-query "SELECT 1"
/database-migrate --up --dry-run
```

#### Result

- Group of related commands under `database/`
- Category README provides overview
- Commands share common namespace

#### Verification Checklist

- [ ] Directory `.claude/commands/database/` exists
- [ ] README.md provides category overview
- [ ] Each command has its own `.md` file
- [ ] Commands accessible via `/database-*` pattern
- [ ] Cross-references via "See Also" work
- [ ] Consistent option naming across commands

---

### Pattern 4: Template-Based Command Generation

**Difficulty**: ⭐⭐⭐ Advanced
**Build Required**: ✅ Yes
**Testing**: Template system + generated commands

#### Use Case

Generate multiple similar commands from templates (e.g., CRUD operations for different entities).

#### Implementation Steps

**Step 1**: Create template
```javascript
// src/cli/simple-commands/init/templates/crud-command-template.js

export function createCrudCommands(entity, options = {}) {
  const {
    plural = `${entity}s`,
    fields = ['id', 'name'],
    hasTimestamps = true
  } = options;

  const commands = [];

  // CREATE command
  commands.push({
    filename: `${entity}/create.md`,
    content: `# ${entity} create

Create a new ${entity}.

## Usage

\`\`\`bash
npx claude-flow ${entity} create [options]
\`\`\`

## Options

${fields.map(field => `- \`--${field} <value>\` - ${capitalize(field)}`).join('\n')}

## Examples

### Create ${entity}

\`\`\`bash
npx claude-flow ${entity} create --name "Example" ${fields.slice(1).map(f => `--${f} value`).join(' ')}
\`\`\`

## See Also

- \`${entity} list\` - List ${plural}
- \`${entity} update\` - Update ${entity}
`
  });

  // READ/LIST command
  commands.push({
    filename: `${entity}/list.md`,
    content: `# ${entity} list

List all ${plural}.

## Usage

\`\`\`bash
npx claude-flow ${entity} list [options]
\`\`\`

## Options

- \`--limit <n>\` - Limit results (default: 100)
- \`--offset <n>\` - Offset for pagination
- \`--format <type>\` - Output format: json, table, csv

## Examples

\`\`\`bash
npx claude-flow ${entity} list --limit 50
\`\`\`
`
  });

  // UPDATE command
  commands.push({
    filename: `${entity}/update.md`,
    content: `# ${entity} update

Update an existing ${entity}.

## Usage

\`\`\`bash
npx claude-flow ${entity} update <id> [options]
\`\`\`

## Options

${fields.filter(f => f !== 'id').map(field => `- \`--${field} <value>\` - New ${field}`).join('\n')}

## Examples

\`\`\`bash
npx claude-flow ${entity} update 123 --name "Updated Name"
\`\`\`
`
  });

  // DELETE command
  commands.push({
    filename: `${entity}/delete.md`,
    content: `# ${entity} delete

Delete a ${entity}.

## Usage

\`\`\`bash
npx claude-flow ${entity} delete <id> [options]
\`\`\`

## Options

- \`--force\` - Skip confirmation

## Examples

\`\`\`bash
npx claude-flow ${entity} delete 123 --force
\`\`\`
`
  });

  return commands;
}

function capitalize(str) {
  return str.charAt(0).toUpperCase() + str.slice(1);
}
```

**Step 2**: Generate commands programmatically
```javascript
// Usage during init or via custom command
import { createCrudCommands } from './templates/crud-command-template.js';
import { promises as fs } from 'fs';
import { join } from 'path';

async function generateEntityCommands(targetDir, entities) {
  for (const entity of entities) {
    const commands = createCrudCommands(entity.name, entity.options);

    for (const cmd of commands) {
      const fullPath = join(targetDir, '.claude/commands', cmd.filename);
      await fs.mkdir(dirname(fullPath), { recursive: true });
      await fs.writeFile(fullPath, cmd.content);
      console.log(`✓ Created ${cmd.filename}`);
    }
  }
}

// Example usage
await generateEntityCommands('/path/to/project', [
  {
    name: 'user',
    options: {
      plural: 'users',
      fields: ['id', 'name', 'email', 'role']
    }
  },
  {
    name: 'task',
    options: {
      plural: 'tasks',
      fields: ['id', 'title', 'status', 'priority']
    }
  }
]);
```

**Step 3**: Integrate with init
```javascript
// src/cli/simple-commands/init/index.js

export async function initCommand(args, flags) {
  // ... existing init code ...

  if (flags.generateCrud) {
    const entities = flags.entities ? flags.entities.split(',') : [];
    await generateEntityCommands(workingDir, entities.map(name => ({
      name,
      options: {}
    })));
  }
}
```

**Step 4**: Use template generator
```bash
# Generate CRUD commands for entities
npx claude-flow init --generate-crud --entities user,task,project
```

#### Result

- Multiple commands generated from template
- Consistent structure across entities
- DRY (Don't Repeat Yourself) approach

#### Verification Checklist

- [ ] Template file exists
- [ ] Template generates valid markdown
- [ ] Generated commands follow conventions
- [ ] All CRUD operations covered
- [ ] Commands immediately usable
- [ ] Template configurable via options

---

## Common Errors and Solutions

### Error 1: Command Not Found

**Symptom**:
```
/mycommand-hello
Error: Command not found
```

**Causes**:
1. File not in `.claude/commands/`
2. Incorrect filename or extension
3. Claude Code cache issue

**Solutions**:
```bash
# Check file exists
ls -la .claude/commands/mycommand/hello.md

# Verify markdown format
head -20 .claude/commands/mycommand/hello.md

# Restart Claude Code (clear cache)
# In Claude Code: Command Palette > Reload Window
```

### Error 2: Options Not Parsed

**Symptom**:
```
/mycommand-hello --name Test
Options not recognized
```

**Causes**:
1. Incorrect option format in markdown
2. Missing `--` prefix
3. Type mismatch

**Solutions**:
```markdown
# ✅ CORRECT
- `--name, -n <value>` - Description

# ❌ WRONG
- name, -n <value> - Description (missing --)
- `--name <value>` Description (missing dash)
```

### Error 3: Command Executes Wrong Handler

**Symptom**:
```
/database-query "SELECT 1"
Error: Unknown command
```

**Causes**:
1. Handler not registered in `command-registry.js`
2. Incorrect command name mapping
3. Missing subcommand routing

**Solutions**:
```javascript
// Check registration
commandRegistry.has('database'); // should be true

// Check handler
const cmd = commandRegistry.get('database');
console.log(cmd.handler); // should be function

// Verify routing
async function databaseCommand(args, flags) {
  const subcommand = args[0]; // Must parse first arg
  switch (subcommand) {
    case 'query': return await querySubcommand(args.slice(1), flags);
    // ...
  }
}
```

### Error 4: Build Fails After Adding Command

**Symptom**:
```bash
npm run build
Error: Cannot resolve module
```

**Causes**:
1. Import path incorrect
2. Missing export
3. Syntax error

**Solutions**:
```javascript
// ✅ CORRECT
import { myCommand } from './simple-commands/mycommand.js';

// ❌ WRONG
import { myCommand } from './simple-commands/mycommand'; // missing .js
import myCommand from './simple-commands/mycommand.js'; // should be named import

// Check exports
export async function myCommand(args, flags) { } // ✅
export default async function myCommand(args, flags) { } // ❌ (use named export)
```

### Error 5: Command Works in CLI but not Claude Code

**Symptom**:
```bash
# Works
./claude-flow mycommand hello

# Doesn't work
/mycommand-hello
```

**Causes**:
1. Markdown file missing
2. Namespace mismatch
3. Usage section incorrect

**Solutions**:
```markdown
# Ensure markdown exists
.claude/commands/mycommand/hello.md

# Check namespace
# File: .claude/commands/mycommand/hello.md
# Claude Code expects: /mycommand-hello

# Verify usage section
## Usage

```bash
npx claude-flow mycommand hello [options]
```
```

---

## Testing Checklist

### Markdown-Only Command Testing

- [ ] File exists in `.claude/commands/<category>/<name>.md`
- [ ] H1 heading matches command name
- [ ] `## Usage` section shows correct syntax
- [ ] `## Options` section lists all flags
- [ ] `## Examples` section shows real examples
- [ ] Command accessible via `/category-name` in Claude Code
- [ ] Options parse correctly
- [ ] Help text displays correctly

### Command with Implementation Testing

**CLI Testing**:
- [ ] Command registered in `command-registry.js`
- [ ] Handler file exists in `src/cli/simple-commands/`
- [ ] Build succeeds: `npm run build`
- [ ] CLI execution works: `./claude-flow <command>`
- [ ] Options parsed correctly
- [ ] Error handling works
- [ ] Output formatted correctly

**Integration Testing**:
- [ ] Markdown file exists
- [ ] Claude Code invocation works
- [ ] MCP integration works (if applicable)
- [ ] Memory integration works (if applicable)
- [ ] Cross-command references work

**Unit Testing**:
```javascript
// src/cli/simple-commands/__tests__/mycommand.test.js
import { describe, it, expect } from 'vitest';
import { myCommand } from '../mycommand.js';

describe('mycommand', () => {
  it('should greet with default name', async () => {
    const result = await myCommand(['hello'], {});
    expect(result.message).toBe('Hello, World!');
  });

  it('should greet with custom name', async () => {
    const result = await myCommand(['hello'], { name: 'Alice' });
    expect(result.message).toBe('Hello, Alice!');
  });

  it('should add enthusiasm when flag set', async () => {
    const result = await myCommand(['hello'], {
      name: 'Bob',
      enthusiastic: true
    });
    expect(result.message).toBe('Hello, Bob!!!');
  });
});
```

---

## Best Practices Summary

### DO:
✅ Use consistent markdown structure
✅ Include real, working examples
✅ Document all options with defaults
✅ Cross-reference related commands
✅ Test in both CLI and Claude Code
✅ Follow naming conventions
✅ Provide clear error messages
✅ Write unit tests for handlers

### DON'T:
❌ Mix CLI-only and slash-only commands
❌ Use relative paths in examples
❌ Skip required markdown sections
❌ Hardcode absolute paths
❌ Forget to document defaults
❌ Use inconsistent option naming
❌ Skip error handling
❌ Omit "See Also" section

---

## Quick Reference

### Minimum Viable Command (Markdown Only)

```markdown
# command-name

Brief description

## Usage

```bash
npx claude-flow category command [options]
```

## Options

- `--option <value>` - Description

## Examples

```bash
npx claude-flow category command --option value
```
```

### Minimum Viable Command (With Handler)

**Handler**:
```javascript
export async function myCommand(args, flags) {
  console.log('Hello!');
  return { success: true };
}
```

**Registration**:
```javascript
commandRegistry.set('my-command', {
  handler: myCommand,
  description: 'Description',
  usage: 'my-command [options]'
});
```

**Markdown**: (same as markdown-only pattern)

---

## Conclusion

These patterns cover 90% of command extension scenarios:

1. **Pattern 1**: Quick documentation commands (no build)
2. **Pattern 2**: Full-featured commands with logic (requires build)
3. **Pattern 3**: Organized command groups (namespace)
4. **Pattern 4**: Automated command generation (templates)

Choose the pattern that matches your requirements:
- Need it fast? → Pattern 1
- Need custom logic? → Pattern 2
- Building a feature? → Pattern 3
- Many similar commands? → Pattern 4

All patterns integrate seamlessly with Claude Code and maintain consistency with claude-flow's existing architecture.
