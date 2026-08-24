# command-name

[ONE-LINE DESCRIPTION: What this command does in 1-2 sentences]

## Usage

```bash
npx claude-flow [category] command-name [options]
```

## Options

- `--option-name, -o <type>` - [DESCRIPTION] (default: [DEFAULT_VALUE])
- `--flag-name` - [BOOLEAN FLAG DESCRIPTION]
- `--another-option <value>` - [DESCRIPTION] (required)

## Examples

### [EXAMPLE CATEGORY 1: Brief description]

```bash
npx claude-flow category command-name --option value
```

[OPTIONAL: Expected output or result]

### [EXAMPLE CATEGORY 2: Brief description]

```bash
npx claude-flow category command-name --option value --flag
```

[OPTIONAL: Expected output or result]

### [EXAMPLE CATEGORY 3: Advanced usage]

```bash
npx claude-flow category command-name --option value --another-option "complex value" --flag
```

[OPTIONAL: Expected output or result]

## Features

### [FEATURE 1: Name]

[Detailed description of this feature]

- Bullet point 1
- Bullet point 2
- Bullet point 3

### [FEATURE 2: Name]

[Detailed description of this feature]

- Bullet point 1
- Bullet point 2

## Integration

[OPTIONAL: How this command integrates with Claude Code or other systems]

### Claude Code Usage

```
/category-command-name --option value
```

### MCP Usage

```javascript
mcp__claude-flow__[tool_name] {
  option: "value",
  flag: true
}
```

### Programmatic Usage

```javascript
// If this command has a JavaScript handler
const { commandHandler } = await import('./src/cli/simple-commands/category.js');
const result = await commandHandler(['command-name'], { option: 'value' });
```

## Output

[OPTIONAL: Description of expected output format]

### Success Output

```
✓ Command completed successfully
[Additional output details]
```

### Error Output

```
❌ Error: [Error message]
[Additional error details]
```

### JSON Output

```json
{
  "success": true,
  "data": {
    "key": "value"
  },
  "message": "Operation completed"
}
```

## Notes

[OPTIONAL: Additional notes, warnings, or tips]

- **Note 1**: [Important information]
- **Warning**: [Warning about usage]
- **Tip**: [Helpful tip for users]

## See Also

- `[related-command-1]` - [Brief description]
- `[related-command-2]` - [Brief description]
- `[related-command-3]` - [Brief description]

---

<!--
TEMPLATE USAGE INSTRUCTIONS:

1. REQUIRED SECTIONS:
   - H1 heading (# command-name)
   - Brief description
   - ## Usage
   - ## Options
   - ## Examples (at least 2 examples)

2. RECOMMENDED SECTIONS:
   - ## Features (if command has multiple capabilities)
   - ## Integration (if command works with MCP or Claude Code)
   - ## See Also (cross-reference related commands)

3. OPTIONAL SECTIONS:
   - ## Output (if output format is important)
   - ## Notes (for warnings, tips, or additional info)

4. FORMATTING CONVENTIONS:
   - Use backticks for command names, options, and code
   - Use bold for emphasis
   - Use bullet points for lists
   - Use code blocks with language hints (bash, javascript, json)
   - Use [PLACEHOLDERS] for values that should be replaced

5. OPTION FORMATTING:
   - Short flag: -o
   - Long flag: --option-name
   - Argument type: <type> for required, [type] for optional
   - Default values: (default: value)
   - Required flags: (required)

6. EXAMPLE FORMATTING:
   - Start with ### [DESCRIPTIVE CATEGORY]
   - Show complete, copy-pasteable command
   - Include expected output if helpful
   - Progress from simple to complex

7. NAMESPACE CONSIDERATIONS:
   - File path determines namespace: .claude/commands/[category]/[command].md
   - Claude Code invocation: /[category]-[command]
   - CLI invocation: npx claude-flow [category] [command]

8. TESTING:
   - Create file in .claude/commands/[category]/[command].md
   - Test in Claude Code: /[category]-[command] --help
   - Verify options parse correctly
   - Check examples work as shown

9. COMMON OPTION PATTERNS:
   - Configuration: --config <file>, -c <file>
   - Verbosity: --verbose, -v
   - Output format: --format <type>, -f <type>
   - Dry run: --dry-run, -n
   - Force: --force, -f
   - Help: --help, -h

10. INTEGRATION TIPS:
    - Always show Claude Code syntax if applicable
    - Include MCP tool reference if available
    - Cross-reference related commands via "See Also"
    - Link to external docs if complex

EXAMPLE FILLED TEMPLATE:

# database connect

Connect to a database and verify the connection.

## Usage

```bash
npx claude-flow database connect [options]
```

## Options

- `--url, -u <url>` - Database connection URL (required)
- `--verify` - Run test query to verify connection
- `--save` - Save connection string for future use

## Examples

### Connect to PostgreSQL

```bash
npx claude-flow database connect --url postgres://localhost:5432/mydb
```

Output:
```
✓ Connected to postgres://localhost:5432/mydb
✓ Connection verified
```

### Connect and save configuration

```bash
npx claude-flow database connect --url postgres://user:pass@host/db --save --verify
```

Output:
```
✓ Connected to postgres://user:pass@host/db
✓ Test query succeeded
✓ Connection saved to .claude/config.json
```

## Features

### Connection Verification

Optionally runs a test query (`SELECT 1`) to ensure the database is accessible and accepting queries.

- Tests connection before saving
- Provides clear error messages
- Timeout after 5 seconds

### Configuration Persistence

When `--save` is used, the connection string is stored for future use.

- Saved to `.claude/config.json`
- Encrypted credentials
- Reusable by other database commands

## Integration

### Claude Code Usage

```
/database-connect --url postgres://localhost/mydb --verify
```

### MCP Usage

```javascript
// Connect and verify
const result = await executeCommand('database', ['connect'], {
  url: 'postgres://localhost/mydb',
  verify: true
});
```

## Output

### Success

```
✓ Connected to [database url]
✓ Connection verified (if --verify used)
✓ Configuration saved (if --save used)
```

### Error

```
❌ Connection failed: [error message]
Suggestions:
  • Check database URL format
  • Verify database is running
  • Check credentials
```

## Notes

- **Security**: Connection strings with passwords should not be committed to version control
- **Tip**: Use `--verify` in production to catch connection issues early
- **Warning**: Saved connections are encrypted but still sensitive

## See Also

- `database query` - Execute SQL queries
- `database disconnect` - Close database connection
- `config set` - Manually configure database settings
-->
