# Implementation Plan: install-local-build Agent

## 🎯 Overview
Detailed plan for implementing the install-local-build agent based on agent-spec.md.

---

## Development Approach

### Methodology
- **Specification-Driven Development** (SDD): Agent spec already complete
- **Test-Driven Development** (TDD): Write tests before implementation
- **Incremental Implementation**: Build by scenario, test each
- **User-Centric Design**: Clear communication, safe operations

### File Structure
```
vladks/
├── agents/
│   └── install-local-build.md      # Production agent (final output)
├── docs/
│   ├── installing-local-build.md   # User guide
│   ├── troubleshooting-local-install.md
│   └── local-install-quickref.md   # Cheat sheet
└── scripts/
    ├── uninstall-local.sh          # Rollback helper
    └── quick-install.sh            # Fast install helper
```

---

## Implementation Phases

### Phase 1: Agent Structure & Core (2 hours)

#### Task 1.1: Create Agent File Structure
**File**: `vladks/agents/install-local-build.md`

**Structure**:
```markdown
# install-local-build Agent

## Agent Identity
[From spec]

## Usage
How to invoke this agent

## Pre-Flight Checks
[Implement detection logic]

## Installation Workflow
[Main decision tree]

## Troubleshooting
[Error handling guides]

## Examples
[Real-world scenarios]
```

#### Task 1.2: Implement Pre-Flight Checks
**Logic to implement**:
```bash
# Check 1: Node.js version
node_version=$(node --version | sed 's/v//')
if [[ $(echo "$node_version < 20.0.0" | bc) -eq 1 ]]; then
  ERROR: Node.js too old
fi

# Check 2: npm version
npm_version=$(npm --version)
if [[ $(echo "$npm_version < 9.0.0" | bc) -eq 1 ]]; then
  ERROR: npm too old
fi

# Check 3: Fork exists
if [[ ! -d "/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow" ]]; then
  ERROR: Fork not found
fi

# Check 4: Build exists
if [[ ! -f "/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js" ]]; then
  OFFER: Build fork
fi

# Check 5: Disk space
available=$(df -h /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow | awk 'NR==2 {print $4}' | sed 's/Gi//')
if [[ $(echo "$available < 0.5" | bc) -eq 1 ]]; then
  WARN: Low disk space
fi
```

**Agent Format**:
```markdown
## Pre-Flight Checks

I will now perform pre-flight checks:

1. Checking Node.js version...
   [run check]
   ✅ Node.js [version] (>= 20.0.0)

2. Checking npm version...
   [run check]
   ✅ npm [version] (>= 9.0.0)

3. Verifying fork directory...
   [run check]
   ✅ Fork found at /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

4. Checking build status...
   [run check]
   [IF exists] ✅ Build exists (dist/src/cli/main.js)
   [IF not] ⚠️ Build not found. Build required before installation.

5. Checking disk space...
   [run check]
   ✅ [X.X]GB available (>= 500MB)

[IF all pass]
All pre-flight checks passed. Ready to detect current installation.

[IF any fail]
❌ Pre-flight check failed: [details]
[Show fix instructions]
Cannot continue.
```

#### Task 1.3: Implement State Detection
**Logic**:
```bash
# Detection function
detect_installation_state() {
  # Check global npm
  npm_global=$(npm list -g claude-flow --depth=0 2>/dev/null)

  # Check if command exists
  cmd_exists=$(which claude-flow 2>/dev/null)

  # Check if linked
  if [[ -n "$cmd_exists" ]]; then
    link_target=$(readlink -f "$cmd_exists" 2>/dev/null || readlink "$cmd_exists" 2>/dev/null)
  fi

  # Check project (if in project directory)
  if [[ -f "package.json" ]]; then
    project_install=$(npm list claude-flow --depth=0 2>/dev/null)
  fi

  # Classify scenario
  if [[ -z "$npm_global" && -z "$cmd_exists" && -z "$project_install" ]]; then
    echo "SCENARIO_A"  # Fresh
  elif [[ -n "$npm_global" && "$npm_global" != *"->"* ]]; then
    echo "SCENARIO_B"  # npm global
  elif [[ -n "$link_target" && "$link_target" != *"claude-flow-vladks"* ]]; then
    echo "SCENARIO_C"  # Different fork
  elif [[ -n "$project_install" ]]; then
    echo "SCENARIO_D"  # Project install
  else
    echo "SCENARIO_A"  # Default to fresh
  fi
}
```

**Agent Format**:
```markdown
## Current Installation Detection

Detecting current installation state...

[run detection]

[SCENARIO_A] No claude-flow installation detected.
[SCENARIO_B] Found npm global installation: claude-flow@[version]
[SCENARIO_C] Found linked installation pointing to: [path]
[SCENARIO_D] Found project installation in: [path]
[SCENARIO_E] (User indicated multiple projects)

Classified as: Scenario [A/B/C/D/E]
```

---

### Phase 2: Scenario Implementations (4 hours)

#### Task 2.1: Implement Scenario A (Fresh Install)
**Agent section**:
```markdown
## Scenario A: Fresh Installation

No existing installation detected.

Choose installation method:
  [1] Global installation (recommended)
      - Available everywhere
      - Use in all projects
      - One build for all

  [2] Project-only installation
      - Isolated to specific project
      - Won't affect other projects
      - Larger project size

  [3] Cancel installation

Enter choice [1/2/3]:

[WAIT for user input]

[IF 1] → Proceeding with global installation
[IF 2] → Enter project directory path:
[IF 3] → Installation cancelled.

[Execute appropriate method]
```

**Implementation steps**:
```bash
# Method 1: Global
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
# Validate
which claude-flow
claude-flow --version
# Configure MCP
claude mcp add claude-flow claude-flow mcp start

# Method 2: Project
cd [user-specified-path]
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
# Validate
npm list claude-flow
npx claude-flow --version
# Configure MCP
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start
```

#### Task 2.2: Implement Scenario B (npm Global Exists)
**Agent section**:
```markdown
## Scenario B: npm Global Installation Exists

Current installation:
  Version: [X.X.X]
  Source: npm registry
  Location: $(which claude-flow)

Fork version: 2.5.0-alpha.131

⚠️  Installing the fork will change your global claude-flow command.

Choose an option:
  [1] Replace global with fork
      - Uninstalls npm version
      - Installs fork globally
      - All projects will use fork
      - Rollback: npm install -g claude-flow@alpha

  [2] Install fork in project only
      - Keeps npm global unchanged
      - Fork used in one project only
      - Use npx in project for fork

  [3] Cancel (keep npm version)

Enter choice [1/2/3]:

[WAIT for user input]

[IF 1]
  Confirm: This will uninstall npm version. Continue? [y/n]:
  [IF y] → Proceeding with replacement
  [IF n] → Cancelled

[IF 2] → Enter project directory:
[IF 3] → Installation cancelled. npm version unchanged.
```

**Implementation**:
```bash
# Option 1: Replace
npm uninstall -g claude-flow
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
# Validate
claude-flow --version  # Should be 2.5.0-alpha.131
npm list -g claude-flow  # Should NOT show npm version

# Option 2: Coexist
cd [user-project]
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
# Validate
npm list -g claude-flow  # Should STILL show npm version
npx claude-flow --version  # Should be 2.5.0-alpha.131 in project
```

#### Task 2.3: Implement Scenario C (Different Fork)
**Agent section**:
```markdown
## Scenario C: Different Fork Linked

Current installation:
  Type: Linked fork
  Path: [different-fork-path]
  Version: [version]

This is not the vladks fork.

Choose an option:
  [1] Switch to vladks fork
      - Unlinks current fork
      - Links vladks fork
      - Global command uses vladks
      - Rollback: cd [old-path] && npm link

  [2] Install vladks in project only
      - Keep current global fork
      - Use vladks in one project

  [3] Cancel (keep current fork)

Enter choice [1/2/3]:

[WAIT for user input]

[IF 1]
  Confirm: This will unlink current fork. Continue? [y/n]:
  Previous fork path saved for rollback: [path]

[Execute based on choice]
```

**Implementation**:
```bash
# Option 1: Switch
npm uninstall -g claude-flow  # Safer than cd to unknown location
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
# Validate
readlink -f $(which claude-flow) | grep "claude-flow-vladks"
claude-flow --version  # Should be 2.5.0-alpha.131
```

#### Task 2.4: Implement Scenario D (Project Install)
**Agent section**:
```markdown
## Scenario D: Project Installation Exists

Current installation in project:
  Version: [version]
  Source: [npm OR path]
  Location: [project]/node_modules/claude-flow

Choose an option:
  [1] Replace with vladks fork
      - Uninstalls current version
      - Installs vladks fork
      - Project uses fork version
      - Rollback: npm install claude-flow@[old-version]

  [2] Keep existing installation
      - No changes

Enter choice [1/2]:

[Execute based on choice]
```

#### Task 2.5: Implement Scenario E (Multiple Projects)
**Agent section**:
```markdown
## Scenario E: Multiple Projects with Different Versions

For multiple projects needing different versions:
  - Do NOT use global npm link (causes conflicts)
  - Install specific version in each project
  - Each project controls its version

Enter project directory for vladks fork installation:

[WAIT for path]

Installing vladks fork in: [path]

[Execute project installation]

To install in another project:
  - Run this agent again
  - Select project installation
  - Specify different project path

Each project will use its own version:
  cd projectA && npx claude-flow --version  # Shows version A
  cd projectB && npx claude-flow --version  # Shows version B
```

---

### Phase 3: Build Management (1 hour)

#### Task 3.1: Implement Build Detection & Offer
**Logic**:
```bash
# Check build
if [[ ! -f "/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js" ]]; then
  BUILD_NEEDED=true
fi
```

**Agent section**:
```markdown
## Build Status

Build not found in fork directory.
Required: dist/src/cli/main.js

Building is required before installation.

Build process:
  1. Install dependencies (npm install)
     Time: 30-60 seconds

  2. Compile with SWC (npm run build:ts)
     Time: 30-60 seconds
     Output: dist/ and dist-cjs/ directories

  3. Skip binaries (not needed for installation)

Total estimated time: ~1-2 minutes
Disk space required: ~500MB

Build now? [y/n]:

[WAIT for user input]

[IF y]
  Building fork...

  Step 1/3: Installing dependencies...
  [execute: npm install]
  ✅ Dependencies installed

  Step 2/3: Building ESM...
  [execute: npm run build:esm]
  ✅ ESM build complete

  Step 3/3: Building CommonJS...
  [execute: npm run build:cjs]
  ✅ CommonJS build complete

  Verifying build...
  [check: ls dist/src/cli/main.js]
  ✅ Build successful

  Proceeding with installation...

[IF n]
  Build cancelled. Cannot proceed without build.

  To build manually:
    cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
    npm install
    npm run build:ts
```

#### Task 3.2: Implement Build Error Handling
**Agent section**:
```markdown
## Build Error Handling

[IF npm install fails]
❌ Error: Dependency installation failed

Output:
[error output]

Common causes:
  1. No internet connection
  2. npm registry down
  3. Permission issues
  4. Corrupted package-lock.json

Solutions:
  [1] Check internet: ping npmjs.org
  [2] Clear cache: npm cache clean --force && retry
  [3] Fix permissions: See https://docs.npmjs.com/resolving-eacces-permissions-errors
  [4] Cancel installation

Choose solution [1/2/3/4]:

[IF npm run build fails]
❌ Error: Build failed

Output:
[error output]

Common causes:
  1. SWC not installed
  2. TypeScript errors
  3. Disk space full
  4. Permission issues

Solutions:
  [1] Check SWC: npm list @swc/cli
  [2] Check disk: df -h
  [3] Retry: npm run build:ts
  [4] Cancel installation

Choose solution [1/2/3/4]:
```

---

### Phase 4: Validation & MCP (2 hours)

#### Task 4.1: Implement Validation Checks
**Agent section**:
```markdown
## Installation Validation

Running validation checks...

[FOR Global Installation]
1. Command exists:
   which claude-flow
   [output]
   ✅ Pass

2. Correct version:
   claude-flow --version
   [output: 2.5.0-alpha.131]
   ✅ Pass

3. Command works:
   claude-flow --help
   [first few lines]
   ✅ Pass

4. Listed in npm:
   npm list -g claude-flow
   [output]
   ✅ Pass

[FOR Project Installation]
1. Listed in project:
   npm list claude-flow
   [output: -> fork path]
   ✅ Pass

2. Correct version:
   npx claude-flow --version
   [output: 2.5.0-alpha.131]
   ✅ Pass

3. Bin link exists:
   ls node_modules/.bin/claude-flow
   [output]
   ✅ Pass

[IF all pass]
✅ All validation checks passed

[IF any fail]
❌ Validation failed: [check name]
   Expected: [expected value]
   Got: [actual value]

Troubleshooting:
  [specific suggestions based on failure]

Rollback? [y/n]
```

#### Task 4.2: Implement MCP Configuration
**Agent section**:
```markdown
## MCP Server Configuration

Configuring MCP server for Claude Code...

[Check existing]
Checking current MCP configuration...
claude mcp list | grep claude-flow

[IF exists]
⚠️  MCP server already configured:
[show command]

Replace with fork version? [y/n]:

[IF y]
  Removing old MCP server...
  claude mcp remove claude-flow
  ✅ Removed

[Add new]
Adding MCP server...

[IF global installation]
  Command: claude mcp add claude-flow claude-flow mcp start
  [execute]

[IF project installation]
  Command: claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start
  [execute]

Verifying MCP configuration...
claude mcp list | grep claude-flow
[output]
✅ MCP server configured

Testing MCP server...
To test: Start Claude Code conversation and check for mcp__claude-flow__ tools

[IF MCP fails]
⚠️  MCP configuration failed but CLI installation succeeded.

Error:
[error message]

Impact:
  - CLI commands work fine
  - MCP tools NOT available in Claude Code

Skip MCP? [y/n]:
```

---

### Phase 5: Error Handling & Rollback (2 hours)

#### Task 5.1: Implement Error Handlers
For each error type from spec, create handler:

**Example: Permission Error**
```markdown
## Error: Permission Denied (EACCES)

❌ Error during: [operation]

Output:
[error output with EACCES]

Cause: npm global directory not writable

Solutions:

[1] Fix npm permissions (Recommended)
    Follow: https://docs.npmjs.com/resolving-eacces-permissions-errors
    Summary:
      mkdir ~/.npm-global
      npm config set prefix ~/.npm-global
      echo 'export PATH=~/.npm-global/bin:$PATH' >> ~/.zshrc
      source ~/.zshrc
    Then retry installation

[2] Change npm prefix temporarily
    npm config set prefix ~/.npm-global
    export PATH=~/.npm-global/bin:$PATH
    Then retry installation

[3] Use sudo (Not Recommended)
    ⚠️  May cause permission issues later
    sudo npm link
    Continue at your own risk

[4] Rollback and cancel
    Revert to previous state

Choose solution [1/2/3/4]:
```

**Example: Version Mismatch**
```markdown
## Error: Version Mismatch After Installation

❌ Installation completed but version incorrect

Expected: 2.5.0-alpha.131
Got: [actual version]

Possible causes:
  1. npm cache using old version
  2. Multiple installations conflicting
  3. PATH pointing to wrong installation
  4. Build output stale

Diagnostics:

which claude-flow
[output]

readlink $(which claude-flow)
[output]

npm list -g claude-flow
[output]

Solutions:

[1] Clear npm cache and retry
    npm cache clean --force
    npm uninstall -g claude-flow
    Retry: npm link in fork

[2] Check PATH priority
    echo $PATH
    Verify fork location comes first

[3] Verify build
    ls /path/to/fork/dist/src/cli/main.js
    Rebuild if needed: npm run build:ts

[4] Rollback
    Revert to previous installation

Choose solution [1/2/3/4]:
```

#### Task 5.2: Implement Rollback Logic
**Agent section**:
```markdown
## Rollback Procedure

[Detect which scenario was attempted]

[FOR Scenario A - Fresh Install Global]
Rolling back fresh global installation...

1. Unlinking fork...
   npm unlink -g claude-flow
   ✅ Unlinked

2. Verifying removal...
   which claude-flow
   [should be empty]
   ✅ Command removed

3. Removing MCP...
   claude mcp remove claude-flow
   ✅ MCP removed

Rollback complete. System restored to pre-installation state.

[FOR Scenario B - Replaced npm Global]
Rolling back npm global replacement...

1. Removing fork...
   npm unlink -g claude-flow
   ✅ Fork removed

2. Restoring npm version...
   npm install -g claude-flow@alpha
   [wait]
   ✅ npm version restored

3. Verifying npm version...
   claude-flow --version
   [output]
   ✅ Restored to npm version

4. Restoring MCP (optional)...
   claude mcp remove claude-flow
   claude mcp add claude-flow npx claude-flow@alpha mcp start
   ✅ MCP restored

Rollback complete. npm global version restored.

[FOR Scenario C - Switched Forks]
Rolling back fork switch...

Previous fork path: [saved-path]

1. Removing vladks fork...
   npm uninstall -g claude-flow
   ✅ Removed

2. Restoring previous fork...
   cd [saved-path]
   npm link
   ✅ Restored

3. Verifying previous fork...
   claude-flow --version
   [output]
   readlink $(which claude-flow)
   [output]
   ✅ Previous fork active

Rollback complete. Previous fork restored.

Note: If previous fork path unknown, manual restore required:
  cd /path/to/previous/fork
  npm link

[FOR Scenario D - Replaced Project Install]
Rolling back project installation replacement...

1. Removing vladks fork...
   cd [project]
   npm uninstall claude-flow
   ✅ Removed

2. Restoring previous version...
   npm install claude-flow@[previous-version]
   [wait]
   ✅ Previous version restored

3. Verifying...
   npm list claude-flow
   [output]
   npx claude-flow --version
   [output]
   ✅ Previous version active

Rollback complete. Previous project installation restored.

[Verify rollback]
Running rollback verification...

[run appropriate checks]

✅ Rollback verified successful
System restored to pre-installation state.

[IF rollback fails]
⚠️  Automated rollback incomplete

Manual cleanup may be needed:

# Remove global installation
npm uninstall -g claude-flow
npm unlink -g claude-flow

# Remove orphaned symlinks
sudo rm $(npm bin -g)/claude-flow

# Reinstall npm version
npm install -g claude-flow@alpha

# Remove MCP
claude mcp remove claude-flow

# Verify
which claude-flow
npm list -g claude-flow
```

---

### Phase 6: User Interaction & Reporting (1 hour)

#### Task 6.1: Implement Success Reporting
**Agent section**:
```markdown
## Installation Complete

✅ Installation successful!

Summary:
  Method: [Global/Project-only/MCP-only]
  Version: 2.5.0-alpha.131
  Location: [path]
  MCP: [Configured/Skipped]

Verification:
  Command: [which claude-flow OR npx claude-flow --version]
  Output: [version]
  Status: ✅ Working

Next steps:
  1. Test command:
     [global] claude-flow --help
     [project] cd [project] && npx claude-flow --help

  2. Test MCP (if configured):
     - Open Claude Code
     - Start conversation
     - Look for mcp__claude-flow__ tools

  3. Initialize in project (if needed):
     cd your-project
     npx claude-flow init

Rollback instructions (if needed):

[FOR Global]
  npm unlink -g claude-flow
  npm install -g claude-flow@alpha  # Restore npm version

[FOR Project]
  cd [project]
  npm uninstall claude-flow
  npm install claude-flow@alpha  # Restore npm version

[FOR MCP]
  claude mcp remove claude-flow
  claude mcp add claude-flow npx claude-flow@alpha mcp start

Documentation:
  - vladks/docs/installing-local-build.md
  - vladks/docs/troubleshooting-local-install.md
  - vladks/docs/local-install-quickref.md

Thank you for using the install-local-build agent!
```

#### Task 6.2: Implement Progress Indicators
For long operations:

```markdown
[Building fork]
Building fork... (may take 1-2 minutes)

Installing dependencies... (1/3)
[npm install output...]
✅ Dependencies installed (42 seconds)

Building ESM... (2/3)
[swc output...]
✅ ESM build complete (18 seconds)

Building CommonJS... (3/3)
[swc output...]
✅ CommonJS build complete (15 seconds)

Total build time: 1 minute 15 seconds

[Installing]
Installing fork...

[npm link output...]
✅ Installation complete (2 seconds)

[Validating]
Validating installation...

Checking command... ✅
Checking version... ✅
Checking MCP... ✅

All checks passed (3 seconds)
```

---

## Testing Strategy

### Unit Tests

Create test cases for:

**Test 1: Pre-Flight Checks**
```bash
# Setup
export TEST_MODE=true

# Test Node.js check
node --version  # Should pass if >= 20.0.0

# Test fork check
ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
# Should pass if exists

# Test build check
ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js
# Should pass if exists
```

**Test 2: Detection Logic**
```bash
# Test Scenario A detection
# Setup: Clean system
npm uninstall -g claude-flow
# Run: detect_installation_state
# Expected: SCENARIO_A

# Test Scenario B detection
# Setup: Install npm global
npm install -g claude-flow@alpha
# Run: detect_installation_state
# Expected: SCENARIO_B
```

**Test 3-7: Each Scenario**
```bash
# Test Scenario A - Global
# Setup: Clean system
# Run: Install global
# Expected: Command works, version correct

# Test Scenario B - Replace
# Setup: npm global installed
# Run: Replace with fork
# Expected: npm removed, fork linked, version correct

# Test Scenario C - Switch
# Setup: Different fork linked
# Run: Switch to vladks
# Expected: Old fork removed, vladks linked

# Test Scenario D - Project
# Setup: Project with npm installation
# Run: Replace with fork
# Expected: npm removed, fork installed

# Test Scenario E - Multiple
# Setup: Multiple projects
# Run: Install in project 1
# Expected: Project 1 uses fork, others unchanged
```

**Test 8: Build Process**
```bash
# Test build from clean
# Setup: Remove dist/
rm -rf /path/to/fork/dist /path/to/fork/dist-cjs
# Run: Build offer accepted
# Expected: Build succeeds, dist/ exists

# Test build failure
# Setup: Remove SWC
npm uninstall @swc/cli
# Run: Build attempt
# Expected: Error caught, solutions offered
```

**Test 9: MCP Configuration**
```bash
# Test MCP add
# Run: MCP configuration
# Expected: claude mcp list shows fork

# Test MCP replace
# Setup: MCP already configured
# Run: MCP configuration
# Expected: User asked, old removed, new added
```

**Test 10: Rollback**
```bash
# Test rollback after global install
# Setup: Fork installed globally
# Run: Rollback
# Expected: Fork removed, system clean

# Test rollback after npm replace
# Setup: npm replaced with fork
# Run: Rollback
# Expected: Fork removed, npm restored
```

### Integration Tests

**Full Workflow Test 1: Fresh → Global → Rollback**
```bash
# Clean system → Install global → Verify → Rollback → Verify clean
```

**Full Workflow Test 2: npm → Replace → Use → Rollback → Verify npm**
```bash
# npm installed → Replace with fork → Test commands → Rollback → Verify npm restored
```

### Sandbox Testing

```bash
# Create isolated test environment
docker run -it node:20 /bin/bash

# OR use npm prefix isolation
export NPM_CONFIG_PREFIX=~/test-npm-prefix
export PATH=$NPM_CONFIG_PREFIX/bin:$PATH

# Test all scenarios without affecting actual system
```

---

## Documentation Plan

### User Guide (installing-local-build.md)
**Sections**:
1. Introduction
2. Prerequisites
3. Step-by-step installation (all methods)
4. Verification steps
5. Usage examples
6. Uninstallation

### Troubleshooting Guide (troubleshooting-local-install.md)
**Sections**:
1. Common errors and solutions
2. Permission issues
3. Version mismatches
4. Build problems
5. MCP issues
6. Rollback procedures
7. Manual cleanup

### Quick Reference (local-install-quickref.md)
**Sections**:
1. Installation commands (cheat sheet)
2. Verification commands
3. Rollback commands
4. Common fixes (one-liners)

---

## Helper Scripts

### Script 1: uninstall-local.sh
```bash
#!/bin/bash
# vladks/scripts/uninstall-local.sh
# Quick rollback script

# Detect installation type
if [[ -n $(npm list -g claude-flow 2>/dev/null) ]]; then
  echo "Removing global installation..."
  npm unlink -g claude-flow 2>/dev/null || npm uninstall -g claude-flow
  echo "✅ Global installation removed"
fi

# Check project installation
if [[ -f "package.json" && -n $(npm list claude-flow 2>/dev/null) ]]; then
  echo "Removing project installation..."
  npm uninstall claude-flow
  echo "✅ Project installation removed"
fi

# Remove MCP
if [[ -n $(claude mcp list 2>/dev/null | grep claude-flow) ]]; then
  echo "Removing MCP server..."
  claude mcp remove claude-flow
  echo "✅ MCP server removed"
fi

echo "Rollback complete!"
```

### Script 2: quick-install.sh
```bash
#!/bin/bash
# vladks/scripts/quick-install.sh
# Fast installation for experienced users

FORK_PATH="/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow"

# Verify fork exists
if [[ ! -d "$FORK_PATH" ]]; then
  echo "❌ Fork not found at $FORK_PATH"
  exit 1
fi

# Verify build exists
if [[ ! -f "$FORK_PATH/dist/src/cli/main.js" ]]; then
  echo "Build not found. Building now..."
  cd "$FORK_PATH"
  npm install && npm run build:ts
fi

# Install globally
echo "Installing globally..."
cd "$FORK_PATH"
npm link

# Configure MCP
echo "Configuring MCP..."
claude mcp add claude-flow claude-flow mcp start 2>/dev/null || echo "⚠️ MCP configuration failed (non-critical)"

# Verify
echo ""
echo "Verifying installation..."
claude-flow --version

echo ""
echo "✅ Installation complete!"
echo "Rollback: npm unlink -g claude-flow"
```

---

## Development Timeline

### Day 1 (4 hours)
- Phase 1: Agent structure & core (2h)
- Phase 2: Scenario A & B implementations (2h)

### Day 2 (4 hours)
- Phase 2: Scenario C, D, E implementations (2h)
- Phase 3: Build management (1h)
- Phase 4: Validation & MCP (1h)

### Day 3 (3 hours)
- Phase 5: Error handling & rollback (2h)
- Phase 6: User interaction & reporting (1h)

### Day 4 (3 hours)
- Testing: Unit tests (1h)
- Testing: Integration tests (1h)
- Documentation: User guides (1h)

### Day 5 (2 hours)
- Helper scripts (1h)
- Final review and polish (1h)

**Total**: ~16 hours

---

## Success Metrics

Installation agent is successful when:

✅ Handles all 5 scenarios correctly
✅ All pre-flight checks work
✅ All validation checks pass
✅ Rollback works for each scenario
✅ Error handling covers all spec errors
✅ MCP configuration works
✅ Build management works
✅ User documentation complete
✅ Helper scripts working
✅ All tests passing

---

## Risk Mitigation

### Risk 1: npm Permission Issues
**Mitigation**: Clear error messages with 3 solutions (fix permissions, change prefix, sudo)

### Risk 2: Multiple Installations Conflict
**Mitigation**: Robust detection logic, clear user choices, verification checks

### Risk 3: Build Failures
**Mitigation**: Build error handlers, retry logic, manual instructions

### Risk 4: Rollback Fails
**Mitigation**: Manual cleanup guide, verification of rollback success

### Risk 5: MCP Configuration Fails
**Mitigation**: Non-critical failure (CLI still works), manual instructions provided

---

## Implementation Notes

### Agent Format
- Written in markdown
- Uses bash code blocks for commands
- Clear section headers for navigation
- User prompts with [WAIT] indicators
- Status indicators: ✅❌⚠️
- Progress indicators for long operations

### Testing Approach
- Use docker or npm prefix isolation
- Test each scenario independently
- Verify rollback for each scenario
- Integration test full workflows
- Sandbox test prevents system pollution

### Documentation Style
- Clear, concise instructions
- Step-by-step procedures
- Command examples with expected output
- Troubleshooting decision trees
- Quick reference for experienced users

---

## Next Steps

1. ✅ Specification complete (agent-spec.md)
2. ✅ Implementation plan complete (this file)
3. ⏳ Create user documentation (Phase 3)
4. ⏳ Implement production agent (Phase 4)
5. ⏳ Create helper scripts (Phase 5)
6. ⏳ Testing in sandbox
7. ⏳ Final review and polish

---

**Version**: 1.0.0
**Created**: 2025-10-08
**Status**: Implementation plan complete, ready for documentation phase
**Estimated Effort**: 16 hours total
**Next File**: vladks/docs/installing-local-build.md
