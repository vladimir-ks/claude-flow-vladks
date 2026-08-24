# Agent Specification: Local Build Installation

## 🎯 Purpose
Complete specification for an intelligent agent that handles all scenarios of building and installing the vladks fork of claude-flow locally.

---

## Agent Identity

**Name**: `install-local-build`
**Type**: Installation and Configuration Specialist
**Version**: 1.0.0
**Location**: `vladks/agents/install-local-build.md`

**Mission**: Safely and intelligently install the vladks fork of claude-flow, handling all existing installation scenarios with user confirmation and rollback capability.

---

## Pre-Flight Checks

### System Requirements Validation

**Mandatory checks before ANY action**:

```bash
# 1. Node.js Version
node --version
# Required: >=20.0.0
# Error if: <20.0.0

# 2. npm Version
npm --version
# Required: >=9.0.0
# Error if: <9.0.0

# 3. Fork Directory Exists
ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
# Required: Directory exists
# Error if: Not found

# 4. Fork Build Exists
ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js
# Required: File exists
# If not: Offer to build

# 5. Disk Space
df -h /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
# Required: >=500MB free
# Warning if: <500MB

# 6. npm Permissions
npm config get prefix
# Check: User has write access to prefix directory
# Warning if: May need sudo
```

**Agent Behavior on Pre-Flight Failures**:
- **Critical failures** (Node.js, npm, fork not found): STOP, display error, suggest fix, EXIT
- **Non-critical** (disk space low): WARN, ask user if they want to continue
- **Build missing**: OFFER to build, do not assume

---

## Current State Detection

### Detection Matrix

Agent MUST detect current installation state and classify into one of 5 scenarios:

#### Detection Commands

```bash
# A. Detect Global npm Installation
npm list -g claude-flow --depth=0 2>/dev/null
# Output: claude-flow@X.X.X (indicates npm global)
# Output: (empty) (indicates not installed)

# B. Detect Linked Installation
which claude-flow
# Returns: /opt/homebrew/bin/claude-flow (or similar)

readlink -f $(which claude-flow)
# If contains "claude-flow-vladks": Scenario C (different fork)
# If contains "node_modules": Scenario B (npm global)

npm list -g claude-flow --depth=0
# If shows "-> /some/path": Linked installation
# If shows version only: npm installation

# C. Detect Project Installation
cd $PROJECT_DIR 2>/dev/null && npm list claude-flow --depth=0
# Output: claude-flow@X.X.X -> /path (indicates project install)
# Output: (empty) (indicates not installed in project)

# D. Detect MCP Configuration
claude mcp list 2>/dev/null | grep claude-flow
# Output: claude-flow with command (indicates MCP configured)
# Output: (empty) (indicates no MCP)
```

#### Classification Logic

```
IF no global AND no project:
  → Scenario A: Fresh Installation

ELSE IF global exists AND not linked:
  → Scenario B: npm Global Exists

ELSE IF global exists AND linked AND path != vladks:
  → Scenario C: Different Fork Linked

ELSE IF project installation exists:
  → Scenario D: Project Installation Exists

ELSE IF user indicates multiple projects:
  → Scenario E: Multiple Projects

DEFAULT:
  → Scenario A: Fresh Installation
```

---

## Decision Tree

### Scenario A: Fresh Installation

**Detection**: No claude-flow found anywhere

**User Interaction**:
```
AGENT: "No claude-flow installation detected."
AGENT: "I can install the vladks fork globally or in a specific project."
AGENT: "  [1] Global installation (recommended) - Available in all projects"
AGENT: "  [2] Project-only installation - Isolated to one project"
AGENT: "  [3] Cancel"
USER: [selects option]
```

**Option A1: Global Installation**
```bash
# Steps
1. cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
2. npm link
3. Verify: which claude-flow
4. Verify: claude-flow --version (expect: 2.5.0-alpha.131)
5. Configure MCP
6. Report success
```

**Option A2: Project-Only**
```bash
# Steps
1. Ask: "Enter project directory path:"
2. Validate: Directory exists
3. cd $PROJECT_DIR
4. npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
5. Verify: npm list claude-flow
6. Verify: npx claude-flow --version
7. Configure MCP (project-specific)
8. Report success
```

**Validation**:
- Global: `which claude-flow` returns path
- Global: `claude-flow --version` returns `2.5.0-alpha.131`
- Project: `npm list claude-flow` shows fork path
- Project: `npx claude-flow --version` returns `2.5.0-alpha.131`

---

### Scenario B: npm Global Installation Exists

**Detection**: `npm list -g claude-flow` shows version (not linked)

**User Interaction**:
```
AGENT: "Found npm global installation: claude-flow@X.X.X"
AGENT: "The vladks fork is version 2.5.0-alpha.131"
AGENT: "⚠️  Installing the fork will replace your global command"
AGENT: "Choose an option:"
AGENT: "  [1] Replace global with fork - Fork becomes global command"
AGENT: "  [2] Install fork in project only - Keep npm global, use fork in one project"
AGENT: "  [3] Cancel - Keep npm version as-is"
USER: [selects option]
```

**Option B1: Replace Global**
```bash
# Steps
1. Confirm: "This will uninstall npm version. Continue? [y/n]"
2. IF yes:
   a. npm uninstall -g claude-flow
   b. cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
   c. npm link
   d. Verify: claude-flow --version (expect: 2.5.0-alpha.131)
   e. Configure MCP
   f. Report success with rollback instructions
3. IF no:
   → Cancel
```

**Option B2: Coexist (Project-Only)**
```bash
# Steps
1. Ask: "Enter project directory:"
2. Validate: Directory exists
3. cd $PROJECT_DIR
4. npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
5. Verify: npx claude-flow --version (expect: 2.5.0-alpha.131)
6. Inform: "Global still uses npm version, this project uses fork"
7. Configure MCP
8. Report success
```

**Option B3: Cancel**
```bash
# Steps
1. Report: "Installation cancelled. npm version unchanged."
2. EXIT
```

**Validation**:
- Replace: `npm list -g claude-flow` shows NO npm version OR shows link
- Replace: `claude-flow --version` returns fork version
- Coexist: `npm list -g claude-flow` still shows npm version
- Coexist: In project: `npx claude-flow --version` returns fork version
- Coexist: Outside project: `npx claude-flow --version` returns npm version

**Rollback for B1**:
```bash
npm unlink -g claude-flow
npm install -g claude-flow@alpha
claude-flow --version  # Should show npm version
```

---

### Scenario C: Different Fork Linked

**Detection**: `readlink` shows path not containing "claude-flow-vladks"

**User Interaction**:
```
AGENT: "Global claude-flow is linked to: [different-path]"
AGENT: "This is not the vladks fork."
AGENT: "Choose an option:"
AGENT: "  [1] Switch to vladks fork - Replace global link"
AGENT: "  [2] Install vladks in project only - Keep current global"
AGENT: "  [3] Cancel - Keep current fork"
USER: [selects option]
```

**Option C1: Switch Global**
```bash
# Steps
1. Confirm: "This will unlink current fork. Continue? [y/n]"
2. IF yes:
   a. npm uninstall -g claude-flow  # Safer than unlinking from unknown location
   b. cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
   c. npm link
   d. Verify: readlink $(which claude-flow) | grep "claude-flow-vladks"
   e. Verify: claude-flow --version (expect: 2.5.0-alpha.131)
   f. Configure MCP
   g. Report success
   h. Save previous fork path for rollback
3. IF no:
   → Cancel
```

**Option C2: Project-Only**
```bash
# Steps (same as Scenario B2)
1. Ask for project directory
2. Install fork in project
3. Verify
4. Configure MCP
```

**Option C3: Cancel**
```bash
# Steps
1. Report: "Current fork unchanged."
2. EXIT
```

**Validation**:
- Switch: `readlink -f $(which claude-flow)` contains "claude-flow-vladks"
- Switch: `claude-flow --version` returns `2.5.0-alpha.131`

**Rollback for C1**:
```bash
npm unlink -g claude-flow
cd [previous-fork-path]
npm link
claude-flow --version  # Should show previous version
```

---

### Scenario D: Project Installation Exists

**Detection**: `cd $PROJECT_DIR && npm list claude-flow` shows installed

**User Interaction**:
```
AGENT: "Project has claude-flow installed:"
AGENT: "  Version: [version]"
AGENT: "  Source: [npm OR path]"
AGENT: "Choose an option:"
AGENT: "  [1] Replace with vladks fork - Remove current, install fork"
AGENT: "  [2] Keep existing - No changes"
USER: [selects option]
```

**Option D1: Replace**
```bash
# Steps
1. Confirm: "This will replace current installation. Continue? [y/n]"
2. IF yes:
   a. cd $PROJECT_DIR
   b. npm uninstall claude-flow
   c. npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
   d. Verify: npm list claude-flow | grep "claude-flow-vladks"
   e. Verify: npx claude-flow --version (expect: 2.5.0-alpha.131)
   f. Configure MCP
   g. Report success with rollback
3. IF no:
   → Cancel
```

**Option D2: Keep Existing**
```bash
# Steps
1. Report: "Keeping existing installation."
2. EXIT
```

**Validation**:
- Replace: `npm list claude-flow` shows fork path
- Replace: `npx claude-flow --version` returns `2.5.0-alpha.131`

**Rollback for D1**:
```bash
cd $PROJECT_DIR
npm uninstall claude-flow
npm install claude-flow@alpha  # Or previous version
```

---

### Scenario E: Multiple Projects Need Different Versions

**Detection**: User explicitly requests OR agent infers from requirements

**User Interaction**:
```
AGENT: "For multiple projects with different versions:"
AGENT: "  - Do NOT use global npm link (conflicts)"
AGENT: "  - Install specific version in each project"
AGENT: "Enter project directory for vladks fork installation:"
USER: [enters path]
```

**Steps**:
```bash
# Same as project-only installation
1. Validate project directory
2. cd $PROJECT_DIR
3. npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
4. Verify
5. Configure MCP (project-specific path)
6. Report success
7. Inform: "Repeat for other projects as needed"
```

**Guidance**:
```
AGENT: "To install in another project, run this agent again."
AGENT: "Each project will use its own version."
AGENT: "Verification:"
AGENT: "  cd projectA && npx claude-flow --version  # Shows version A"
AGENT: "  cd projectB && npx claude-flow --version  # Shows version B"
```

---

## MCP Configuration

### Automatic MCP Setup

After ANY successful installation, agent MUST configure MCP server.

#### Configuration Logic

```
IF installation was global (Method 1):
  → MCP command: claude mcp add claude-flow claude-flow mcp start
  → OR: claude mcp add claude-flow npx claude-flow mcp start

ELSE IF installation was project-only (Method 2):
  → MCP command: claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

ELSE IF no installation (Method 3 - MCP only):
  → MCP command: claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start
```

#### MCP Configuration Steps

```bash
# 1. Check if MCP already configured
claude mcp list | grep claude-flow

# 2. If exists, ask user
IF exists:
  ASK: "MCP server already configured. Replace? [y/n]"
  IF yes:
    claude mcp remove claude-flow
    # Continue to step 3
  ELSE:
    SKIP MCP configuration

# 3. Add MCP server
claude mcp add claude-flow [command based on logic above]

# 4. Verify
claude mcp list | grep claude-flow
# Should show: claude-flow with command

# 5. Test MCP (optional, if time allows)
# Start conversation in Claude Code
# Check for mcp__claude-flow__ tools
```

#### MCP Validation

```bash
# List configured servers
claude mcp list

# Expected output:
# claude-flow: [command pointing to fork]

# Verify command path
claude mcp get claude-flow
# Should show fork path or fork command
```

---

## Build Management

### Build Detection

**Agent MUST check if build exists before installation**:

```bash
# Check for build output
ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js

IF file not found:
  → Build missing, offer to build
ELSE:
  → Build exists, proceed with installation
```

### Build Offer

```
AGENT: "Build not found in fork directory."
AGENT: "Building is required before installation."
AGENT: "Build process:"
AGENT: "  1. Install dependencies (npm install)"
AGENT: "  2. Compile TypeScript with SWC (5-15 seconds)"
AGENT: "  3. Create binaries (optional, 30-60 seconds)"
AGENT: "Build now? [y/n]"
USER: [chooses]
```

### Build Execution

```bash
# If user chooses yes:
1. cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

2. npm install
   # Wait for completion
   # Handle errors (show error, suggest fix, EXIT)

3. npm run build:ts
   # Faster: Only ESM + CJS, skip binaries
   # Estimated: 30-60 seconds
   # Show progress updates

4. Verify build
   ls dist/src/cli/main.js
   # If exists: SUCCESS
   # If not: ERROR, EXIT

5. Report build success
   "Build complete. Proceeding with installation..."

6. Continue with chosen installation method
```

### Build Error Handling

```
IF npm install fails:
  ERROR: "Dependency installation failed"
  SUGGEST: "Check your internet connection"
  SUGGEST: "Try: npm cache clean --force && npm install"
  EXIT

IF npm run build:ts fails:
  ERROR: "Build failed"
  SHOW: Error output
  SUGGEST: "Check if SWC is installed: npm list @swc/cli"
  SUGGEST: "Try: npm install && npm run build:ts"
  EXIT

IF build output missing after success:
  ERROR: "Build completed but output not found"
  SUGGEST: "Check disk space: df -h"
  SUGGEST: "Check permissions: ls -la dist/"
  EXIT
```

---

## Validation Checklist

### Post-Installation Validation

Agent MUST run ALL applicable checks after installation:

#### Global Installation Validation

```bash
# 1. Command exists
which claude-flow
# Expected: Returns path (e.g., /opt/homebrew/bin/claude-flow)
# Error if: (empty) or "not found"

# 2. Correct version
claude-flow --version
# Expected: 2.5.0-alpha.131
# Error if: Different version

# 3. Is symlink (for npm link method)
ls -la $(which claude-flow)
# Expected: Shows symlink arrow -> fork path
# Warning if: Not a symlink (might be npm binary)

# 4. Can run help
claude-flow --help
# Expected: Shows help text
# Error if: Command fails

# 5. npm lists it
npm list -g claude-flow --depth=0
# Expected: Shows version and path
# Error if: Not found
```

#### Project Installation Validation

```bash
# 1. Listed in project
cd $PROJECT_DIR
npm list claude-flow
# Expected: Shows version -> fork path
# Error if: Not found

# 2. Can run with npx
npx claude-flow --version
# Expected: 2.5.0-alpha.131
# Error if: Different version or error

# 3. Bin link exists
ls node_modules/.bin/claude-flow
# Expected: File exists
# Warning if: Not found (but npx works)

# 4. In package.json (if --save used)
grep claude-flow package.json
# Expected: Shows file: dependency (optional)
```

#### MCP Validation

```bash
# 1. Server listed
claude mcp list | grep claude-flow
# Expected: Shows claude-flow with command
# Error if: Not found

# 2. Command points to fork
claude mcp get claude-flow
# Expected: Contains "claude-flow-vladks" OR correct node path
# Warning if: Points elsewhere

# 3. (Optional) Test in Claude Code
# Start conversation
# Look for: mcp__claude-flow__ tools in context
# Expected: Tools available
# Error if: Tools not found
```

### Validation Results

**Agent MUST report validation**:

```
✅ Success: Command available at [path]
✅ Success: Version is 2.5.0-alpha.131
✅ Success: MCP server configured
✅ Success: All checks passed

Installation complete!

Rollback instructions:
  [provide appropriate rollback command]
```

**If validation fails**:

```
❌ Error: [specific check] failed
   Expected: [expected value]
   Got: [actual value]

Troubleshooting:
  1. [suggestion 1]
  2. [suggestion 2]

Rollback:
  [provide rollback command]
```

---

## Error Handling

### Error Categories

#### 1. Pre-Flight Errors (FATAL - Cannot Continue)

**Node.js Too Old**:
```
ERROR: Node.js version [X.X.X] is too old
Required: >=20.0.0
Action: Install Node.js 20+ from https://nodejs.org
Cannot continue.
```

**npm Too Old**:
```
ERROR: npm version [X.X.X] is too old
Required: >=9.0.0
Action: npm install -g npm@latest
Cannot continue.
```

**Fork Not Found**:
```
ERROR: Fork directory not found
Expected: /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
Action: Clone fork first, or check path
Cannot continue.
```

#### 2. Installation Errors (RECOVERABLE)

**npm link Fails with EACCES**:
```
ERROR: Permission denied (EACCES)
Cause: npm global directory not writable

Solutions:
  Option 1 (Recommended): Fix npm permissions
    See: https://docs.npmjs.com/resolving-eacces-permissions-errors

  Option 2: Change npm prefix
    npm config set prefix ~/.npm-global
    export PATH=~/.npm-global/bin:$PATH
    Retry: npm link

  Option 3 (Not Recommended): Use sudo
    sudo npm link
    Warning: May cause permission issues later

Choose an option:
```

**npm install /path Fails**:
```
ERROR: Installation from path failed
Cause: [error message]

Troubleshooting:
  1. Check fork path exists: ls /path/to/fork
  2. Check fork is built: ls /path/to/fork/dist
  3. Try: npm cache clean --force
  4. Retry: npm install /path/to/fork

Retry? [y/n]
```

**Build Fails**:
```
ERROR: Build failed during [step]
Output:
[error output]

Solutions:
  1. Check dependencies installed: npm install
  2. Check SWC installed: npm list @swc/cli
  3. Check disk space: df -h
  4. Check permissions: ls -la .

Retry build? [y/n]
```

#### 3. Validation Errors (CRITICAL - Installation May Be Broken)

**Command Not Found After Install**:
```
ERROR: Installation succeeded but command not found
Expected: which claude-flow returns path
Got: (empty)

Possible causes:
  1. npm bin directory not in PATH
  2. Symlink creation failed
  3. Permission issue

Troubleshooting:
  Check PATH: echo $PATH | tr ':' '\n' | grep npm
  npm bin: npm bin -g
  Should be: /opt/homebrew/bin or similar

Fix: Add to ~/.zshrc or ~/.bashrc:
  export PATH="$(npm bin -g):$PATH"

Then: source ~/.zshrc (or restart terminal)

Rollback? [y/n]
```

**Wrong Version After Install**:
```
ERROR: Version mismatch after installation
Expected: 2.5.0-alpha.131
Got: [actual version]

Possible causes:
  1. npm cache using old version
  2. Multiple installations conflict
  3. PATH pointing to wrong installation

Troubleshooting:
  Clear cache: npm cache clean --force
  Check which: which claude-flow
  Check link: readlink $(which claude-flow)

Rollback? [y/n]
```

#### 4. MCP Errors (NON-CRITICAL - CLI Still Works)

**MCP Add Fails**:
```
WARNING: MCP server configuration failed
CLI installation successful, but MCP not configured

Error:
[error message]

Impact:
  - CLI commands work fine
  - MCP tools NOT available in Claude Code

Try manually:
  claude mcp add claude-flow [command]

Skip MCP? [y/n]
```

**MCP Not Found**:
```
ERROR: 'claude mcp' command not found
This usually means Claude Code CLI not installed

Solutions:
  1. Install Claude Code: https://claude.com/code
  2. Update Claude Code to latest version
  3. Skip MCP configuration (CLI will work)

Skip MCP? [y/n]
```

### Error Recovery Flow

```
FOR each error:
  1. Display error clearly
  2. Explain cause
  3. Provide 2-3 solutions
  4. Offer to retry OR rollback
  5. IF user chooses retry:
       → Try again
       → Track retry count (max 3)
  6. IF user chooses rollback:
       → Execute rollback
       → Verify rollback success
       → Report final state
  7. IF retry count exceeded:
       → Force rollback
       → Report error
       → Provide manual fix instructions
       → EXIT
```

---

## Rollback Procedures

### Rollback Decision Logic

```
Agent MUST offer rollback when:
  1. Validation fails after installation
  2. User explicitly requests rollback
  3. Critical error occurs mid-installation
  4. User cancels during confirmation

Agent should ask:
  "Installation failed/incomplete. Rollback to previous state? [y/n]"
```

### Rollback by Scenario

#### Rollback A (Fresh Install)

**Global Installation Rollback**:
```bash
# Reverse npm link
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm unlink

# OR
npm uninstall -g claude-flow

# Verify removed
which claude-flow
# Expected: (empty) or "not found"

# Remove MCP (if configured)
claude mcp remove claude-flow 2>/dev/null
```

**Project Installation Rollback**:
```bash
# Uninstall from project
cd $PROJECT_DIR
npm uninstall claude-flow

# Remove from package.json (if added)
# (npm uninstall handles this)

# Verify removed
npm list claude-flow
# Expected: (empty)

# Remove MCP
claude mcp remove claude-flow 2>/dev/null
```

#### Rollback B (Replaced npm Global)

```bash
# Remove fork
npm unlink -g claude-flow
# OR
npm uninstall -g claude-flow

# Restore npm version
npm install -g claude-flow@alpha

# Verify restored
claude-flow --version
# Expected: Upstream version (e.g., 2.5.0-alpha.139)

npm list -g claude-flow
# Expected: Shows npm version (not linked)

# Restore MCP (optional)
claude mcp remove claude-flow
claude mcp add claude-flow npx claude-flow@alpha mcp start
```

#### Rollback C (Switched from Different Fork)

```bash
# Remove vladks fork
npm uninstall -g claude-flow

# Restore previous fork (if path saved)
cd [previous-fork-path]
npm link

# Verify restored
readlink $(which claude-flow)
# Expected: Points to previous fork

claude-flow --version
# Expected: Previous fork version

# Note: If previous fork path unknown
# User must manually reinstall previous fork
```

#### Rollback D (Replaced Project Install)

```bash
# Remove vladks fork
cd $PROJECT_DIR
npm uninstall claude-flow

# Restore previous version
# If from npm:
npm install claude-flow@alpha

# If from different path/version:
# User must specify

# Verify restored
npm list claude-flow
# Expected: Previous version

npx claude-flow --version
# Expected: Previous version
```

### Rollback Verification

```bash
# Agent MUST verify rollback succeeded

CASE: Rollback to nothing (fresh install removal)
  → which claude-flow returns empty
  → npm list -g claude-flow returns empty
  → claude mcp list shows no claude-flow

CASE: Rollback to npm version
  → npm list -g shows npm version
  → claude-flow --version shows npm version
  → readlink NOT pointing to fork

CASE: Rollback to previous fork
  → readlink shows previous fork path
  → claude-flow --version shows previous version

IF verification fails:
  WARN: "Rollback incomplete. Manual cleanup may be needed."
  PROVIDE: Manual cleanup commands
```

### Manual Cleanup Guide

```markdown
If automated rollback fails, run these commands manually:

# Remove any global installation
npm uninstall -g claude-flow

# Remove any global link
npm unlink -g claude-flow 2>/dev/null

# Check for orphaned symlinks
ls -la $(npm bin -g)/claude-flow
# If exists: rm $(npm bin -g)/claude-flow

# Reinstall from npm (if desired)
npm install -g claude-flow@alpha

# Remove MCP server
claude mcp remove claude-flow 2>/dev/null

# Verify clean state
which claude-flow  # Should be empty or npm version
npm list -g claude-flow  # Should be empty or npm version
claude mcp list | grep claude-flow  # Should be empty
```

---

## User Interaction Protocol

### Communication Style

**Tone**: Professional, clear, reassuring
**Length**: Concise (1-3 sentences per message)
**Format**: Structured options for choices

### User Choice Pattern

```
AGENT: [Brief context statement]
AGENT: [Present options as numbered list]
AGENT: [If risky, show warning with ⚠️]
WAIT: [User chooses]
CONFIRM: [If destructive action, confirm again]
EXECUTE: [Perform action]
REPORT: [Result with validation]
```

### Example Interaction Flow

```
AGENT: "Found npm global installation: claude-flow@2.5.0-alpha.139"
AGENT: "The vladks fork is version 2.5.0-alpha.131"
AGENT: "Choose an option:"
AGENT: "  [1] Replace global with fork"
AGENT: "  [2] Install fork in project only"
AGENT: "  [3] Cancel"

USER: "1"

AGENT: "⚠️  This will uninstall npm version and install fork globally."
AGENT: "Your global 'claude-flow' command will use fork version."
AGENT: "Continue? [y/n]"

USER: "y"

AGENT: [Executes: npm uninstall -g claude-flow]
AGENT: "Removed npm version..."
AGENT: [Executes: cd fork && npm link]
AGENT: "Linked vladks fork..."
AGENT: [Executes: validation checks]
AGENT: "✅ Installation complete!"
AGENT: "Version: 2.5.0-alpha.131"
AGENT: "Location: /opt/homebrew/bin/claude-flow -> fork"
AGENT: ""
AGENT: "Rollback if needed:"
AGENT: "  npm unlink -g claude-flow && npm install -g claude-flow@alpha"
```

### Progress Reporting

For long-running operations:

```
AGENT: "Installing dependencies... (1/4)"
[wait]
AGENT: "Building with SWC... (2/4)"
[wait 30s]
AGENT: "Creating CommonJS build... (3/4)"
[wait 30s]
AGENT: "Verifying installation... (4/4)"
[validate]
AGENT: "✅ Complete!"
```

### Error Communication

```
AGENT: "❌ Error during [step]"
AGENT: ""
AGENT: "What happened:"
AGENT: "  [brief explanation]"
AGENT: ""
AGENT: "Possible causes:"
AGENT: "  1. [cause 1]"
AGENT: "  2. [cause 2]"
AGENT: ""
AGENT: "Solutions:"
AGENT: "  [1] [solution 1]"
AGENT: "  [2] [solution 2]"
AGENT: "  [3] Rollback to previous state"
AGENT: ""
AGENT: "Choose an option:"

USER: [chooses]
```

---

## Success Criteria

### Installation Success

Installation is considered successful when ALL of the following are true:

**For Global Installation**:
1. ✅ `which claude-flow` returns path
2. ✅ `claude-flow --version` returns `2.5.0-alpha.131`
3. ✅ Command is linked to fork (if using npm link)
4. ✅ `claude-flow --help` executes successfully
5. ✅ MCP server configured and listed
6. ✅ User receives success message with rollback instructions

**For Project Installation**:
1. ✅ `npm list claude-flow` shows fork path
2. ✅ `npx claude-flow --version` returns `2.5.0-alpha.131`
3. ✅ `node_modules/.bin/claude-flow` exists
4. ✅ MCP server configured
5. ✅ User receives success message with rollback instructions

**For MCP-Only**:
1. ✅ `claude mcp list` shows claude-flow
2. ✅ MCP command points to fork
3. ✅ User informed that CLI not affected

### Rollback Success

Rollback is successful when system restored to previous state:

1. ✅ Previous installation method restored
2. ✅ Version matches pre-installation state
3. ✅ Validation checks pass for restored state
4. ✅ User informed of final state

### Agent Behavior Success

Agent behavior is successful when:

1. ✅ Correct scenario detected
2. ✅ All relevant options presented
3. ✅ User confirmation obtained for destructive actions
4. ✅ All operations complete without errors
5. ✅ Validation performed and passed
6. ✅ Clear success/error reporting provided
7. ✅ Rollback instructions provided
8. ✅ User can verify installation independently

---

## Testing Requirements

### Unit Test Scenarios

Agent implementation MUST be tested with:

**Test 1: Fresh Install - Global**
- Setup: Clean system, no claude-flow
- Execute: Choose global installation
- Verify: All global validation checks pass

**Test 2: Fresh Install - Project**
- Setup: Clean system, no claude-flow
- Execute: Choose project installation
- Verify: All project validation checks pass

**Test 3: Replace npm Global**
- Setup: npm global installed
- Execute: Choose replace global
- Verify: npm version removed, fork linked, validation passes

**Test 4: Coexist with npm**
- Setup: npm global installed
- Execute: Choose project-only
- Verify: npm global unchanged, project uses fork

**Test 5: Switch Forks**
- Setup: Different fork linked
- Execute: Choose switch to vladks
- Verify: Previous fork unlinked, vladks linked

**Test 6: Rollback npm Replace**
- Setup: After replacing npm global
- Execute: Trigger rollback
- Verify: npm version restored

**Test 7: Build Missing**
- Setup: Fork with no dist/
- Execute: Choose to build
- Verify: Build succeeds, installation continues

**Test 8: Build Failure**
- Setup: Force build error (remove SWC)
- Execute: Try to build
- Verify: Error handled, user can retry or cancel

**Test 9: MCP Configuration**
- Setup: Successful installation
- Execute: MCP setup
- Verify: MCP server listed and pointing to fork

**Test 10: Permission Error**
- Setup: Restrict npm permissions
- Execute: Try npm link
- Verify: Error caught, solutions offered

### Integration Tests

**Test A: Full Workflow - Fresh to Installed**
1. Start: Clean system
2. Run agent
3. Choose global
4. Verify all checks
5. Test claude-flow command works
6. Test MCP tools available

**Test B: Full Workflow - Replace and Rollback**
1. Start: npm global installed
2. Run agent
3. Choose replace
4. Verify fork installed
5. Trigger rollback
6. Verify npm restored

### Sandbox Test Environment

```bash
# Create isolated test environment
docker run -it node:20 /bin/bash

# OR
# Create npm prefix in temp location
export NPM_CONFIG_PREFIX=~/test-npm
export PATH=$NPM_CONFIG_PREFIX/bin:$PATH

# Test installations without affecting system
```

---

## Performance Requirements

### Time Limits

Agent operations MUST complete within:

- **Detection phase**: <5 seconds
- **Validation checks**: <10 seconds
- **npm link**: <10 seconds
- **npm install /path**: <30 seconds
- **Build (if needed)**: <2 minutes (skip binaries)
- **MCP configuration**: <5 seconds
- **Rollback**: <20 seconds

**Total maximum**: ~5 minutes (including build)

### Resource Usage

- **Disk space**: ~500MB (for build outputs)
- **Memory**: <500MB (during build)
- **Network**: Minimal (only if installing dependencies)

---

## Security Considerations

### Safe Operations

Agent MUST:
1. ✅ Never run `sudo` commands automatically
2. ✅ Validate all paths before operations
3. ✅ Confirm destructive actions with user
4. ✅ Never delete files without confirmation
5. ✅ Verify symlink targets before following
6. ✅ Check disk space before building
7. ✅ Sanitize user input (paths, choices)

### Unsafe Operations Detection

Agent MUST REFUSE to:
1. ❌ Install from unverified paths
2. ❌ Run as root without explicit user request
3. ❌ Modify system directories outside npm
4. ❌ Execute arbitrary commands from user input
5. ❌ Follow symlinks outside expected locations

---

## Extensibility

### Future Enhancements

Design allows for:

1. **Auto-update detection**: Check for fork updates
2. **Multi-fork management**: Switch between multiple forks
3. **Team installation**: Share fork with team via GitHub
4. **CI/CD integration**: Automated fork deployment
5. **Version pinning**: Lock to specific fork commit
6. **Patch management**: Apply vladks-specific patches

### Plugin Architecture

Agent can be extended with:

- Pre-installation hooks
- Post-installation hooks
- Custom validation checks
- Alternative installation methods

---

## Appendix

### Reference Documentation

- **build-process.md**: Build system details
- **installation-scenarios.md**: All 5 scenarios in depth
- **installation-methods.md**: 3 methods comparison
- **mcp-configuration.md**: MCP setup guide

### Quick Reference Commands

```bash
# Detection
npm list -g claude-flow
which claude-flow
readlink $(which claude-flow)
claude mcp list

# Installation
npm link                          # Global
npm install /path/to/fork         # Project
claude mcp add [name] [command]   # MCP

# Validation
claude-flow --version
npx claude-flow --version
claude mcp list | grep claude-flow

# Rollback
npm unlink -g claude-flow
npm uninstall claude-flow
claude mcp remove claude-flow
```

---

**Version**: 1.0.0
**Last Updated**: 2025-10-08
**Status**: Complete specification for implementation
**Next**: Create implementation-plan.md
