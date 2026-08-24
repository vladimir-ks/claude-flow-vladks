# vladks:example-command

vladks-namespaced command demonstrating namespace patterns for custom commands.

## Usage

```bash
npx claude-flow vladks:example-command [options]
```

## Namespace Pattern

Commands in `.claude/commands/vladks/` directory:
- Subdirectory determines namespace
- File: `.claude/commands/vladks/example-command.md`
- Invocation: `vladks:example-command` or `/vladks-example-command` in Claude Code

## Options

- `--input <file>` - Input file path (required)
- `--output <file>` - Output file path (default: stdout)
- `--format <type>` - Output format: json|yaml|text (default: text)
- `--verbose, -v` - Enable verbose output

## Examples

### Example 1: Basic usage
```bash
npx claude-flow vladks:example-command --input data.txt
```

### Example 2: With output file
```bash
npx claude-flow vladks:example-command \
  --input data.txt \
  --output result.json \
  --format json
```

### Example 3: Claude Code integration
```
/vladks-example-command --input data.txt --format yaml
```

## Features

### Namespace Isolation
- Prevents conflicts with upstream commands
- Clear ownership (vladks-specific)
- Organized by category/feature

### Auto-Discovery
- Place in `.claude/commands/vladks/`
- No configuration required
- Appears in help automatically

## Installation

Ensure command file is in correct location:
```bash
mkdir -p .claude/commands/vladks
# Place this file in .claude/commands/vladks/example-command.md
```

## Implementation

If command requires implementation:
```bash
# Create handler script
.claude-flow/scripts/vladks-example-command.sh

# Or TypeScript implementation
src/cli/commands/vladks/example-command.ts
```

## See Also

- `command-template.md` - Complete command structure
- `vladks:other-command` - Related vladks commands
- `help` - List all available commands

---

**Pattern**: Use namespace for all vladks-specific commands to maintain clear separation from upstream.
