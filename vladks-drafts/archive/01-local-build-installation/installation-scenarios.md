# Installation Scenarios & Handling

## 🎯 Purpose
Document all possible installation scenarios and how the agent should handle each one.

---

## Scenario A: Fresh Installation (No claude-flow)

### Detection
```bash
which claude-flow
# Returns: (empty) or "not found"

npm list -g claude-flow
# Returns: (empty)
```

### Current State
- No global claude-flow installation
- No project-local installation
- User has never installed claude-flow

### Recommended Action
**Present user with 2 options**:

#### Option A1: Global Installation (Recommended for most users)
```bash
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
```
**Result**: `claude-flow` command available globally in all projects

**Pros**:
- Available everywhere
- One build serves all projects
- Easy to update

**Cons**:
- Global namespace (but that's fine, no conflicts)

#### Option A2: Project-Only Installation
```bash
cd /path/to/user-project
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```
**Result**: `claude-flow` available only in this project

**Pros**:
- Project-specific version control
- Doesn't affect other projects

**Cons**:
- Must install in each project
- Larger project size

### Agent Behavior
```
DETECT: No claude-flow found
SAY: "No claude-flow installation detected."
ASK: "Install globally (available everywhere) or project-only?"
USER CHOOSES: [global/project]
IF global:
  RUN: cd fork && npm link
  VERIFY: which claude-flow
ELSE:
  ASK: "Project path?"
  RUN: cd project && npm install [fork-path]
  VERIFY: npm list claude-flow
```

### Validation
```bash
# For global
which claude-flow
# Should return: /opt/homebrew/bin/claude-flow (or similar)

claude-flow --version
# Should return: 2.5.0-alpha.131

# For project
npm list claude-flow
# Should show: claude-flow@2.5.0-alpha.131 -> /path/to/fork
```

---

## Scenario B: npm Global Installation Exists

### Detection
```bash
npm list -g claude-flow
# Returns: claude-flow@2.5.0-alpha.139  # Upstream version

which claude-flow
# Returns: /opt/homebrew/bin/claude-flow
```

### Current State
- User installed: `npm install -g claude-flow@alpha`
- Version: 2.5.0-alpha.139 (upstream, 8 versions ahead of fork)
- Installed from npm registry

### Recommended Action
**Present user with 3 options**:

#### Option B1: Replace Global (Use fork instead)
```bash
# Uninstall npm version
npm uninstall -g claude-flow

# Link fork
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
```
**Result**: Global command now uses fork version

**Pros**:
- Clean replacement
- Fork available globally
- No version confusion

**Cons**:
- Loses upstream version (can reinstall anytime)
- Affects all projects globally

#### Option B2: Coexist (Project-specific fork)
```bash
# Keep npm global
# Install fork in specific project only
cd /path/to/project
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```
**Result**:
- Global command still uses npm version
- This project uses fork version
- `npx claude-flow` in project uses fork

**Pros**:
- Both versions available
- Global unaffected
- Project-specific control

**Cons**:
- Version confusion possible
- Need to remember which project uses which

#### Option B3: Keep npm Global (Don't install fork)
```bash
# Do nothing, keep npm version
```
**Result**: No change

**Use case**: User decides they don't need fork after all

### Agent Behavior
```
DETECT: npm global found (version X.X.X)
SAY: "Found npm global claude-flow version X.X.X"
SAY: "Fork version is 2.5.0-alpha.131 (Y versions behind/ahead)"
WARN: "Installing fork will change your global claude-flow command"
ASK: "Replace global with fork, install project-only, or cancel?"
USER CHOOSES: [replace/project/cancel]
IF replace:
  RUN: npm uninstall -g claude-flow
  RUN: cd fork && npm link
  VERIFY: claude-flow --version === fork version
ELSE IF project:
  ASK: "Project path?"
  RUN: cd project && npm install [fork-path]
  VERIFY: npx claude-flow --version === fork version (in project)
ELSE:
  SAY: "Installation cancelled. npm version unchanged."
  EXIT
```

### Validation
```bash
# For replace
npm list -g claude-flow
# Should NOT list npm version

which claude-flow
# Should return: points to fork

claude-flow --version
# Should return: 2.5.0-alpha.131

# For coexist
npm list -g claude-flow
# Should still show npm version

cd /path/to/project
npx claude-flow --version
# Should return: 2.5.0-alpha.131 (fork)

cd /different/project
npx claude-flow --version
# Should return: 2.5.0-alpha.139 (npm)
```

### Rollback
```bash
# If replacement fails or user wants to revert
npm unlink claude-flow
npm install -g claude-flow@alpha
```

---

## Scenario C: Already Linked to Different Fork

### Detection
```bash
which claude-flow
# Returns: /opt/homebrew/bin/claude-flow

ls -la /opt/homebrew/bin/claude-flow
# Shows: symlink to /different/fork/path

readlink $(which claude-flow)
# Returns: ../lib/node_modules/claude-flow/bin/claude-flow.js

npm list -g --depth=0 claude-flow
# Shows: claude-flow@X.X.X -> /different/fork/path
```

### Current State
- User previously ran `npm link` in a different fork
- Global command points to different fork
- User wants to switch to vladks fork

### Recommended Action
**Present user with choice**:

#### Option C1: Switch to vladks Fork
```bash
# Unlink previous fork
cd /previous/fork/path
npm unlink

# Link vladks fork
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
```
**Result**: Global command now uses vladks fork

**Pros**:
- Clean switch
- No conflicts

**Cons**:
- Previous fork no longer linked
- Need to remember previous fork path to switch back

#### Option C2: Keep Current, Install vladks Project-Only
```bash
# Keep current global link
# Install vladks in specific project
cd /path/to/project
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```
**Result**:
- Global still uses previous fork
- This project uses vladks fork

**Pros**:
- Both forks available
- Can compare behavior

**Cons**:
- Complexity
- Version confusion

### Agent Behavior
```
DETECT: npm link found pointing to [different-path]
SAY: "Global claude-flow is linked to: [different-path]"
ASK: "Path is not vladks fork. Switch to vladks fork?"
USER CHOOSES: [yes/no]
IF yes:
  # Can't unlink from different directory easily
  # Use npm unlink globally
  RUN: npm uninstall -g claude-flow  # Safer than unlinking
  RUN: cd fork && npm link
  VERIFY: readlink of command points to vladks fork
ELSE:
  SAY: "Keeping current link. Install vladks in project instead?"
  IF yes:
    ASK: "Project path?"
    RUN: cd project && npm install [fork-path]
```

### Validation
```bash
# Verify switch worked
readlink $(which claude-flow)
# Should contain: .../_dev_tools/claude-flow-vladks/...

claude-flow --version
# Should return: 2.5.0-alpha.131
```

---

## Scenario D: Project-Specific Installation Exists

### Detection
```bash
cd /path/to/project
npm list claude-flow
# Returns: claude-flow@X.X.X -> /some/path OR from npm
```

### Current State
- Project has claude-flow in package.json or node_modules
- Could be from npm or another fork
- User wants to use vladks fork

### Recommended Action
**Present user with choice**:

#### Option D1: Replace Project Installation
```bash
cd /path/to/project
npm uninstall claude-flow
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```
**Result**: Project now uses vladks fork

**Pros**:
- Clean replacement
- Clear which version is used

**Cons**:
- Loses previous version (can reinstall)

#### Option D2: Keep Existing
```bash
# Do nothing
```
**Result**: Project keeps current installation

**Use case**: User decides current version is fine

### Agent Behavior
```
DETECT: Project has claude-flow installed
SAY: "Project has claude-flow [version] from [source]"
ASK: "Replace with vladks fork or keep existing?"
USER CHOOSES: [replace/keep]
IF replace:
  RUN: npm uninstall claude-flow
  RUN: npm install [fork-path]
  VERIFY: npm list claude-flow shows fork path
ELSE:
  SAY: "Keeping existing installation"
  EXIT
```

---

## Scenario E: Multiple Projects Need Different Versions

### Situation
User has:
- Project A: Needs upstream npm version
- Project B: Needs vladks fork
- Project C: Needs different fork

### Detection
N/A - This is a user requirement, not something we detect

### Recommended Solution
**Do NOT use global npm link**

Instead:
- Install specific version in each project
- Use npm or path-based installation
- Keep global unlinked or use most common version

#### Setup
```bash
# Project A (uses npm version)
cd /path/to/projectA
npm install claude-flow@alpha

# Project B (uses vladks fork)
cd /path/to/projectB
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Project C (uses different fork)
cd /path/to/projectC
npm install /path/to/different-fork
```

#### Verification
```bash
# Each project uses its own version
cd projectA && npx claude-flow --version  # Shows npm version
cd projectB && npx claude-flow --version  # Shows vladks version
cd projectC && npx claude-flow --version  # Shows other fork version
```

### Agent Behavior
```
IF user indicates multiple projects need different versions:
  SAY: "For multiple versions, install per-project"
  SAY: "Do NOT use global npm link"
  ASK: "Which project to install vladks fork in?"
  GET: project path
  RUN: cd project && npm install [fork-path]
  SAY: "Repeat for other projects as needed"
```

---

## Special Case: MCP Server Configuration

### All Scenarios Must Handle MCP

After ANY installation method, MCP server must be configured:

#### If Global Installation
```bash
# MCP command will resolve globally
claude mcp add claude-flow npx claude-flow mcp start
# OR
claude mcp add claude-flow claude-flow mcp start
```

#### If Project-Only Installation
```bash
# MCP must point to project location
claude mcp add claude-flow node /path/to/project/node_modules/claude-flow/dist/src/cli/main.js
```

#### If Direct Path (No npm)
```bash
# MCP points to fork directly
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js
```

### Agent Must:
1. Determine which installation method was used
2. Configure MCP server appropriately
3. Test MCP server responds
4. Verify MCP is using correct version

---

## Decision Matrix

| Scenario | Detection | Default Action | Alternative | Validation |
|----------|-----------|----------------|-------------|------------|
| A: Fresh | no claude-flow | Global link | Project install | which command |
| B: npm global | npm list -g | Ask user | Project install | version check |
| C: Different fork | readlink | Ask to switch | Project install | readlink verify |
| D: Project install | npm list | Ask to replace | Keep existing | npm list verify |
| E: Multiple | User tells us | Per-project | N/A | Each project check |

---

## Error Handling

### Build Doesn't Exist
```
IF dist/ not found:
  SAY: "Build not found. Building now..."
  RUN: npm install && npm run build
  IF build fails:
    ERROR: "Build failed. Check errors above."
    SUGGEST: "Try running 'npm install' manually"
    EXIT
```

### Permission Denied
```
IF "EACCES" error:
  SUGGEST: "Try running with sudo OR fix npm permissions"
  SUGGEST: "See: https://docs.npmjs.com/resolving-eacces-permissions-errors"
  EXIT
```

### Path Not Found
```
IF fork path doesn't exist:
  ERROR: "Fork path not found: [path]"
  ASK: "Enter correct fork path:"
  GET: new path
  RETRY
```

### Version Mismatch After Install
```
IF installed version != expected:
  WARN: "Version mismatch detected"
  SAY: "Expected: 2.5.0-alpha.131"
  SAY: "Got: [actual version]"
  SUGGEST: "Check if build is up to date"
  ASK: "Rebuild and retry?"
```

---

**Last Updated**: 2025-10-08
**Phase**: 1.2 - Installation Scenarios
**Next**: Test actual installation methods
