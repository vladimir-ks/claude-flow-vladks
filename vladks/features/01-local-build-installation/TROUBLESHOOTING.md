# Troubleshooting: Local Fork Installation

**Version**: 1.0.0
**Last Updated**: 2025-10-08
**References**: FEATURE.md, AGENT_SPEC.md, USER_GUIDE.md

---

## Quick Diagnosis

### Decision Tree

```
Installation Failed?
├─ Before installation started?
│  └─ See: Pre-Flight Issues
├─ During npm link/install?
│  └─ See: Installation Errors
├─ After installation (validation)?
│  └─ See: Validation Failures
├─ MCP configuration?
│  └─ See: MCP Issues
└─ During build?
   └─ See: Build Problems
```

### Diagnostic Commands

```bash
# Run these to gather diagnostic info
node --version
npm --version
which claude-flow
readlink -f $(which claude-flow) 2>/dev/null
npm list -g claude-flow --depth=0
npm list claude-flow --depth=0  # In project
claude mcp list 2>/dev/null
ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js
df -h /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```

---

## Pre-Flight Issues

### System Requirements

| Issue | Detection | Cause | Solution |
|-------|-----------|-------|----------|
| **Node.js Too Old** | `node --version` shows <20.0.0 | Outdated Node.js | Install Node 20+:<br>`brew install node@20`<br>OR `nvm install 20 && nvm use 20` |
| **npm Too Old** | `npm --version` shows <9.0.0 | Outdated npm | Update npm:<br>`npm install -g npm@latest` |
| **Fork Not Found** | `ls /path/to/fork` errors | Fork not cloned or wrong path | Clone fork:<br>`cd /Users/vmks/_dev_tools && git clone [fork-url]`<br>OR verify path |
| **Build Missing** | `ls /path/to/fork/dist/src/cli/main.js` fails | Never built or build deleted | Build fork:<br>`cd /path/to/fork && npm install && npm run build:ts` |
| **Low Disk Space** | `df -h` shows <500MB | Disk full | Free space:<br>`npm cache clean --force`<br>`brew cleanup` (macOS)<br>Delete old files |
| **npm Permissions** | `npm config get prefix` owned by root | Incorrect npm setup | See [Permission Errors](#permission-errors) |

---

## Installation Errors

### Permission Errors

#### EACCES (Permission Denied)

**Error Message**:
```
npm ERR! code EACCES
npm ERR! syscall symlink
npm ERR! errno -13
npm ERR! Error: EACCES: permission denied
```

**Cause**: No write access to npm global directory

**Solutions**:

| Solution | Commands | When to Use |
|----------|----------|-------------|
| **Fix npm permissions** (Recommended) | `mkdir ~/.npm-global`<br>`npm config set prefix ~/.npm-global`<br>`echo 'export PATH=~/.npm-global/bin:$PATH' >> ~/.zshrc`<br>`source ~/.zshrc`<br>`npm link` | First try this |
| **Change npm prefix** | `npm config set prefix ~/.npm-global`<br>`export PATH=~/.npm-global/bin:$PATH`<br>`npm link` | Quick fix |
| **Use sudo** (Not Recommended) | `sudo npm link` | Last resort (causes issues later) |

**Reference**: https://docs.npmjs.com/resolving-eacces-permissions-errors

---

### Installation Conflicts

| Issue | Detection | Cause | Solution |
|-------|-----------|-------|----------|
| **Multiple Installations Conflict** | `which claude-flow` returns path but `claude-flow --version` shows wrong version | npm + link + old versions | **Cleanup**:<br>`npm unlink -g claude-flow`<br>`npm uninstall -g claude-flow`<br>`sudo rm $(npm bin -g)/claude-flow`<br>`npm cache clean --force`<br>**Then reinstall** |
| **npm install /path Fails** | `npm install /path/to/fork` errors with ENOENT | Path incorrect or doesn't exist | **Use absolute path**:<br>`cd /path/to/fork && pwd`<br>`cd project && npm install /full/absolute/path` |
| **Symlink Creation Fails** | `npm link` fails with symlink error | SIP (macOS) or permissions | **Use npm prefix workaround** (see EACCES above) |

---

## Validation Failures

### Command Issues

| Issue | Detection | Cause | Solution |
|-------|-----------|-------|----------|
| **Command Not Found** | `which claude-flow` returns empty after install | npm bin not in PATH | **Add to PATH**:<br>`echo 'export PATH="$(npm bin -g):$PATH"' >> ~/.zshrc`<br>`source ~/.zshrc`<br>**Verify**:<br>`which claude-flow` |
| **Wrong Version** | `claude-flow --version` shows wrong version (not 2.5.0-alpha.131) | npm cache, multiple installs, or PATH order | **Clear and reinstall**:<br>`npm uninstall -g claude-flow`<br>`npm cache clean --force`<br>`cd /path/to/fork && npm link`<br>**Verify**:<br>`claude-flow --version` |
| **Command Works but Help Fails** | `claude-flow --version` works but `--help` errors | Incomplete dependencies or build | **Rebuild**:<br>`cd /path/to/fork`<br>`rm -rf node_modules`<br>`npm install && npm run build:ts`<br>`npm link` |

### Version Mismatches

| Issue | Expected | Got | Cause | Solution |
|-------|----------|-----|-------|----------|
| **Global vs Project Differ** | Same version everywhere | Global: X.X.X<br>Project: Y.Y.Y | Intentional (different versions per project) | **This is normal** for Method 2.<br>To unify, install fork in all projects |
| **npx Shows Different Version in Different Dirs** | Fork version | npm version in some dirs | Project-specific installations | **This is normal**. Each project controls its version |
| **Stale Build** | 2.5.0-alpha.131 | Older version | Build not updated after code changes | **Rebuild**:<br>`cd /path/to/fork && npm run build:ts` |

---

## MCP Issues

### MCP Configuration Errors

| Issue | Error | Cause | Solution |
|-------|-------|-------|----------|
| **claude mcp Command Not Found** | `claude: command not found` | Claude Code CLI not installed | **Install Claude Code**:<br>Download from https://claude.com/code<br>OR `brew install claude-code`<br>**Skip MCP** (optional - CLI still works) |
| **MCP Add Fails** | Error adding MCP server | Invalid command or path | **Verify path**:<br>`ls /path/to/fork/dist/src/cli/main.js`<br>**Use correct command**:<br>Global: `claude mcp add claude-flow claude-flow mcp start`<br>Project: `claude mcp add claude-flow node /path/to/fork/dist/src/cli/main.js mcp start` |
| **MCP Already Configured** | Server already exists | Previous MCP setup | **Replace**:<br>`claude mcp remove claude-flow`<br>`claude mcp add claude-flow [command]` |

### MCP Runtime Issues

| Issue | Symptom | Cause | Solution |
|-------|---------|-------|----------|
| **Tools Not Available in Claude Code** | MCP tools not showing in conversations | MCP server not starting or wrong version | **Restart Claude Code**<br>**Verify MCP**:<br>`claude mcp list`<br>**Test manually**:<br>`node /path/to/fork/dist/src/cli/main.js mcp start`<br>(Should show MCP messages, Ctrl+C to exit) |
| **MCP Server Crashes** | MCP tools work then stop | Build issue or dependency missing | **Check logs** (Console.app on macOS)<br>**Rebuild fork**:<br>`npm run build:ts`<br>**Reconfigure MCP** |

---

## Build Problems

### Build Failures

| Issue | Error | Cause | Solution |
|-------|-------|-------|----------|
| **SWC Not Found** | `sh: swc: command not found` | devDependencies not installed | **Install dependencies**:<br>`cd /path/to/fork`<br>`npm install`<br>**Verify**:<br>`npm list @swc/cli` |
| **TypeScript Errors** | `error TS2307: Cannot find module` | Missing dependencies (note: SWC ignores type errors) | **Install dependencies**:<br>`npm install`<br>**Type errors don't prevent build**<br>(SWC transpiles anyway) |
| **Disk Full During Build** | `ENOSPC: no space left` | Insufficient disk space | **Free space** (need 500MB+):<br>`npm cache clean --force`<br>`rm -rf ~/Library/Caches/*`<br>`brew cleanup` |
| **Build Output Missing** | Build completes but `dist/` empty | Build silent failure | **Clean rebuild**:<br>`npm run clean`<br>`npm run build:ts`<br>**Verify each step**:<br>`ls dist/src/cli/main.js` |
| **Build Hangs** | Stuck at "Building binary..." | pkg downloading Node binaries | **Use fast build**:<br>`npm run build:ts` (skips binaries)<br>OR wait (first time takes longer) |

---

## Rollback Procedures

### When to Rollback

- Validation fails after installation
- Critical error during installation
- User requests rollback
- Want to restore previous state

### Rollback by Scenario

| Original State | After Attempt | Rollback Commands | Verification |
|----------------|--------------|-------------------|--------------|
| **Fresh (nothing)** | Failed global install | `npm unlink -g claude-flow`<br>`claude mcp remove claude-flow` | `which claude-flow` = empty |
| **Fresh (nothing)** | Failed project install | `cd project`<br>`npm uninstall claude-flow` | `npm list claude-flow` = empty |
| **npm global** | Failed fork replacement | `npm unlink -g claude-flow`<br>`npm install -g claude-flow@alpha`<br>`claude mcp add claude-flow npx claude-flow@alpha mcp start` | `claude-flow --version` = npm version |
| **Fork A linked** | Failed switch to Fork B | `npm uninstall -g claude-flow`<br>`cd /path/to/fork-a && npm link` | `readlink $(which claude-flow)` = Fork A |
| **Project install** | Failed fork replacement | `cd project`<br>`npm uninstall claude-flow`<br>`npm install claude-flow@alpha` | `npm list claude-flow` = npm version |

### Rollback Verification

After rollback, verify:

```bash
# For global rollback to nothing
which claude-flow  # Should be empty
npm list -g claude-flow  # Should be empty

# For global rollback to npm
claude-flow --version  # Should show npm version (not fork)
npm list -g claude-flow  # Should NOT show "->"

# For project rollback
npm list claude-flow  # Should show previous version or empty
```

---

## Manual Cleanup

### When Automated Rollback Fails

Use manual cleanup if:
- Automated rollback shows errors
- System in unknown state
- Multiple failed installation attempts

### Complete System Cleanup

```bash
# Step 1: Remove all global installations
npm uninstall -g claude-flow 2>/dev/null
npm unlink -g claude-flow 2>/dev/null

# Step 2: Remove orphaned symlinks
sudo rm $(npm bin -g)/claude-flow 2>/dev/null
sudo rm $(npm bin -g)/claude-flow.js 2>/dev/null

# Step 3: Remove from global node_modules
sudo rm -rf $(npm root -g)/claude-flow 2>/dev/null

# Step 4: Clear npm cache
npm cache clean --force

# Step 5: Remove MCP
claude mcp remove claude-flow 2>/dev/null

# Step 6: Verify clean state
which claude-flow  # Should be empty
npm list -g claude-flow  # Should be empty
claude mcp list | grep claude-flow  # Should be empty

echo "System cleaned!"
```

### Per-Project Cleanup

```bash
cd /path/to/project

# Step 1: Uninstall
npm uninstall claude-flow

# Step 2: Remove from package.json (check manually)
grep claude-flow package.json  # Should be empty

# Step 3: Clean node_modules
rm -rf node_modules/.bin/claude-flow
rm -rf node_modules/claude-flow

# Step 4: Clean package-lock
rm package-lock.json

# Step 5: Reinstall dependencies
npm install

# Step 6: Verify
npm list claude-flow  # Should be empty
```

### Cache Cleanup

```bash
# Clear all npm caches
npm cache clean --force

# Clear npx cache
rm -rf ~/.npm/_npx

# Clear node_modules caches
find ~/projects -name ".cache" -type d -exec rm -rf {} + 2>/dev/null

# Restart terminal
source ~/.zshrc  # or restart terminal app
```

---

## Common Error Messages

### npm Errors

| Error Code | Message Fragment | Quick Fix |
|------------|-----------------|-----------|
| **EACCES** | "permission denied" | See [Permission Errors](#permission-errors) |
| **ENOENT** | "no such file or directory" | Verify path exists:<br>`ls /path/to/fork` |
| **EEXIST** | "file already exists" | Remove existing:<br>`npm unlink -g claude-flow` |
| **ENOSPC** | "no space left on device" | Free disk space:<br>`npm cache clean --force` |
| **EPERM** | "operation not permitted" | Fix permissions (see EACCES) |

### Build Errors

| Error Message | Meaning | Fix |
|--------------|---------|-----|
| "swc: command not found" | SWC not installed | `npm install` |
| "Cannot find module" | Dependencies missing | `npm install` |
| "ENOSPC" | Disk full | Free 500MB+ space |
| Build hangs | Binary packaging slow | Use `npm run build:ts` |

### Validation Errors

| Error | Meaning | Fix |
|-------|---------|-----|
| "command not found" | PATH issue | Add npm bin to PATH |
| Version mismatch | Wrong installation active | Clear cache, reinstall |
| "Cannot find module" after install | Incomplete build/install | Rebuild and reinstall |

---

## Platform-Specific Issues

### macOS

| Issue | Cause | Solution |
|-------|-------|----------|
| **SIP Blocks Symlink** | System Integrity Protection | Use npm prefix workaround |
| **Homebrew Permissions** | Homebrew owns /opt/homebrew | `sudo chown -R $(whoami) $(npm config get prefix)` |
| **Rosetta (M1/M2)** | Running under Rosetta | Use native ARM Node.js 20+ |

### Linux

| Issue | Cause | Solution |
|-------|-------|----------|
| **Global npm Permissions** | npm installed as root | Fix permissions (see EACCES) |
| **PATH Not Persistent** | .bashrc not sourced | Add exports to `.bashrc` |

### Windows

| Issue | Status | Notes |
|-------|--------|-------|
| **npm link Behavior** | Different | npm link on Windows behaves differently |
| **Path Separators** | Incompatible | Fork paths use Unix separators |
| **Support** | Limited | Fork primarily tested on macOS/Linux |

---

## Getting Help

### Before Asking for Help

Gather this diagnostic information:

```bash
# System info
echo "=== System Info ==="
node --version
npm --version
uname -a

# Installation status
echo "=== Installation Status ==="
which claude-flow
readlink -f $(which claude-flow) 2>/dev/null || readlink $(which claude-flow) 2>/dev/null
npm list -g claude-flow --depth=0

# Build status
echo "=== Build Status ==="
ls -la /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js 2>/dev/null || echo "Build not found"

# MCP status
echo "=== MCP Status ==="
claude mcp list 2>/dev/null || echo "Claude Code not installed"

# PATH
echo "=== PATH ==="
echo $PATH | tr ':' '\n'

# Error messages
echo "=== Recent Errors ==="
# Include full error output
```

### Where to Get Help

- **This Guide**: Complete troubleshooting reference
- **Feature Docs**: FEATURE.md for architecture details
- **Agent Spec**: AGENT_SPEC.md for technical details
- **User Guide**: USER_GUIDE.md for installation steps
- **Upstream Issues**: https://github.com/ruvnet/claude-flow/issues
- **Upstream Discussions**: https://github.com/ruvnet/claude-flow/discussions

---

## Diagnostic Tools

### Quick Health Check

```bash
#!/bin/bash
# Save as: check-install.sh

echo "Claude-Flow Fork Installation Health Check"
echo "==========================================="

# Node.js
node_version=$(node --version | sed 's/v//')
if [ "$(echo "$node_version >= 20.0.0" | bc 2>/dev/null)" = "1" ]; then
  echo "✅ Node.js: $node_version"
else
  echo "❌ Node.js: $node_version (need >= 20.0.0)"
fi

# npm
npm_version=$(npm --version)
if [ "$(echo "$npm_version >= 9.0.0" | bc 2>/dev/null)" = "1" ]; then
  echo "✅ npm: $npm_version"
else
  echo "❌ npm: $npm_version (need >= 9.0.0)"
fi

# Fork
if [ -d "/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow" ]; then
  echo "✅ Fork directory exists"
else
  echo "❌ Fork directory not found"
fi

# Build
if [ -f "/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js" ]; then
  echo "✅ Build exists"
else
  echo "❌ Build not found"
fi

# Command
if which claude-flow >/dev/null 2>&1; then
  version=$(claude-flow --version 2>/dev/null)
  echo "✅ Command available: $version"
else
  echo "⚠️  Command not found (may be project-only install)"
fi

# MCP
if claude mcp list 2>/dev/null | grep -q claude-flow; then
  echo "✅ MCP configured"
else
  echo "⚠️  MCP not configured (optional)"
fi

echo "==========================================="
```

### Installation Type Detector

```bash
#!/bin/bash
# Detect which installation type is active

if [ -n "$(which claude-flow 2>/dev/null)" ]; then
  link_target=$(readlink -f $(which claude-flow) 2>/dev/null || readlink $(which claude-flow) 2>/dev/null)

  if echo "$link_target" | grep -q "vladks"; then
    echo "Type: Global (vladks fork)"
  elif [ -n "$link_target" ]; then
    echo "Type: Global (different fork): $link_target"
  else
    echo "Type: Global (npm or binary)"
  fi
else
  echo "Type: No global installation"
fi

if [ -f "package.json" ] && npm list claude-flow 2>/dev/null | grep -q claude-flow; then
  echo "Type: Project installation in $(pwd)"
fi

if claude mcp list 2>/dev/null | grep -q claude-flow; then
  echo "Type: MCP configured"
fi
```

---

## Known Issues

| Issue | Impact | Workaround | Status |
|-------|--------|------------|--------|
| Fork 8 versions behind upstream | Missing upstream features | Pull and rebuild when upstream updates | Ongoing |
| Absolute fork path | Breaks if fork moves | Update install with new path | By design |
| Windows compatibility | npm link behaves differently | Use WSL or VM | Won't fix |
| Multiple npm prefixes | Confusing PATH | Use single prefix | User error |

---

**Version**: 1.0.0
**Last Updated**: 2025-10-08
**Status**: Production Ready
