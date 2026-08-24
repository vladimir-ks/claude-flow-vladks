# Agent Overlay System - Implementation Summary

## 📋 Overview

The Agent Overlay System provides flexible per-project agent customization for claude-flow without modifying the core repository. Users can add custom agents, override existing agents, disable specific agents, and create project profiles—all while maintaining upstream compatibility.

## 🎯 Design Goals Achieved

✅ **Zero Core Modifications**: All customizations external to `.claude/agents/`
✅ **Upstream Compatible**: Git pull works without conflicts
✅ **Per-Project Flexibility**: Different profiles for different projects
✅ **Team Collaboration**: Commit profiles, keep personal agents private
✅ **Gradual Adoption**: Start simple, add complexity as needed
✅ **Backwards Compatible**: Works with existing agent system

## 📁 Deliverables

### 1. Core Documentation

| File | Description |
|------|-------------|
| [`docs/AGENT-OVERLAY-SYSTEM.md`](./AGENT-OVERLAY-SYSTEM.md) | Complete specification with architecture, implementation details, testing strategy, and best practices |
| [`docs/AGENT-OVERLAY-QUICKSTART.md`](./AGENT-OVERLAY-QUICKSTART.md) | Quick-start guide with copy-paste commands and common use cases |
| [`docs/AGENT-OVERLAY-SUMMARY.md`](./AGENT-OVERLAY-SUMMARY.md) | This summary document |

### 2. Visual Documentation

| File | Description |
|------|-------------|
| [`docs/diagrams/agent-overlay-architecture.mmd`](./diagrams/agent-overlay-architecture.mmd) | Mermaid diagrams showing architecture, loading flow, and implementation timeline |

### 3. Templates

| File | Description |
|------|-------------|
| [`docs/templates/profile-template.json`](./templates/profile-template.json) | Base template for creating new profiles |
| [`docs/templates/custom-agent-template.md`](./templates/custom-agent-template.md) | Template for creating custom agents |

### 4. Ready-to-Use Examples

| File | Use Case |
|------|----------|
| [`docs/examples/profile-minimal.json`](./examples/profile-minimal.json) | Minimal agent set (4 agents) |
| [`docs/examples/profile-frontend-react.json`](./examples/profile-frontend-react.json) | React/TypeScript frontend development |
| [`docs/examples/profile-backend-node.json`](./examples/profile-backend-node.json) | Node.js API development |
| [`docs/examples/profile-data-science.json`](./examples/profile-data-science.json) | ML/Data Science projects |
| [`docs/examples/profile-fullstack.json`](./examples/profile-fullstack.json) | Complete full-stack development |

### 5. Setup Automation

| File | Description |
|------|-------------|
| [`scripts/setup-agent-overlay.sh`](../scripts/setup-agent-overlay.sh) | Automated setup script with git integration |

## 🏗️ Architecture Summary

### Directory Structure

```
.claude/
├── agents/              # ⚠️ Upstream (never modify)
│   ├── core/
│   ├── consensus/
│   └── swarm/
│
├── agents-custom/       # ✅ Your custom agents (gitignored)
│   └── api-doc-generator.md
│
├── agents-override/     # ✅ Modified agents (gitignored)
│   └── coder.md
│
└── profiles/            # ✅ Agent configurations (committed)
    ├── default.json
    ├── minimal.json
    └── frontend.json
```

### Loading Priority

```
1. Check agents-override/      (highest priority)
   ↓
2. Check agents-custom/         (medium priority)
   ↓
3. Check agents/ (upstream)     (lowest priority)
   ↓
4. Apply profile filtering      (include/exclude)
   ↓
5. Return final agent set
```

### Profile Structure

```json
{
  "name": "profile-name",
  "description": "What this profile does",
  "extends": "base-profile",      // Optional inheritance

  "agents": {
    "include": ["agent1", ...],   // Whitelist
    "exclude": ["agent2", ...],   // Blacklist (supports wildcards)
    "override": {                 // Path to overrides
      "coder": "agents-override/coder.md"
    },
    "custom": {                   // Path to custom agents
      "my-agent": "agents-custom/my-agent.md"
    }
  },

  "context": {                    // Profile metadata
    "framework": "react",
    "maxAgents": 5
  }
}
```

## 🔄 Implementation Strategy

### Phase 1: Core Implementation (Days 1-5)

**Files to Create/Modify:**

1. **`src/agents/agent-loader-v2.ts`** - Enhanced loader with overlay logic
   - Profile loading and inheritance
   - Three-tier agent resolution (override → custom → upstream)
   - Pattern-based filtering (wildcards)
   - Profile caching

2. **`src/cli/commands/agent-profile.ts`** - Profile management CLI
   ```bash
   claude-flow profile list
   claude-flow profile activate <name>
   claude-flow profile create <name>
   claude-flow profile show <name>
   ```

3. **`src/cli/commands/agent-manage.ts`** - Agent management CLI
   ```bash
   claude-flow agent add <name>
   claude-flow agent override <name>
   claude-flow agent disable <name>
   claude-flow agent list [--custom] [--overrides]
   ```

### Phase 2: Integration (Days 6-8)

**Environment Variables:**
```bash
export CLAUDE_FLOW_PROFILE=minimal
```

**Package.json Scripts:**
```json
{
  "scripts": {
    "dev:frontend": "CLAUDE_FLOW_PROFILE=frontend claude-flow sparc run",
    "dev:backend": "CLAUDE_FLOW_PROFILE=backend claude-flow sparc run"
  }
}
```

**Backwards Compatibility:**
```typescript
// Automatically use v2 if profiles exist
import { agentLoaderV2 as agentLoader } from './agents/agent-loader-v2.js';

// Fallback to v1 if no profiles
const loader = existsSync('.claude/profiles')
  ? agentLoaderV2
  : agentLoader;
```

### Phase 3: Testing & Documentation (Days 9-12)

**Testing Suite:**
- Unit tests for overlay priority
- Integration tests for profile filtering
- E2E tests for complete workflows
- Performance benchmarks

**Migration Guide:**
- Step-by-step migration from v2 to v3
- Automated migration script
- Troubleshooting guide

## 📊 Key Features

### 1. Agent Loading Priority

| Priority | Directory | Use Case |
|----------|-----------|----------|
| 1st | `agents-override/` | Modify existing agents |
| 2nd | `agents-custom/` | Add new agents |
| 3rd | `agents/` | Upstream defaults |

### 2. Profile Filtering

**Include (Whitelist):**
```json
{
  "agents": {
    "include": ["coder", "tester", "reviewer"]
  }
}
```

**Exclude (Blacklist with Wildcards):**
```json
{
  "agents": {
    "exclude": ["*-coordinator", "*-manager", "byzantine-*"]
  }
}
```

**Combined:**
```json
{
  "agents": {
    "include": ["coder", "tester", "*-developer"],
    "exclude": ["ml-developer"]
  }
}
```

### 3. Profile Inheritance

```json
// base.json
{
  "name": "base",
  "agents": {
    "include": ["coder", "reviewer", "tester"]
  },
  "context": {
    "maxAgents": 5
  }
}

// frontend.json (extends base)
{
  "name": "frontend",
  "extends": "base",
  "agents": {
    "include": ["mobile-dev"]  // Added to base
  },
  "context": {
    "framework": "react"  // Added to base context
  }
}
```

### 4. Git Integration

**Committed (Shared):**
- `.claude/profiles/*.json` - Team profiles
- `.claude/profiles/README.md` - Documentation

**Gitignored (Personal):**
- `.claude/agents-custom/` - Personal agents
- `.claude/agents-override/` - Personal modifications
- `.claude/profiles/*.local.json` - Personal profiles

**Skip-Worktree (Protected):**
```bash
git update-index --skip-worktree .claude/agents-custom/**
git update-index --skip-worktree .claude/agents-override/**
```

## 🚀 Quick Start Commands

### Setup

```bash
# Run setup script
./scripts/setup-agent-overlay.sh

# Or manual setup
mkdir -p .claude/{agents-custom,agents-override,profiles}
cp docs/examples/profile-minimal.json .claude/profiles/
```

### Usage

```bash
# List profiles
ls .claude/profiles/

# Activate profile
export CLAUDE_FLOW_PROFILE=minimal

# Create custom agent
cp docs/templates/custom-agent-template.md .claude/agents-custom/my-agent.md

# Override existing agent
cp .claude/agents/core/coder.md .claude/agents-override/coder.md
```

### Common Workflows

**1. Create Custom Agent:**
```bash
claude-flow agent add api-doc-generator --template documenter
# Edit .claude/agents-custom/api-doc-generator.md
claude-flow sparc run api-doc-generator "document API"
```

**2. Override Agent:**
```bash
claude-flow agent override coder
# Edit .claude/agents-override/coder.md
# Automatically used when 'coder' is requested
```

**3. Disable Agents:**
```bash
# Create profile excluding consensus agents
cat > .claude/profiles/simple.json << 'EOF'
{
  "agents": {
    "exclude": ["*-coordinator", "*-manager"]
  }
}
EOF
export CLAUDE_FLOW_PROFILE=simple
```

## 📈 Benefits

### For Individual Users

- **Customization**: Tailor agents to personal workflow
- **Experimentation**: Try new agent types safely
- **Learning**: Study and modify agent behavior
- **Privacy**: Keep custom agents local

### For Teams

- **Standardization**: Share profiles across team
- **Consistency**: Same agent set for all developers
- **Flexibility**: Project-specific configurations
- **Onboarding**: New devs get standard setup

### For Maintainers

- **Clean Core**: No user modifications in repo
- **Easy Updates**: Users can pull without conflicts
- **Extensibility**: Users extend without forking
- **Feedback**: Learn what users customize

## 🔍 Real-World Scenarios

### Scenario 1: Frontend Team

```bash
# Team commits profile
.claude/profiles/frontend-team.json

# Each dev uses it
export CLAUDE_FLOW_PROFILE=frontend-team

# Individual dev adds personal agent
.claude/agents-custom/component-generator.md (not committed)
```

### Scenario 2: Multi-Project Developer

```bash
# In React project
cd ~/projects/react-app
export CLAUDE_FLOW_PROFILE=frontend
claude-flow sparc run coder "build component"

# Switch to API project
cd ~/projects/api-server
export CLAUDE_FLOW_PROFILE=backend
claude-flow sparc run coder "build endpoint"
```

### Scenario 3: Company Standards

```bash
# Company creates override with coding standards
.claude/agents-override/coder.md

# Override includes:
# - Company naming conventions
# - Internal error handling patterns
# - Specific logging requirements
# - Security policies

# All devs use company profile
export CLAUDE_FLOW_PROFILE=company-standards
```

## 🧪 Testing Strategy

### Unit Tests

```typescript
// Agent loading priority
test('override takes precedence over core')
test('custom takes precedence over core')
test('core used when no override/custom')

// Profile filtering
test('include whitelist works')
test('exclude blacklist works')
test('wildcard patterns work')
test('inheritance works')
```

### Integration Tests

```typescript
// Workflow tests
test('create custom agent workflow')
test('override agent workflow')
test('profile switching workflow')
test('multi-agent coordination with custom agents')
```

### E2E Tests

```bash
# Complete user journeys
test_setup_overlay_system.sh
test_create_custom_agent.sh
test_override_agent.sh
test_profile_switching.sh
```

## 📚 Documentation Structure

```
docs/
├── AGENT-OVERLAY-SYSTEM.md      # Complete specification
├── AGENT-OVERLAY-QUICKSTART.md  # Quick-start guide
├── AGENT-OVERLAY-SUMMARY.md     # This summary
│
├── diagrams/
│   └── agent-overlay-architecture.mmd
│
├── templates/
│   ├── profile-template.json
│   └── custom-agent-template.md
│
└── examples/
    ├── profile-minimal.json
    ├── profile-frontend-react.json
    ├── profile-backend-node.json
    ├── profile-data-science.json
    └── profile-fullstack.json
```

## 🔐 Security Considerations

### 1. Input Validation

```typescript
// Validate agent files
function validateAgentFile(content: string): boolean {
  const dangerousPatterns = [
    /rm\s+-rf\s+\//,
    /eval\(/,
    /exec\(/
  ];
  return !dangerousPatterns.some(p => p.test(content));
}
```

### 2. Sandboxing Custom Agents

```typescript
// Execute custom agents in restricted environment
if (agent.isCustom) {
  return executeSandboxed(agent, task);
}
```

### 3. Permission System

```json
{
  "agents": {
    "custom": {
      "my-agent": {
        "path": "agents-custom/my-agent.md",
        "permissions": {
          "fileSystem": "read-only",
          "network": false
        }
      }
    }
  }
}
```

## 🐛 Troubleshooting Guide

### Common Issues

**1. Profile not loading**
- Check JSON syntax: `cat profile.json | jq .`
- Verify environment: `echo $CLAUDE_FLOW_PROFILE`
- Check file exists: `ls .claude/profiles/`

**2. Custom agent not found**
- Verify file location: `ls .claude/agents-custom/`
- Check frontmatter name matches
- Ensure proper YAML format

**3. Override not applied**
- Check loading order with debug: `CLAUDE_FLOW_DEBUG=true`
- Verify override path in profile
- Compare with core agent: `diff agents/core/coder.md agents-override/coder.md`

## 📅 Implementation Timeline

```
Week 1: Core Implementation
  Day 1-2: AgentLoaderV2 with overlay logic
  Day 3-4: Profile system and inheritance
  Day 5: CLI commands

Week 2: Integration & Polish
  Day 6-7: Environment variables and integration
  Day 8-9: Testing suite
  Day 10-11: Documentation and examples
  Day 12: Migration tools

Week 3: Beta & Release
  Day 13-17: Beta testing with users
  Day 18-19: Bug fixes and refinements
  Day 20: Release v3.0.0
```

## 🎯 Success Metrics

- **Zero Core Modifications**: ✅ All customizations external
- **Upstream Compatible**: ✅ Git pull works seamlessly
- **User Adoption**: Target 50% of users create custom agents
- **Profile Usage**: Target 80% of projects use profiles
- **Bug Rate**: <5 critical issues in first month
- **Documentation**: <10 support questions per week

## 🔮 Future Enhancements

### v3.1: Agent Marketplace

```bash
claude-flow agent install community/graphql-expert
claude-flow agent publish my-agent
```

### v3.2: Visual Profile Editor

```bash
claude-flow profile edit --gui
# Opens interactive editor with:
# - Agent checklist
# - Override editor
# - Context builder
```

### v3.3: Auto-Detection

```typescript
// Auto-detect profile from project
const profile = detectFromProject();
// Checks: package.json, file structure, dependencies
```

### v3.4: Profile Sharing

```bash
# Share profile with team
claude-flow profile share frontend --to team@company.com

# Import shared profile
claude-flow profile import https://profiles.claude-flow.dev/react-best-practices
```

## ✅ Next Steps for Implementation

1. **Review & Approve** this design specification
2. **Create GitHub Issue** for tracking implementation
3. **Implement Core** (`agent-loader-v2.ts`)
4. **Add CLI Commands** (profile and agent management)
5. **Write Tests** (unit, integration, e2e)
6. **Update Documentation** (main README)
7. **Beta Test** with power users
8. **Release v3.0.0** with migration guide

## 📝 Files Ready for Implementation

All design documents and templates are ready:

- ✅ Complete specification
- ✅ Quick-start guide
- ✅ Architecture diagrams
- ✅ Profile templates
- ✅ Agent templates
- ✅ Example profiles (5 types)
- ✅ Setup automation script
- ✅ Testing strategy
- ✅ Migration guide

**Start implementation with**: `src/agents/agent-loader-v2.ts`

---

**Document Version**: 1.0.0
**Last Updated**: 2024-01-20
**Author**: Claude Flow Team
**Status**: Design Complete ✅
