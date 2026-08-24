# Installation Methods Comparison

## 🎯 Purpose
Document and compare the 3 main installation methods for vladks fork, with detailed testing steps and results.

---

## Method 1: npm link (Global Installation)

### Overview
Creates symbolic links that make the fork available globally as if it were installed via npm.

### How It Works
```
npm link in fork directory:
  1. Creates: /opt/homebrew/lib/node_modules/claude-flow -> fork directory
  2. Creates: /opt/homebrew/bin/claude-flow -> fork/bin/claude-flow.js

npm link claude-flow in project (optional):
  3. Creates: project/node_modules/claude-flow -> global link
```

### Installation Steps

#### Step 1: Link Fork Globally
```bash
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Create global link
npm link

# Output should show:
# /opt/homebrew/lib/node_modules/claude-flow -> /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```

#### Step 2: Verify Global Link
```bash
# Check command location
which claude-flow
# Should return: /opt/homebrew/bin/claude-flow

# Check version
claude-flow --version
# Should return: 2.5.0-alpha.131

# Check it's a symlink
ls -la $(which claude-flow)
# Should show: symlink pointing to fork

# Check global npm
npm list -g claude-flow --depth=0
# Should show: claude-flow@2.5.0-alpha.131 -> /Users/vmks/...
```

#### Step 3: (Optional) Link in Project
```bash
cd /path/to/any-project

# Link to global
npm link claude-flow

# This adds claude-flow to project's node_modules as symlink
```

### Pros
✅ **Global availability**: Works in all projects without per-project installation
✅ **Single build**: One build serves all projects
✅ **Easy updates**: Rebuild once, all projects use new version
✅ **Standard workflow**: Uses npm's built-in linking mechanism
✅ **Clean uninstall**: `npm unlink` removes everything

### Cons
❌ **Global namespace**: Replaces any npm global installation
❌ **All or nothing**: Can't have different versions per project easily
❌ **Requires fork access**: Projects need access to fork directory path
❌ **Symlink fragility**: If fork directory moves, links break

### Use Cases
- **Best for**: Single developer, consistent version across all projects
- **Best for**: Active development on fork
- **Best for**: Testing fork changes across multiple projects

### Validation Checklist
```bash
# 1. Command available
which claude-flow
# ✓ Returns path

# 2. Correct version
claude-flow --version
# ✓ Shows 2.5.0-alpha.131

# 3. Is symlink
ls -la $(which claude-flow)
# ✓ Shows symlink to fork

# 4. Can run commands
claude-flow --help
# ✓ Shows help

# 5. Can initialize project
mkdir test-project && cd test-project
npx claude-flow init
# ✓ Copies agents and templates
```

### Uninstall/Rollback
```bash
# Remove global link
npm unlink -g claude-flow

# Or from fork directory
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm unlink

# Restore npm version (if desired)
npm install -g claude-flow@alpha

# Verify npm version restored
claude-flow --version
# Should show upstream version (e.g., 2.5.0-alpha.139)
```

### Troubleshooting

#### Issue: "npm link" fails with EACCES
**Cause**: Permission issues with npm global directory
**Solution**:
```bash
# Option 1: Fix npm permissions (recommended)
# See: https://docs.npmjs.com/resolving-eacces-permissions-errors

# Option 2: Use sudo (not recommended)
sudo npm link

# Option 3: Use different npm prefix
npm config set prefix ~/.npm-global
export PATH=~/.npm-global/bin:$PATH
npm link
```

#### Issue: Command not found after npm link
**Cause**: npm bin directory not in PATH
**Check**:
```bash
# Where is npm bin?
npm bin -g
# Should be in your PATH

# Check PATH
echo $PATH | tr ':' '\n' | grep npm
```
**Solution**: Add npm bin to PATH in ~/.zshrc or ~/.bashrc

#### Issue: Wrong version after npm link
**Cause**: Multiple installations or npm cache
**Solution**:
```bash
# Clear npm cache
npm cache clean --force

# Unlink and relink
npm unlink -g claude-flow
cd /path/to/fork
npm link

# Verify
which claude-flow
claude-flow --version
```

---

## Method 2: npm install /path (Project-Specific)

### Overview
Installs the fork directly into a specific project's node_modules using a file path.

### How It Works
```
npm install /path/to/fork:
  1. Copies fork to: project/node_modules/claude-flow
  2. Creates bin link: project/node_modules/.bin/claude-flow
  3. Adds to package.json (if --save used)
```

### Installation Steps

#### Step 1: Install in Project
```bash
cd /path/to/your-project

# Install from fork path
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Or with --save to add to package.json
npm install --save /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```

#### Step 2: Verify Project Installation
```bash
# Check if installed
npm list claude-flow

# Should show:
# claude-flow@2.5.0-alpha.131 -> /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Check bin exists
ls -la node_modules/.bin/claude-flow

# Run with npx
npx claude-flow --version
# Should return: 2.5.0-alpha.131
```

#### Step 3: Check package.json
```bash
cat package.json | grep claude-flow

# Should show (if --save used):
# "claude-flow": "file:../../../_dev_tools/claude-flow-vladks/claude-flow"
```

### Pros
✅ **Project isolation**: Each project can have different version
✅ **No global pollution**: Doesn't affect other projects
✅ **Explicit dependency**: Clear in package.json what's being used
✅ **Team compatible**: Team members can install same way
✅ **Version control**: Can commit package.json with file: dependency

### Cons
❌ **Per-project installation**: Must install in every project
❌ **Disk space**: Each project has copy (or symlink)
❌ **Path dependency**: If fork moves, package.json path breaks
❌ **Update hassle**: Must reinstall in each project after fork changes
❌ **Not global**: Can't run `claude-flow` globally

### Use Cases
- **Best for**: Different versions needed per project
- **Best for**: Team development (everyone installs same way)
- **Best for**: When global installation is not desired
- **Best for**: Testing fork in one project before going global

### Validation Checklist
```bash
# 1. Listed in node_modules
npm list claude-flow
# ✓ Shows version and path

# 2. Can run with npx
npx claude-flow --version
# ✓ Shows 2.5.0-alpha.131

# 3. Can initialize
npx claude-flow init
# ✓ Works

# 4. Bin link exists
ls node_modules/.bin/claude-flow
# ✓ File exists

# 5. (Optional) In package.json
grep claude-flow package.json
# ✓ Shows file: dependency
```

### Uninstall/Rollback
```bash
# Uninstall from project
npm uninstall claude-flow

# Or install npm version instead
npm install claude-flow@alpha

# Verify
npm list claude-flow
# Should show npm registry version
```

### Troubleshooting

#### Issue: "Cannot find module" after install
**Cause**: Installation incomplete or node_modules corrupted
**Solution**:
```bash
# Remove node_modules and reinstall
rm -rf node_modules package-lock.json
npm install
```

#### Issue: Path in package.json is absolute
**Cause**: npm install uses absolute path by default
**Impact**: package.json not portable to other machines
**Solution**:
```bash
# Edit package.json manually to use relative path
# Change: "file:/absolute/path"
# To: "file:../relative/path"
```

#### Issue: Fork changes not reflected
**Cause**: npm install copied files, not linked
**Solution**:
```bash
# Reinstall to get latest changes
npm install /path/to/fork --force

# Or use npm link method instead for development
```

---

## Method 3: Direct MCP Path (MCP Server Only)

### Overview
Configure MCP server to point directly to fork build without installing via npm. Global CLI still uses npm or isn't available.

### How It Works
```
claude mcp add:
  1. Updates Claude Code MCP configuration
  2. Points MCP server to fork's dist/src/cli/main.js
  3. MCP server runs fork code
  4. Global CLI (if exists) remains unchanged
```

### Installation Steps

#### Step 1: Ensure Build Exists
```bash
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Check build
ls dist/src/cli/main.js
# Should exist

# If not, build
npm run build
```

#### Step 2: Configure MCP Server
```bash
# Add MCP server pointing to fork
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

# Or if using the binary
claude mcp add claude-flow /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/bin/claude-flow mcp start
```

#### Step 3: Verify MCP Configuration
```bash
# List MCP servers
claude mcp list

# Should show claude-flow with fork path

# Test MCP server
# (In Claude Code, try using MCP tools)
```

### Pros
✅ **Minimal installation**: Only MCP affected, CLI unchanged
✅ **No npm pollution**: Doesn't touch global or project npm
✅ **Quick setup**: One command
✅ **Easy to test**: Can switch MCP server easily
✅ **Selective usage**: Only MCP tools use fork, CLI can be different

### Cons
❌ **CLI not affected**: Global `claude-flow` command still uses npm version
❌ **MCP only**: Only MCP tools benefit from fork changes
❌ **Path dependency**: If fork moves, MCP config breaks
❌ **Less integrated**: Not a full installation
❌ **Confusion**: CLI and MCP may be different versions

### Use Cases
- **Best for**: Testing MCP server changes only
- **Best for**: When CLI installation not desired
- **Best for**: Quick experimentation with fork
- **Best for**: Running MCP from fork, CLI from npm

### Validation Checklist
```bash
# 1. MCP server listed
claude mcp list | grep claude-flow
# ✓ Shows fork path

# 2. MCP server starts
# (Check Claude Code logs)

# 3. MCP tools work
# (In Claude Code, test using MCP tools)
# Example: mcp__claude-flow__swarm_init

# 4. CLI version (if checking separation)
claude-flow --version
# May show npm version if CLI not installed from fork
```

### Uninstall/Rollback
```bash
# Remove MCP server
claude mcp remove claude-flow

# Re-add with npm version
claude mcp add claude-flow npx claude-flow@alpha mcp start

# Verify
claude mcp list
```

### Troubleshooting

#### Issue: MCP server won't start
**Cause**: Path incorrect or build incomplete
**Check**:
```bash
# Verify file exists
ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js

# Try running manually
node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start
```

#### Issue: MCP tools not found
**Cause**: MCP server not responding
**Check**: Claude Code logs for MCP server errors

#### Issue: Wrong version in MCP
**Cause**: MCP server using cached version or wrong path
**Solution**:
```bash
# Remove and re-add
claude mcp remove claude-flow
claude mcp add claude-flow node /path/to/fork/dist/src/cli/main.js mcp start

# Restart Claude Code
```

---

## Comparison Matrix

| Feature | Method 1: npm link | Method 2: npm install /path | Method 3: MCP Direct |
|---------|-------------------|----------------------------|---------------------|
| **Scope** | Global | Project-specific | MCP only |
| **CLI Available** | Yes (global) | Yes (npx) | No |
| **MCP Server** | Yes | Yes | Yes |
| **Multi-project** | All projects | Per project | All projects (MCP only) |
| **Disk Usage** | Low (symlink) | Medium-High (per project) | Low (one build) |
| **Update Process** | Rebuild once | Reinstall each project | Rebuild once |
| **Uninstall** | npm unlink | npm uninstall | claude mcp remove |
| **Complexity** | Low | Medium | Low |
| **Best For** | Active development | Isolated testing | MCP-only testing |

---

## Recommended Method by Scenario

### Scenario A: Single Developer, Active Development
**Recommendation**: **Method 1 (npm link)**
- Global access
- Easy to update
- One build for all

### Scenario B: Testing in One Project First
**Recommendation**: **Method 2 (npm install /path)**
- Isolated to one project
- Doesn't affect others
- Easy to remove

### Scenario C: Multiple Projects, Different Versions
**Recommendation**: **Method 2 (npm install /path)** per project
- Each project controls version
- No conflicts

### Scenario D: Just Testing MCP Changes
**Recommendation**: **Method 3 (MCP Direct)**
- Quick setup
- Minimal impact
- Easy to revert

### Scenario E: Team Development
**Recommendation**: **Method 2 (npm install /path)** with relative paths
- Team can replicate
- Documented in package.json
- Consistent across team

---

## Combined Installation (Recommended for vladks)

### Best Approach: Method 1 + Proper MCP Config
```bash
# Step 1: Global link for CLI
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link

# Step 2: Configure MCP to use global
claude mcp add claude-flow npx claude-flow mcp start

# OR point MCP to fork directly
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

# Result:
# - CLI: claude-flow (global, from fork)
# - MCP: Points to fork
# - All projects: Use fork via npx or global command
```

---

## Testing Results

### Method 1 Testing
*To be filled during actual testing*
- Installation time:
- Verification steps passed:
- Issues encountered:
- Notes:

### Method 2 Testing
*To be filled during actual testing*
- Installation time:
- Verification steps passed:
- Issues encountered:
- Notes:

### Method 3 Testing
*To be filled during actual testing*
- MCP configuration successful:
- MCP tools working:
- Issues encountered:
- Notes:

---

**Last Updated**: 2025-10-08
**Phase**: 1.3 - Installation Methods
**Status**: Documentation complete, ready for actual testing
