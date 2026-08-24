# Investigation 04: Profile System Design

## 🎯 Goal
Design and implement a profile system that allows quick switching between different agent/command configurations - enabling/disabling features based on project context.

## 📊 Status
✅ **COMPLETE** - Merged into Investigation 07

**See**: `../07-mcp-context-mystery/` for all deliverables
**Production Spec**: `../../../vladks/features/02-mcp-profile-system/`

## 🔍 Investigation Questions

### Primary Questions
1. **How are agents currently loaded?**
   - Where are agent definitions read from?
   - When are they loaded (startup, on-demand)?
   - Can loading be controlled?

2. **How are commands currently registered?**
   - Where are slash commands defined?
   - How to enable/disable specific commands?
   - Can this be controlled per-profile?

3. **What should a profile contain?**
   - List of enabled agents?
   - List of enabled commands?
   - MCP server configuration?
   - Feature flags?

4. **How to implement profile switching?**
   - CLI command? (`claude-flow profile use minimal`)
   - Environment variable? (`CLAUDE_FLOW_PROFILE=minimal`)
   - Config file? (`.claude-flow-profile`)
   - Combination of all?

## 📋 Investigation Plan

### Phase 1: Current Loading Mechanism
- [ ] Read agent loading code
- [ ] Read command registration code
- [ ] Understand when/how they're loaded
- [ ] Document extension points

### Phase 2: Profile Schema Design
- [ ] Design JSON profile structure
- [ ] Define profile types (minimal, development, full)
- [ ] Include agent enable/disable
- [ ] Include command enable/disable
- [ ] Include MCP server config

### Phase 3: Implementation Strategy
- [ ] Design profile loader
- [ ] Design profile switcher
- [ ] Plan integration with build
- [ ] Plan runtime profile changes
- [ ] Design profile validation

### Phase 4: Profile Creation
- [ ] Create `minimal` profile
- [ ] Create `development` profile
- [ ] Create `full` profile
- [ ] Create custom vladks profiles
- [ ] Document profile usage

### Phase 5: Testing & Validation
- [ ] Test profile switching
- [ ] Verify agents load correctly
- [ ] Verify commands available/disabled
- [ ] Test MCP server configuration
- [ ] Measure context reduction

## 📁 Investigation Files

- `README.md` - This file
- `notes.md` - Research findings
- `profile-schema.md` - JSON structure design
- `implementation-strategy.md` - How to implement
- `profile-examples.md` - Sample profiles

## 🎯 End Goal

### Create: Profile System Implementation

**Location**: `vladks/features/profile-system/`
**Files**:
- `profile-loader.js` - Loads and applies profiles
- `profile-switcher.js` - CLI for switching profiles
- `profiles/` - Predefined profiles
  - `minimal.json`
  - `development.json`
  - `full.json`
  - `api-free.json`

### Usage Example
```bash
# List available profiles
claude-flow profile list

# Switch to minimal profile
claude-flow profile use minimal

# Show current profile
claude-flow profile current

# Create custom profile
claude-flow profile create my-profile --based-on minimal

# Edit profile
claude-flow profile edit my-profile
```

## 🌟 Profile Types

### minimal
**Purpose**: Absolute minimum for basic usage
**Includes**:
- Core agents: coder, tester, reviewer (3 agents)
- Basic commands: help, version, init
- No MCP servers
- No API dependencies

**Context Cost**: ~500 tokens (vs 2.8k current)

### development
**Purpose**: Local development, no cloud
**Includes**:
- Development agents: coder, tester, reviewer, planner, researcher (5 agents)
- Development commands: all SPARC commands, git helpers
- Local MCP servers only
- No API dependencies

**Context Cost**: ~1k tokens

### full
**Purpose**: Everything enabled (testing/exploration)
**Includes**:
- All 74 agents
- All 38 commands
- All MCP servers
- API features enabled

**Context Cost**: ~3k tokens (current state)

### api-free
**Purpose**: Works completely without any API
**Includes**:
- Local agents only
- No cloud features
- No Flow Nexus
- No neural features requiring API

**Context Cost**: ~800 tokens

### vladks-custom
**Purpose**: vladks-specific workflow
**Includes**:
- Custom vladks agents
- Fork-specific commands
- Upstream sync tools
- Build automation tools

**Context Cost**: ~600 tokens

## 📝 Profile Schema (Draft)

```json
{
  "name": "minimal",
  "description": "Minimal configuration for basic usage",
  "version": "1.0.0",
  "agents": {
    "enabled": [
      "coder",
      "tester",
      "reviewer"
    ],
    "disabled": ["*"]
  },
  "commands": {
    "enabled": [
      "/help",
      "/version",
      "/init"
    ],
    "disabled": [
      "/audit-flow:*",
      "/flow-nexus:*",
      "/trinity:*"
    ]
  },
  "mcpServers": {
    "enabled": [],
    "disabled": ["*"]
  },
  "features": {
    "api": false,
    "cloud": false,
    "neural": false,
    "consensus": false
  },
  "settings": {
    "contextOptimization": true,
    "lazyLoading": true
  }
}
```

## 💡 Implementation Ideas

### Approach 1: Environment Variable
```bash
export CLAUDE_FLOW_PROFILE=minimal
claude code "task here"
```

**Pros**: Simple, no code changes
**Cons**: Must remember to set, not persistent

### Approach 2: Config File
```bash
# .claude-flow-profile in project root
{
  "activeProfile": "minimal"
}
```

**Pros**: Persistent, per-project
**Cons**: Needs loader implementation

### Approach 3: CLI Command
```bash
claude-flow profile use minimal
# Writes to .claude-flow-profile
```

**Pros**: User-friendly, explicit
**Cons**: Needs CLI implementation

**Recommended**: Combination of 2 + 3

## ⚠️ Technical Challenges

### Challenge 1: Agent Loading
**Problem**: Agents currently loaded at startup
**Solution**: Implement lazy loading + profile filtering

### Challenge 2: Command Registration
**Problem**: Commands registered globally
**Solution**: Filter based on profile before registration

### Challenge 3: MCP Server Config
**Problem**: MCP servers configured in .claude/settings.json
**Solution**: Generate settings.json from profile

### Challenge 4: Runtime Switching
**Problem**: Changing profile mid-session
**Solution**: Restart required, or hot-reload mechanism

## ✅ Success Criteria

- [ ] Can define profiles in JSON
- [ ] Can switch between profiles
- [ ] Agents load based on profile
- [ ] Commands available based on profile
- [ ] MCP servers configured by profile
- [ ] Context usage reduced in minimal profile
- [ ] Profile persists across sessions
- [ ] Easy to create custom profiles

---

**Investigation Owner**: vladks
**Start Date**: 2025-10-08
**Target Completion**: TBD
**Priority**: Medium-High
