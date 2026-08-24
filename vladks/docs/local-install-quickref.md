# Local Fork Installation - Quick Reference

## 🎯 Quick Commands

### Installation

```bash
# Global installation (Method 1)
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
claude-flow --version

# Project installation (Method 2)
cd /path/to/project
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npx claude-flow --version

# Build (if needed)
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm run build:ts
```

### Verification

```bash
# Global
which claude-flow
claude-flow --version  # Should be: 2.5.0-alpha.131
npm list -g claude-flow

# Project
npm list claude-flow
npx claude-flow --version  # Should be: 2.5.0-alpha.131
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

---

## 📋 Prerequisites

```bash
# Check requirements
node --version      # Need: >= 20.0.0
npm --version       # Need: >= 9.0.0
df -h              # Need: >= 500MB free
```

---

## 🔧 Build Commands

```bash
# Full build (slow, includes binaries)
npm run build

# Fast build (recommended)
npm run build:ts

# Clean build
npm run clean && npm run build:ts

# Check build
ls dist/src/cli/main.js
```

---

## 🔍 Detection Commands

```bash
# Check global installation
npm list -g claude-flow --depth=0

# Check command location
which claude-flow

# Check what command points to
readlink -f $(which claude-flow)

# Check project installation
npm list claude-flow

# Check MCP
claude mcp list | grep claude-flow
```

---

## 🌍 Global Installation

### Fresh Install
```bash
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
```

### Replace npm Global
```bash
npm uninstall -g claude-flow
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
```

### Switch from Different Fork
```bash
npm uninstall -g claude-flow
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm link
```

### Verify
```bash
which claude-flow
claude-flow --version
npm list -g claude-flow
```

### Rollback
```bash
npm unlink -g claude-flow
npm install -g claude-flow@alpha  # Restore npm
```

---

## 📦 Project Installation

### Fresh Install
```bash
cd /path/to/project
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```

### Replace Existing
```bash
cd /path/to/project
npm uninstall claude-flow
npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```

### Verify
```bash
npm list claude-flow
npx claude-flow --version
```

### Rollback
```bash
npm uninstall claude-flow
npm install claude-flow@alpha  # Restore npm
```

---

## 🔌 MCP Configuration

### Add MCP (Global Installation)
```bash
claude mcp add claude-flow claude-flow mcp start
```

### Add MCP (Project Installation)
```bash
claude mcp add claude-flow node /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/src/cli/main.js mcp start
```

### Update MCP
```bash
claude mcp remove claude-flow
claude mcp add claude-flow [command]
```

### Verify MCP
```bash
claude mcp list
claude mcp get claude-flow
```

### Remove MCP
```bash
claude mcp remove claude-flow
```

---

## ✅ Validation Checks

### Global Installation
```bash
# 1. Command exists
which claude-flow

# 2. Correct version
claude-flow --version  # 2.5.0-alpha.131

# 3. Works
claude-flow --help

# 4. Listed
npm list -g claude-flow

# 5. MCP
claude mcp list | grep claude-flow
```

### Project Installation
```bash
# 1. Listed
npm list claude-flow

# 2. Correct version
npx claude-flow --version  # 2.5.0-alpha.131

# 3. Works
npx claude-flow --help

# 4. Bin exists
ls node_modules/.bin/claude-flow

# 5. MCP
claude mcp list | grep claude-flow
```

---

## 🚨 Common Issues

### Command Not Found
```bash
# Add npm bin to PATH
echo 'export PATH="$(npm bin -g):$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### Wrong Version
```bash
# Clear and reinstall
npm uninstall -g claude-flow
npm cache clean --force
cd /path/to/fork && npm link
```

### Permission Denied (EACCES)
```bash
# Fix npm permissions
mkdir ~/.npm-global
npm config set prefix ~/.npm-global
echo 'export PATH=~/.npm-global/bin:$PATH' >> ~/.zshrc
source ~/.zshrc
npm link
```

### Build Missing
```bash
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
npm install
npm run build:ts
```

### MCP Not Working
```bash
# Restart Claude Code
# Remove and re-add MCP
claude mcp remove claude-flow
claude mcp add claude-flow [command]
```

---

## 🔄 Update Fork

### After Code Changes
```bash
# Navigate to fork
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow

# Pull changes (if from git)
git pull origin main

# Rebuild
npm run build:ts

# For global: No action needed (automatically uses new build)
# For project: Reinstall in each project
cd /path/to/project
npm install /path/to/fork --force
```

---

## 🧹 Cleanup

### Remove Global
```bash
npm unlink -g claude-flow
npm cache clean --force
claude mcp remove claude-flow
```

### Remove Project
```bash
cd /path/to/project
npm uninstall claude-flow
```

### Complete Cleanup
```bash
# Remove all installations
npm uninstall -g claude-flow
npm unlink -g claude-flow
sudo rm $(npm bin -g)/claude-flow 2>/dev/null
npm cache clean --force
claude mcp remove claude-flow

# Verify clean
which claude-flow  # Should be empty
npm list -g claude-flow  # Should be empty
```

---

## 📊 Scenarios

### Scenario A: No Installation
**Action**: Install global or project
```bash
cd /path/to/fork && npm link  # Global
# OR
cd /path/to/project && npm install /path/to/fork  # Project
```

### Scenario B: npm Global Exists
**Action**: Replace or coexist
```bash
npm uninstall -g claude-flow && cd /path/to/fork && npm link  # Replace
# OR
cd /path/to/project && npm install /path/to/fork  # Coexist
```

### Scenario C: Different Fork Linked
**Action**: Switch to vladks fork
```bash
npm uninstall -g claude-flow
cd /path/to/vladks/fork && npm link
```

### Scenario D: Project Install Exists
**Action**: Replace with fork
```bash
cd /path/to/project
npm uninstall claude-flow
npm install /path/to/fork
```

### Scenario E: Multiple Projects
**Action**: Install per-project
```bash
# Don't use global npm link
# Install in each project separately
cd /path/to/projectA && npm install /path/to/fork
cd /path/to/projectB && npm install /path/to/fork
```

---

## 🛠️ Troubleshooting

### Diagnostic Commands
```bash
# System info
node --version
npm --version

# Installation status
which claude-flow
readlink -f $(which claude-flow)
npm list -g claude-flow

# Build status
ls /path/to/fork/dist/src/cli/main.js

# MCP status
claude mcp list

# PATH
echo $PATH | tr ':' '\n'
```

### Quick Fixes
```bash
# Clear cache
npm cache clean --force

# Fix permissions
mkdir ~/.npm-global
npm config set prefix ~/.npm-global
echo 'export PATH=~/.npm-global/bin:$PATH' >> ~/.zshrc
source ~/.zshrc

# Rebuild
cd /path/to/fork
npm run clean && npm run build:ts

# Reinstall
npm unlink -g claude-flow && npm link
```

---

## 📁 Paths

### Fork Location
```
/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow
```

### Build Output
```
/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist/
/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/dist-cjs/
```

### npm Global (Homebrew)
```
/opt/homebrew/lib/node_modules/claude-flow
/opt/homebrew/bin/claude-flow
```

### npm Global (User)
```
~/.npm-global/lib/node_modules/claude-flow
~/.npm-global/bin/claude-flow
```

---

## 📚 Documentation

- **Full Installation Guide**: `vladks/docs/installing-local-build.md`
- **Troubleshooting**: `vladks/docs/troubleshooting-local-install.md`
- **This Quick Ref**: `vladks/docs/local-install-quickref.md`

---

## 🚀 Helper Scripts

```bash
# Quick install
bash /path/to/fork/vladks/scripts/quick-install.sh

# Uninstall
bash /path/to/fork/vladks/scripts/uninstall-local.sh
```

---

## 📝 Version Info

**Fork Version**: 2.5.0-alpha.131
**npm Version**: 2.5.0-alpha.139 (upstream)
**Difference**: Fork is 8 versions behind upstream

---

## ⚡ One-Liners

```bash
# Quick global install
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow && npm link && claude-flow --version

# Quick project install
cd /path/to/project && npm install /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow && npx claude-flow --version

# Quick uninstall global
npm unlink -g claude-flow && claude mcp remove claude-flow

# Quick uninstall project
npm uninstall claude-flow

# Quick build
cd /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow && npm run build:ts

# Quick MCP setup (global)
claude mcp add claude-flow claude-flow mcp start

# Quick verification
which claude-flow && claude-flow --version && claude mcp list | grep claude-flow
```

---

**Last Updated**: 2025-10-08
**Version**: 1.0.0
**Status**: Production ready
