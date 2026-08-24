# Installing vladks Fork - User Guide

**Version**: 1.0.0
**Last Updated**: 2025-10-08
**Status**: Production Ready

---

## Quick Start

### For Experienced Users

```bash
# Global installation
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
claude-flow --version  # Should be: 2.5.0-alpha.131

# Project installation
cd /path/to/project
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npx claude-flow --version  # Should be: 2.5.0-alpha.131

# MCP configuration
claude mcp add claude-flow claude-flow mcp start
```

### For First-Time Users

**Follow these steps**:
1. [Check Prerequisites](#prerequisites) (2 minutes)
2. [Choose Installation Method](#choosing-installation-method) (1 minute)
3. [Install](#installation-steps) (3-5 minutes)
4. [Verify](#verification) (1 minute)

**Total Time**: 5-10 minutes

---

## Prerequisites

### Required

| Requirement | How to Check | Minimum Version |
|-------------|-------------|-----------------|
| **Node.js** | `node --version` | 20.0.0 |
| **npm** | `npm --version` | 9.0.0 |
| **Fork cloned** | `ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow` | Directory exists |
| **Disk space** | `df -h` | 500MB free |

### Optional

- **Claude Code CLI** (for MCP integration): `claude --version`
- **Git** (for fork updates): `git --version`

### Quick Prerequisites Check

```bash
# Run all checks at once
echo "Node.js: $(node --version)"
echo "npm: $(npm --version)"
echo "Fork: $(ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/package.json 2>/dev/null && echo 'Found' || echo 'Missing')"
echo "Disk: $(df -h /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow | awk 'NR==2 {print $4}') available"
```

**If Node.js < 20**:
```bash
# Using Homebrew (macOS)
brew install node@20

# Using nvm (recommended)
nvm install 20 && nvm use 20
```

**If npm < 9**:
```bash
npm install -g npm@latest
```

---

## Choosing Installation Method

### Decision Guide

**Choose Global (Method 1)** if you:
- ✅ Want fork available in all projects
- ✅ Are the only developer on this machine
- ✅ Want to use fork for daily work

**Choose Project (Method 2)** if you:
- ✅ Only need fork in specific project(s)
- ✅ Need different versions in different projects
- ✅ Work on a team (fork in package.json)

**Choose MCP-Only (Method 3)** if you:
- ✅ Only want to test MCP changes
- ✅ Want to keep existing CLI installation
- ✅ Need quick experimentation

### Comparison Table

| Feature | Global | Project | MCP-Only |
|---------|--------|---------|----------|
| **Command** | `claude-flow` | `npx claude-flow` | N/A |
| **Scope** | All projects | One project | Claude Code only |
| **Team Use** | Not recommended | ✅ Yes | N/A |
| **Disk Usage** | Low (symlink) | Medium (per project) | Low |
| **Update Ease** | Easy (rebuild once) | Harder (per project) | Easy |

---

## Installation Steps

### Method 1: Global Installation

**Best for**: Daily development across all projects

#### Step 1: Build the Fork (if needed)

```bash
# Check if build exists
ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js

# If missing, build it
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm install
npm run build:ts  # Takes ~1 minute
```

#### Step 2: Check Current Installation

```bash
# Check if you already have claude-flow
npm list -g claude-flow --depth=0

# Three possible outcomes:
# 1. (empty) → Fresh install, proceed to Step 3
# 2. Shows version → You have npm global, see Scenario B below
# 3. Shows "-> /path" → You have linked fork, see Scenario C below
```

#### Step 3A: Fresh Install (No Existing Installation)

```bash
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link

# Verify
which claude-flow  # Should return: /opt/homebrew/bin/claude-flow
claude-flow --version  # Should return: 2.5.0-alpha.131
```

#### Step 3B: Replace npm Global Installation

```bash
# You have npm version installed, fork will replace it
npm uninstall -g claude-flow
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link

# Verify
claude-flow --version  # Should return: 2.5.0-alpha.131 (fork version)
```

**To restore npm version later**:
```bash
npm unlink -g claude-flow
npm install -g claude-flow@alpha
```

#### Step 3C: Switch from Different Fork

```bash
# You have different fork linked
readlink -f $(which claude-flow)  # See current fork path

# Switch to vladks fork
npm uninstall -g claude-flow
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link

# Verify
readlink -f $(which claude-flow)  # Should contain "vladks"
claude-flow --version  # Should return: 2.5.0-alpha.131
```

#### Step 4: Configure MCP (Optional)

```bash
claude mcp add claude-flow claude-flow mcp start

# Verify
claude mcp list  # Should show: claude-flow
```

**Success!** Fork is now installed globally. Jump to [Using the Fork](#using-the-fork).

---

### Method 2: Project Installation

**Best for**: Specific projects, team development

#### Step 1: Navigate to Project

```bash
cd /path/to/your-project
```

#### Step 2: Check Current Installation

```bash
# Check if project already has claude-flow
npm list claude-flow

# If shows version → See Step 3B (replace existing)
# If empty → See Step 3A (fresh install)
```

#### Step 3A: Fresh Install in Project

```bash
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Verify
npm list claude-flow  # Should show: -> /path/to/fork
npx claude-flow --version  # Should return: 2.5.0-alpha.131
```

#### Step 3B: Replace Existing Installation

```bash
# Uninstall current version
npm uninstall claude-flow

# Install fork
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Verify
npm list claude-flow  # Should show: -> /path/to/fork
npx claude-flow --version  # Should return: 2.5.0-alpha.131
```

#### Step 4: Configure MCP (Optional)

```bash
# Use direct path for project installation
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

# Verify
claude mcp list  # Should show: claude-flow
```

**Success!** Fork is now installed in this project. Jump to [Using the Fork](#using-the-fork).

---

### Method 3: MCP-Only Installation

**Best for**: Testing MCP changes without installing CLI

#### Step 1: Configure MCP Server

```bash
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

# Verify
claude mcp list  # Should show: claude-flow
```

#### Step 2: Test in Claude Code

1. Open Claude Code
2. Start new conversation
3. Look for `mcp__claude-flow__*` tools in context

**Success!** MCP is configured. Your global CLI remains unchanged.

---

## Verification

### Quick Verification

```bash
# For global installation
which claude-flow && claude-flow --version

# For project installation
cd /path/to/project && npx claude-flow --version

# For MCP
claude mcp list | grep claude-flow
```

### Complete Verification

#### Global Installation Checklist

| Check | Command | Expected Result |
|-------|---------|-----------------|
| ✅ Command exists | `which claude-flow` | Returns path |
| ✅ Correct version | `claude-flow --version` | 2.5.0-alpha.131 |
| ✅ Help works | `claude-flow --help` | Shows help text |
| ✅ Listed in npm | `npm list -g claude-flow` | Shows version or link |
| ✅ MCP configured | `claude mcp list \| grep claude-flow` | Shows claude-flow |

#### Project Installation Checklist

| Check | Command | Expected Result |
|-------|---------|-----------------|
| ✅ Listed | `npm list claude-flow` | Shows -> fork path |
| ✅ Correct version | `npx claude-flow --version` | 2.5.0-alpha.131 |
| ✅ Help works | `npx claude-flow --help` | Shows help text |
| ✅ Bin exists | `ls node_modules/.bin/claude-flow` | File exists |
| ✅ MCP configured | `claude mcp list \| grep claude-flow` | Shows claude-flow |

---

## Using the Fork

### Initialize in a Project

```bash
cd /path/to/your-project

# Global installation
claude-flow init

# Project installation
npx claude-flow init

# This creates:
# - .claude/agents/ (74 agent files)
# - CLAUDE.md (project configuration)
# - settings.json (optional)
```

### Run Commands

```bash
# Global installation
claude-flow --help
claude-flow --version
claude-flow init

# Project installation
npx claude-flow --help
npx claude-flow --version
npx claude-flow init
```

### Use MCP Tools (Claude Code)

After MCP configuration, tools are available in conversations:
- `mcp__claude-flow__swarm_init` - Initialize swarm
- `mcp__claude-flow__agent_spawn` - Spawn agents
- `mcp__claude-flow__task_orchestrate` - Orchestrate tasks
- `mcp__claude-flow__memory_usage` - Memory management
- And 30+ more...

---

## Updating the Fork

### After Making Code Changes

```bash
# 1. Navigate to fork
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# 2. Pull latest (if from git)
git pull origin main

# 3. Rebuild
npm run build:ts

# 4. For global: No action needed (auto-updates)
# 5. For project: Reinstall in each project
cd /path/to/project
npm install /path/to/fork --force

# 6. Verify
claude-flow --version  # or npx claude-flow --version
```

---

## Uninstallation

### Remove Global Installation

```bash
# Unlink fork
npm unlink -g claude-flow

# Verify removed
which claude-flow  # Should be empty

# Remove MCP
claude mcp remove claude-flow

# Optional: Restore npm version
npm install -g claude-flow@alpha
```

### Remove Project Installation

```bash
cd /path/to/project

# Uninstall fork
npm uninstall claude-flow

# Verify removed
npm list claude-flow  # Should be empty

# Optional: Install npm version
npm install claude-flow@alpha
```

### Complete Cleanup

```bash
# Remove all installations
npm unlink -g claude-flow 2>/dev/null
npm uninstall -g claude-flow 2>/dev/null
sudo rm $(npm bin -g)/claude-flow 2>/dev/null

# Clear cache
npm cache clean --force

# Remove MCP
claude mcp remove claude-flow 2>/dev/null

# Verify clean
which claude-flow  # Should be empty
npm list -g claude-flow  # Should be empty
claude mcp list | grep claude-flow  # Should be empty
```

---

## Advanced Scenarios

### Multiple Projects with Different Versions

**Setup**:
```bash
# Project A: npm version
cd /path/to/projectA
npm install claude-flow@alpha

# Project B: vladks fork
cd /path/to/projectB
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Project C: different fork
cd /path/to/projectC
npm install /path/to/different-fork
```

**Verification**:
```bash
cd projectA && npx claude-flow --version  # npm version
cd projectB && npx claude-flow --version  # 2.5.0-alpha.131
cd projectC && npx claude-flow --version  # different version
```

**Important**: Do NOT use `npm link` globally if you need different versions per project.

---

### Coexist: Global npm + Project Fork

**Setup**:
```bash
# Keep npm global
# (don't uninstall)

# Install fork in project
cd /path/to/project
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Result:
# - Outside project: uses npm version
# - Inside project: uses fork version
```

**Verification**:
```bash
# Outside project
claude-flow --version  # npm version
npx claude-flow --version  # npm version

# Inside project
npx claude-flow --version  # 2.5.0-alpha.131 (fork)
```

---

## Troubleshooting Quick Reference

### Command Not Found After Installation

```bash
# Add npm bin to PATH
echo 'export PATH="$(npm bin -g):$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### Wrong Version Showing

```bash
# Clear cache and reinstall
npm uninstall -g claude-flow
npm cache clean --force
cd /path/to/fork && npm link
claude-flow --version
```

### Permission Denied (EACCES)

```bash
# Fix npm permissions (recommended)
mkdir ~/.npm-global
npm config set prefix ~/.npm-global
echo 'export PATH=~/.npm-global/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
npm link
```

### Build Missing or Fails

```bash
# Build the fork
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm install
npm run build:ts

# Verify
ls dist/src/cli/main.js  # Should exist
```

### MCP Not Working

```bash
# Restart Claude Code
# Then reconfigure MCP
claude mcp remove claude-flow
claude mcp add claude-flow claude-flow mcp start  # For global
# OR
claude mcp add claude-flow node /path/to/fork/dist/src/cli/main.js mcp start  # For project
```

**For complete troubleshooting**: See TROUBLESHOOTING.md

---

## Quick Reference: Common Commands

### Installation

```bash
# Global
cd /path/to/fork && npm link

# Project
cd /path/to/project && npm install /path/to/fork

# Build (if needed)
cd /path/to/fork && npm run build:ts
```

### Verification

```bash
# Global
which claude-flow
claude-flow --version

# Project
npm list claude-flow
npx claude-flow --version

# MCP
claude mcp list | grep claude-flow
```

### Uninstallation

```bash
# Global
npm unlink -g claude-flow

# Project
npm uninstall claude-flow

# MCP
claude mcp remove claude-flow
```

### MCP Configuration

```bash
# Global installation
claude mcp add claude-flow claude-flow mcp start

# Project installation
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start

# Update existing
claude mcp remove claude-flow
claude mcp add claude-flow [command]
```

### Diagnostics

```bash
# Check installation status
which claude-flow
npm list -g claude-flow
readlink -f $(which claude-flow)
claude mcp list

# Check system
node --version
npm --version
df -h
```

---

## FAQ

### Q: What's the difference between the fork and upstream?

**A**: Fork version is 2.5.0-alpha.131, upstream is 2.5.0-alpha.139 (8 versions ahead). The fork may contain custom features or fixes not in upstream yet.

### Q: Can I use both npm version and fork?

**A**: Yes, using Method 2 (project installation). Keep npm global, install fork in specific projects.

### Q: Will this affect other projects?

**A**:
- **Global install**: Yes, all projects use fork
- **Project install**: No, only affects that project
- **MCP-only**: No, CLI unchanged

### Q: How do I switch back to npm version?

**A**:
```bash
npm unlink -g claude-flow
npm install -g claude-flow@alpha
```

### Q: What if the fork path changes?

**A**: For global (npm link), just re-run `npm link` from new location. For project installation, reinstall with new path.

### Q: Do I need to rebuild after pulling changes?

**A**: Yes, run `npm run build:ts` after pulling updates.

### Q: Can I install without MCP?

**A**: Yes, MCP is optional. CLI works fine without it.

### Q: How do I know which version is running?

**A**: Run `claude-flow --version` (global) or `npx claude-flow --version` (project).

### Q: What if `npm link` fails with permission error?

**A**: See [Permission Denied](#permission-denied-eacces) or TROUBLESHOOTING.md#permission-errors

### Q: Is this safe to use in production?

**A**: The fork is 8 versions behind upstream. Use with caution in production. Test thoroughly.

---

## Next Steps

After successful installation:

1. **Read project configuration**
   ```bash
   cat .claude/CLAUDE.md  # In your project
   ```

2. **Explore available agents**
   ```bash
   ls .claude/agents/  # 74+ agent files
   ```

3. **Try SPARC workflow**
   ```bash
   npx claude-flow sparc modes  # List modes
   npx claude-flow sparc run spec-pseudocode "your task"
   ```

4. **Test swarm features**
   - Use MCP tools in Claude Code
   - Explore swarm coordination

5. **Read vladks enhancements**
   - `vladks/features/` - Custom features
   - `vladks/agents/` - Custom agents
   - `vladks/docs/` - Additional documentation

---

## Support & Resources

### Documentation
- **Feature Spec**: FEATURE.md - Technical requirements
- **Agent Spec**: AGENT_SPEC.md - Implementation details
- **Troubleshooting**: TROUBLESHOOTING.md - Complete error guide

### Upstream Resources
- **Repository**: https://github.com/ruvnet/claude-flow
- **Issues**: https://github.com/ruvnet/claude-flow/issues
- **Discussions**: https://github.com/ruvnet/claude-flow/discussions

### Fork Resources
- **Fork Repository**: https://github.com/vladimir-ks/claude-flow-vladks
- **vladks Features**: `vladks/features/`
- **vladks Agents**: `vladks/agents/`

---

**Version**: 1.0.0
**Last Updated**: 2025-10-08
**Fork Version**: 2.5.0-alpha.131
**Upstream Version**: 2.5.0-alpha.139
**Status**: Production Ready
