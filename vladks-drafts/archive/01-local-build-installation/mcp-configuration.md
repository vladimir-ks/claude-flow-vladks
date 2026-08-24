# MCP Server Configuration Guide

## 🎯 Purpose
Document how MCP (Model Context Protocol) servers are configured in Claude Code CLI and how to point them to the vladks fork.

---

## MCP Overview

### What is MCP?
**Model Context Protocol (MCP)** - A protocol that allows AI assistants (like Claude Code) to access external tools and services.

### How Claude-Flow Uses MCP
Claude-flow provides MCP tools for:
- Swarm orchestration (`swarm_init`, `agent_spawn`)
- Memory management (`memory_usage`, `memory_store`)
- Task coordination (`task_orchestrate`)
- Neural features (`neural_train`, `neural_patterns`)
- GitHub integration (`github_swarm`, `pr_enhance`)

### MCP Server Process
```
Claude Code CLI
    ↓ (spawns)
MCP Server Process (claude-flow mcp start)
    ↓ (provides)
MCP Tools (swarm_init, agent_spawn, etc.)
    ↓ (used by)
Claude AI (during conversations)
```

---

## Claude Code MCP Configuration

### Current Status
```bash
claude mcp list
# Output: No MCP servers configured. Use `claude mcp add` to add a server.
```

### MCP Commands

#### List Servers
```bash
claude mcp list
# Shows all configured MCP servers
```

#### Add Server
```bash
claude mcp add <name> <command> [args...]

# Examples:
claude mcp add claude-flow npx claude-flow@alpha mcp start
claude mcp add my-server node /path/to/server.js
```

#### Remove Server
```bash
claude mcp remove <name>

# Example:
claude mcp remove claude-flow
```

#### Update Server (if supported)
```bash
# May need to remove and re-add
claude mcp remove <name>
claude mcp add <name> <new-command>
```

### Configuration Storage Location

**Likely locations** (need to verify):
- `~/.config/claude/` - User configuration directory
- `~/.claude/` - Alternative location
- `~/.config/claude-code/` - Claude Code specific
- Embedded in Claude Code settings

**Current finding**:
- No MCP servers configured yet
- Configuration file location TBD (appears in Claude Code settings)

---

## Configuring MCP for vladks Fork

### Option 1: Use npm Linked Fork (Recommended if using Method 1)

If you've installed fork globally via `npm link`:

```bash
# After npm link in fork directory
claude mcp add claude-flow npx claude-flow mcp start

# Or use global command directly
claude mcp add claude-flow claude-flow mcp start
```

**How it works**:
- MCP server process uses globally linked `claude-flow`
- Automatically uses fork version
- Updates when fork is rebuilt

**Pros**:
- Clean and simple
- Uses standard command
- Auto-updates with fork

**Cons**:
- Requires global npm link first
- Breaks if link is removed

### Option 2: Direct Path to Fork Build (Works with any installation)

Point MCP directly to fork's built files:

```bash
# Point to main.js in fork
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

# Or use fork's binary
claude mcp add claude-flow /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/bin/claude-flow mcp start
```

**How it works**:
- MCP server runs fork code directly
- Doesn't depend on npm installation
- Works even if CLI not installed

**Pros**:
- Independent of npm installation
- Explicit and clear
- Always uses fork

**Cons**:
- Absolute path (if fork moves, breaks)
- Must rebuild fork for changes

### Option 3: Use Project-Specific Installation (For Method 2)

If fork installed in specific project:

```bash
# Point to project's node_modules
claude mcp add claude-flow node /path/to/project/node_modules/claude-flow/dist/src/cli/main.js mcp start
```

**How it works**:
- Uses fork from project's node_modules
- Tied to specific project

**Pros**:
- Uses exact version from project

**Cons**:
- Project-specific path
- Must be in that project to make sense
- Not portable

---

## MCP Server Start Command

### What "mcp start" Does

When you run `claude-flow mcp start`:

1. **Starts MCP server process**
   ```javascript
   // From src/cli/simple-commands/mcp.js or similar
   // Listens on stdio for MCP protocol messages
   // Registers MCP tools
   // Handles tool invocation requests
   ```

2. **Registers Tools**
   - Lists available MCP tools
   - Provides tool schemas (parameters, descriptions)
   - Handles tool execution

3. **Communicates via stdio**
   ```
   Claude Code → stdin → MCP Server
   MCP Server → stdout → Claude Code
   ```

### Verifying MCP Server

#### Check if Server is Listed
```bash
claude mcp list
# Should show: claude-flow with command
```

#### Check Server Starts (Manual Test)
```bash
# Try running MCP server manually
node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

# Should show MCP protocol messages or wait for input
# Press Ctrl+C to exit
```

#### Check in Claude Code
```
In Claude Code conversation:
1. Start new conversation
2. MCP tools should be available
3. Look for: mcp__claude-flow__* in context
```

---

## MCP Configuration File Format

### Expected Format (JSON)

Based on typical MCP server configurations:

```json
{
  "mcpServers": {
    "claude-flow": {
      "command": "npx",
      "args": ["claude-flow@alpha", "mcp", "start"]
    }
  }
}
```

Or for direct path:

```json
{
  "mcpServers": {
    "claude-flow": {
      "command": "node",
      "args": [
        "/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js",
        "mcp",
        "start"
      ]
    }
  }
}
```

### Configuration Updates

**When using `claude mcp add`**:
- Updates configuration file
- Restarts MCP server (if running)
- New configuration takes effect

**Manual editing** (if needed):
- Find configuration file
- Edit JSON
- Restart Claude Code (may be required)

---

## Testing MCP Configuration

### Step 1: Add Server
```bash
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start
```

### Step 2: Verify Addition
```bash
claude mcp list
# Should show claude-flow in list
```

### Step 3: Test in Claude Code
```
# Start Claude Code CLI
claude code

# In conversation, check context with /context command
# Look for: mcp__claude-flow__ tools
```

### Step 4: Test MCP Tool
```
In Claude Code conversation:
User: "Use swarm_init to create a mesh topology"
Claude: [Should have access to mcp__claude-flow__swarm_init tool]
```

---

## MCP Server Versions

### Checking Which Version MCP is Using

#### Method 1: Check Command
```bash
claude mcp list
# Shows the command that will be executed
# Verify path points to fork
```

#### Method 2: Test Tool and Check Version
```
In Claude Code:
1. Use an MCP tool
2. Tool should report fork version in output (if implemented)
```

#### Method 3: Check Process
```bash
# While MCP server is running
ps aux | grep claude-flow
# Shows command line of running process
# Verify path is fork location
```

---

## Troubleshooting MCP Configuration

### Issue 1: MCP Server Won't Start

**Symptoms**: MCP tools not available in Claude Code

**Diagnosis**:
```bash
# Try starting manually
node /path/to/fork/dist/src/cli/main.js mcp start

# Check for errors
```

**Common Causes**:
- Build doesn't exist (`dist/` missing)
- Path is incorrect
- Permissions issue
- Dependencies not installed

**Solution**:
```bash
# Rebuild fork
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm run build

# Verify file exists
ls dist/src/cli/main.js

# Re-add MCP server
claude mcp remove claude-flow
claude mcp add claude-flow node $(pwd)/dist/src/cli/main.js mcp start
```

### Issue 2: MCP Tools Not Found

**Symptoms**: Tools listed but not working

**Diagnosis**: Check Claude Code logs (if available)

**Solution**:
- Restart Claude Code
- Verify MCP server is running
- Check MCP server logs

### Issue 3: Wrong Version in MCP

**Symptoms**: MCP tools from old version

**Diagnosis**:
```bash
# Check which command is configured
claude mcp list

# Check if command points to npm vs fork
```

**Solution**:
```bash
# Remove old server
claude mcp remove claude-flow

# Add with explicit fork path
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

# Restart Claude Code
```

### Issue 4: Multiple MCP Servers Conflict

**Symptoms**: Unclear which server is being used

**Solution**:
```bash
# List all servers
claude mcp list

# Remove duplicates
claude mcp remove claude-flow-old

# Keep only fork version
```

---

## MCP Configuration for Different Installation Methods

### After Method 1 (npm link)
```bash
# Option A: Use linked command
claude mcp add claude-flow claude-flow mcp start

# Option B: Use npx
claude mcp add claude-flow npx claude-flow mcp start

# Both use fork since it's globally linked
```

### After Method 2 (npm install /path)
```bash
# Must use absolute path to project or fork
# Option A: Point to fork directly
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

# Option B: Point to project's node_modules (not recommended - project-specific)
claude mcp add claude-flow node /path/to/project/node_modules/claude-flow/dist/src/cli/main.js mcp start
```

### After Method 3 (MCP Direct)
```bash
# This IS the MCP configuration
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start
```

---

## Recommended MCP Configuration for vladks Fork

### Best Practice: Direct Path

**Recommended**:
```bash
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start
```

**Why**:
- Explicit (clear what's being used)
- Independent of npm installation method
- Works regardless of global/project installation
- Always uses fork

**Trade-offs**:
- Absolute path (if fork moves, need to update)
- Manual update needed if fork rebuilds (but MCP auto-restarts)

### Alternative: Use Global if Linked

If using Method 1 (npm link):
```bash
claude mcp add claude-flow claude-flow mcp start
```

**Why**:
- Simpler command
- Uses standard global command
- Automatically uses fork (since linked)

**Trade-offs**:
- Depends on npm link being active
- Less explicit

---

## MCP Server Logs

### Finding Logs

**Possible locations**:
- Claude Code application logs
- System console (Console.app on macOS)
- `~/.claude/logs/` (if exists)

### Checking for Errors
```bash
# On macOS, check system logs
log show --predicate 'process == "claude"' --last 5m

# Or check Console.app for "claude" processes
```

---

## Summary: MCP Configuration Workflow

### For Fresh Setup (vladks fork)

```bash
# 1. Ensure fork is built
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
ls dist/src/cli/main.js  # Verify exists

# 2. Configure MCP server
claude mcp add claude-flow node $(pwd)/dist/src/cli/main.js mcp start

# 3. Verify
claude mcp list

# 4. Test in Claude Code
# Start conversation, look for mcp__claude-flow__ tools
```

### For Updating MCP After Fork Changes

```bash
# 1. Rebuild fork
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm run build

# 2. MCP server should auto-restart (if configured)
# OR manually restart Claude Code

# 3. Test changes in Claude Code
```

---

**Last Updated**: 2025-10-08
**Phase**: 1.4 - MCP Configuration
**Status**: Documentation complete based on available information
**Note**: Some details (config file location, logs) need verification during actual setup
