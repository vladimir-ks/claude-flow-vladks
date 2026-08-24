# Investigation 06: Enhanced Statusline - Research Plan

**Status**: 🟢 Partially Complete - Integration Done, Distribution Pending
**Created**: 2025-10-08
**Investigation Owner**: vladks
**Priority**: Medium (Enhancement)

---

## Executive Summary

**Goal**: Create a universal enhanced statusline that combines existing rich features with Claude Flow swarm metrics - distributable to the broader Claude Code community.

**Current Status**: ✅ Phase 1 Complete (Integration)
- Claude Flow metrics integrated into `/Users/vmks/.claude/statusline.sh`
- Shows 5 lines when `.claude-flow/` detected, 4 lines otherwise
- Graceful degradation working

**Remaining Work**: Phases 2-3 (Universal Design & Distribution)

**End Deliverable**: `vladks/features/enhanced-statusline/` with universal installer

---

## Completed Work (Phase 1)

### ✅ What's Already Done

1. **Analysis Complete**:
   - Current statusline analyzed (357 lines, 4 metrics lines)
   - Claude Flow statusline analyzed (176 lines, swarm metrics)
   - Integration approach designed

2. **Integration Implemented**:
   - Line 4 added for Claude Flow metrics
   - Conditional display (only when `.claude-flow/` exists)
   - Graceful degradation (missing files handled)
   - Color coding matches existing patterns

3. **Testing Validated**:
   - Works in claude-flow projects (shows 5 lines)
   - Works in non-claude-flow projects (shows 4 lines)
   - Handles missing metric files gracefully
   - Performance acceptable

### ✅ Current Feature Set

**Line 1**: Core Info
- Directory, git branch, model, version, output style

**Line 2**: Context & Session
- Context remaining (%) with progress bar
- Time until reset with progress bar

**Line 3**: Cost & Usage
- Cost, burn rate, tokens, tokens/min

**Line 4**: Claude Flow Metrics (NEW) ⭐
- Only when `.claude-flow/` exists
- Shows: topology, agents, memory%, CPU%, success%, tasks, streak, hooks

**Line 5**: Last Prompt
- Last user message, time ago

---

## Remaining Research Questions

### 1. Universal Configuration
**Questions**:
- How to let users choose which metrics to show?
- How to configure color schemes?
- How to handle different terminal widths?
- What about non-Claude-Flow tool integrations?
- How to make this extensible?

**Research Methodology**:
- [ ] Design configuration file schema
- [ ] Plan metric enable/disable system
- [ ] Research terminal width detection
- [ ] Design plugin architecture
- [ ] Test across different terminals

**Expected Findings**:
- Configuration file format
- Metric selection system
- Terminal width handling
- Plugin architecture design
- Compatibility matrix

---

### 2. Installation & Distribution
**Questions**:
- How to install on different systems?
- How to handle existing statuslines?
- How to make installation idempotent?
- What about uninstallation?
- How to update?

**Research Methodology**:
- [ ] Design installation script
- [ ] Plan backup/restore mechanism
- [ ] Create detection system
- [ ] Design uninstaller
- [ ] Plan update mechanism

**Expected Findings**:
- Installation script
- Backup/restore procedures
- Detection logic
- Uninstall process
- Update strategy

---

### 3. Community Distribution
**Questions**:
- Where to publish?
- How to document?
- What examples to show?
- How to gather feedback?
- How to maintain?

**Research Methodology**:
- [ ] Research distribution channels
- [ ] Create demo materials
- [ ] Write comprehensive docs
- [ ] Plan community engagement
- [ ] Design maintenance workflow

**Expected Findings**:
- Distribution strategy
- Demo video/screenshots
- Complete documentation
- Feedback mechanisms
- Maintenance plan

---

## Research Phases

### Phase 2: Universal Design (4-6 hours)
**Objective**: Make statusline configurable and distributable

**Tasks**:
1. Design configuration system
   ```json
   // .enhanced-statusline.json
   {
     "version": "1.0.0",
     "lines": {
       "core_info": { "enabled": true, "position": 1 },
       "context_session": { "enabled": true, "position": 2 },
       "cost_usage": { "enabled": true, "position": 3 },
       "claude_flow": { "enabled": "auto", "position": 4 },
       "last_prompt": { "enabled": true, "position": 5 }
     },
     "colors": {
       "scheme": "default",  // default|solarized|gruvbox
       "custom": {}
     },
     "terminal": {
       "width": "auto",  // auto|80|120|160
       "truncation": "smart"  // smart|ellipsis|none
     },
     "integrations": {
       "claude_flow": {
         "enabled": "auto",  // auto|always|never
         "metrics": ["topology", "agents", "memory", "cpu", "success"]
       }
     }
   }
   ```

2. Create metric selection system
   ```bash
   # Enable/disable specific metrics
   enhanced-statusline config set lines.cost_usage.enabled false

   # Change metric order
   enhanced-statusline config set lines.claude_flow.position 2

   # Configure colors
   enhanced-statusline config set colors.scheme gruvbox
   ```

3. Handle terminal width
   ```bash
   # Detect terminal width
   TERM_WIDTH=$(tput cols)

   # Adjust display based on width
   if [ $TERM_WIDTH -lt 100 ]; then
     # Compact mode
   elif [ $TERM_WIDTH -lt 140 ]; then
     # Normal mode
   else
     # Full mode with all metrics
   fi
   ```

4. Design plugin architecture
   ```bash
   # Plugin structure
   ~/.enhanced-statusline/plugins/
   ├── claude-flow.sh        # Claude Flow integration
   ├── custom-tool.sh        # User's custom tool
   └── plugin-template.sh    # Template for new plugins

   # Plugin API
   # Each plugin provides:
   # - detect() - Returns true if plugin should activate
   # - render() - Returns line content
   # - config() - Plugin configuration
   ```

5. Test across terminals
   - macOS Terminal
   - iTerm2
   - VS Code integrated terminal
   - Linux terminals
   - Different width scenarios

**Deliverables**:
- `configuration-system-design.md` - Config file spec
- `metric-selection-system.md` - Enable/disable logic
- `terminal-width-handling.md` - Responsive design
- `plugin-architecture.md` - Extensibility system
- `terminal-compatibility-matrix.md` - Testing results

---

### Phase 3: Installation Engineering (3-4 hours)
**Objective**: Create robust installation and update system

**Tasks**:
1. Design installer script
   ```bash
   # install-enhanced-statusline.sh

   # 1. Detect existing statusline
   if [ -f ~/.claude/statusline.sh ]; then
     echo "Existing statusline detected"
     read -p "Backup and replace? [y/n]: " choice
   fi

   # 2. Backup existing
   if [ "$choice" = "y" ]; then
     cp ~/.claude/statusline.sh ~/.claude/statusline.sh.backup.$(date +%Y%m%d-%H%M%S)
   fi

   # 3. Install enhanced version
   cp enhanced-statusline.sh ~/.claude/statusline.sh

   # 4. Install configuration
   cp .enhanced-statusline.json ~/.enhanced-statusline.json

   # 5. Verify installation
   source ~/.claude/statusline.sh
   echo "✅ Installation complete"
   ```

2. Create backup/restore
   ```bash
   # Backup current statusline
   enhanced-statusline backup

   # List backups
   enhanced-statusline backup list

   # Restore from backup
   enhanced-statusline restore 20251008-143022

   # Restore to original
   enhanced-statusline restore original
   ```

3. Design uninstaller
   ```bash
   # uninstall-enhanced-statusline.sh

   # 1. Confirm uninstallation
   echo "This will remove enhanced statusline and restore original"
   read -p "Continue? [y/n]: " choice

   # 2. Restore backup
   if [ -f ~/.claude/statusline.sh.original ]; then
     cp ~/.claude/statusline.sh.original ~/.claude/statusline.sh
   fi

   # 3. Remove config
   rm -f ~/.enhanced-statusline.json

   # 4. Clean up
   rm -rf ~/.enhanced-statusline/

   echo "✅ Uninstalled successfully"
   ```

4. Plan update mechanism
   ```bash
   # Check for updates
   enhanced-statusline update check

   # Install update
   enhanced-statusline update install

   # Update preserves configuration
   ```

5. Test installation scenarios
   - Fresh install (no existing statusline)
   - Upgrade (existing statusline)
   - Reinstall (corrupted installation)
   - Uninstall and restore
   - Update from v1 to v2

**Deliverables**:
- `install-enhanced-statusline.sh` - Installer script
- `installation-guide.md` - Installation documentation
- `backup-restore-system.md` - Backup procedures
- `uninstall-script.sh` - Uninstaller
- `update-mechanism.md` - Update strategy

---

### Phase 4: Documentation & Examples (3-4 hours)
**Objective**: Create comprehensive, user-friendly documentation

**Tasks**:
1. Write quick start guide
   ```markdown
   # Enhanced Statusline - Quick Start

   ## Installation (3 commands)

   \`\`\`bash
   # 1. Download
   curl -O https://raw.githubusercontent.com/vladimir-ks/enhanced-statusline/main/install.sh

   # 2. Run installer
   bash install.sh

   # 3. Restart Claude Code
   # Done! Your statusline is now enhanced
   \`\`\`

   ## Features

   - 📊 Context tracking with visual progress
   - 💰 Cost monitoring with burn rate
   - ⚡ Claude Flow swarm metrics (auto-detected)
   - 🎨 Customizable colors and layout
   - 🔌 Plugin system for custom tools

   ## Screenshots

   [Include before/after screenshots]
   ```

2. Create configuration guide
   ```markdown
   # Configuration Guide

   ## Basic Configuration

   Edit `~/.enhanced-statusline.json`:
   \`\`\`json
   {
     "lines": {
       "cost_usage": { "enabled": false }  // Disable cost tracking
     }
   }
   \`\`\`

   ## Color Schemes

   Built-in schemes:
   - `default` - Original colors
   - `solarized` - Solarized Dark
   - `gruvbox` - Gruvbox theme

   ## Advanced Customization

   [Detailed customization options]
   ```

3. Write plugin development guide
   ```markdown
   # Creating Plugins

   ## Plugin Template

   \`\`\`bash
   # ~/.enhanced-statusline/plugins/my-tool.sh

   # Detect if plugin should activate
   my_tool_detect() {
     [ -d "$CWD/.my-tool" ]
   }

   # Render plugin line
   my_tool_render() {
     local status=$(cat "$CWD/.my-tool/status.json" | jq -r '.status')
     echo "🔧 My Tool: $status"
   }
   \`\`\`

   ## Plugin API

   [Complete API documentation]
   ```

4. Create demo materials
   - Before/after screenshots
   - Short demo video (optional)
   - GIF animations of features
   - Example configurations

5. Write troubleshooting guide
   ```markdown
   # Troubleshooting

   ## Statusline not showing
   - Check if statusline.sh is executable
   - Verify `~/.claude/settings.json` has statusline command

   ## Claude Flow metrics not appearing
   - Verify `.claude-flow/` directory exists
   - Check metric files are being generated
   - Run `enhanced-statusline debug`

   ## Colors not working
   - Check terminal supports colors
   - Try different color scheme
   - Verify TERM environment variable
   ```

**Deliverables**:
- `QUICK_START.md` - Getting started guide
- `CONFIGURATION.md` - Complete configuration reference
- `PLUGIN_DEVELOPMENT.md` - Plugin creation guide
- `TROUBLESHOOTING.md` - Common issues and solutions
- `demo/` - Screenshots, GIFs, videos

---

### Phase 5: Community Distribution (2-3 hours)
**Objective**: Publish and promote to Claude Code community

**Tasks**:
1. Prepare repository
   ```
   enhanced-statusline/
   ├── README.md               # Main documentation
   ├── install.sh              # Installer
   ├── uninstall.sh            # Uninstaller
   ├── enhanced-statusline.sh  # Main script
   ├── .enhanced-statusline.json.template  # Config template
   ├── plugins/
   │   ├── claude-flow.sh
   │   └── plugin-template.sh
   ├── docs/
   │   ├── QUICK_START.md
   │   ├── CONFIGURATION.md
   │   ├── PLUGIN_DEVELOPMENT.md
   │   └── TROUBLESHOOTING.md
   ├── demo/
   │   ├── screenshots/
   │   └── demo.gif
   └── LICENSE
   ```

2. Write compelling README
   ```markdown
   # Enhanced Statusline for Claude Code

   > A powerful, customizable statusline with swarm orchestration metrics

   [Demo GIF]

   ## ✨ Features

   - 📊 **Context Awareness** - Never hit limits unexpectedly
   - 💰 **Cost Tracking** - Monitor API costs in real-time
   - ⚡ **Swarm Metrics** - Claude Flow integration (auto-detected)
   - 🎨 **Customizable** - Colors, layout, metrics selection
   - 🔌 **Extensible** - Plugin system for custom tools

   ## 🚀 Quick Install

   [Installation commands]

   ## 📸 Screenshots

   [Before/After comparison]

   ## 🤝 Contributing

   [How to contribute]
   ```

3. Create distribution channels
   - GitHub repository (vladimir-ks/enhanced-statusline)
   - Submit to awesome-claude-code
   - Post on Claude Discord/community
   - Share on Reddit/HN (if appropriate)
   - Blog post/tutorial

4. Plan community engagement
   - Monitor GitHub issues
   - Respond to feedback
   - Accept pull requests
   - Update documentation
   - Release new versions

5. Design maintenance workflow
   - Version numbering (semver)
   - Changelog maintenance
   - Issue triage process
   - Pull request review
   - Release checklist

**Deliverables**:
- GitHub repository setup
- Compelling README
- Distribution strategy
- Community engagement plan
- Maintenance workflow

---

## Final Deliverables Structure

Create in `vladks/features/enhanced-statusline/`:

### 1. FEATURE.md (Target: ~400 lines)
**Contents**:
- Feature overview
- Integration with Claude Flow
- Universal design principles
- Plugin architecture
- Success criteria

---

### 2. USER_GUIDE.md (Target: ~600 lines)
**Contents**:
- Installation (all scenarios)
- Configuration options
- Customization examples
- Plugin development
- Troubleshooting

---

### 3. Core Files

**Installation**:
- `install.sh` - Installer script
- `uninstall.sh` - Uninstaller
- `enhanced-statusline.sh` - Main statusline script
- `.enhanced-statusline.json.template` - Config template

**Plugins**:
- `plugins/claude-flow.sh` - Claude Flow integration
- `plugins/plugin-template.sh` - Template for new plugins

**Documentation**:
- `README.md` - Main documentation
- `QUICK_START.md` - Getting started
- `CONFIGURATION.md` - Config reference
- `PLUGIN_DEVELOPMENT.md` - Plugin guide
- `TROUBLESHOOTING.md` - Common issues

**Demo**:
- `demo/screenshots/` - Before/after images
- `demo/demo.gif` - Feature demonstration

---

## Success Criteria

### Phase 2 Complete When:
- [ ] Configuration system designed
- [ ] Metric selection working
- [ ] Terminal width handled
- [ ] Plugin architecture implemented
- [ ] Cross-terminal tested

### Phase 3 Complete When:
- [ ] Installer working
- [ ] Backup/restore functional
- [ ] Uninstaller tested
- [ ] Update mechanism planned
- [ ] All scenarios validated

### Phase 4 Complete When:
- [ ] Quick start guide written
- [ ] Configuration documented
- [ ] Plugin guide complete
- [ ] Demo materials created
- [ ] Troubleshooting guide done

### Phase 5 Complete When:
- [ ] Repository published
- [ ] README compelling
- [ ] Community notified
- [ ] Feedback mechanism in place
- [ ] Maintenance workflow active

### Production Ready When:
- [ ] All phases complete
- [ ] Testing validated
- [ ] Documentation polished
- [ ] Moved to `vladks/features/enhanced-statusline/`
- [ ] Published to community

---

## Timeline Estimate

**Phase 1**: ✅ Complete (4 hours spent)
- Analysis and integration done

**Phase 2**: 4-6 hours (Universal Design)
- Configuration system
- Metric selection
- Plugin architecture

**Phase 3**: 3-4 hours (Installation)
- Installer/uninstaller
- Backup/restore
- Update mechanism

**Phase 4**: 3-4 hours (Documentation)
- Guides and examples
- Demo materials
- Troubleshooting

**Phase 5**: 2-3 hours (Distribution)
- Repository setup
- Community engagement
- Maintenance plan

**Total Remaining**: 12-17 hours (1.5-2 full work days)
**Total Project**: 16-21 hours (Phase 1 + remaining)

---

## Dependencies

**Investigation 04 (Profile System)**: ⚠️ Related
- Statusline could show active profile
- Profile affects which metrics shown

**Claude Flow Codebase**: Required
- Must understand metric file formats
- Need to handle version changes
- Graceful degradation critical

---

## Risk Mitigation

### Risk 1: Breaking User's Statusline
**Mitigation**:
- Always backup existing statusline
- Idempotent installation
- Easy uninstall/restore
- Thorough testing

### Risk 2: Plugin Compatibility
**Mitigation**:
- Clear plugin API
- Version checking
- Graceful degradation
- Template and examples

### Risk 3: Terminal Compatibility
**Mitigation**:
- Test across terminals
- Handle width gracefully
- Color scheme fallbacks
- ANSI compatibility

### Risk 4: Maintenance Burden
**Mitigation**:
- Clear documentation
- Automated testing
- Community contributions
- Simple architecture

---

## Current Status Summary

**Completed** (Phase 1):
- ✅ Analysis
- ✅ Integration
- ✅ Basic testing

**In Progress**:
- 🟡 Configuration system (design phase)
- 🟡 Documentation (partial)

**Pending**:
- ⏳ Installation system
- ⏳ Plugin architecture
- ⏳ Community distribution

**Next Immediate Step**: Begin Phase 2 (Universal Design)

---

**Investigation Owner**: vladks
**Created**: 2025-10-08
**Status**: 🟢 Phase 1 Complete, Ready for Phase 2
**Estimated Remaining**: 12-17 hours of focused work
**Priority**: Medium (Enhancement, not critical path)
