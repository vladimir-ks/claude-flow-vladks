# MCP Profile Configurations

**Feature**: MCP Profile System
**Total Profiles**: 30+ configurations
**Date**: 2025-10-08

---

## 📖 Profile Catalog

This document contains 30+ ready-to-use MCP profile configurations organized by category. Each profile is optimized for specific workflows, roles, or constraints.

### Profile Categories

1. **[Task-Based](#task-based-profiles)** - Optimized for specific development tasks (6 profiles)
2. **[Role-Based](#role-based-profiles)** - Optimized for developer roles (10 profiles)
3. **[Workflow-Based](#workflow-based-profiles)** - Optimized for workflows (8 profiles)
4. **[API-Based](#api-based-profiles)** - Optimized by API/cloud availability (3 profiles)
5. **[Agent-Specific](#agent-specific-profiles)** - Optimized for specific agent types (5 profiles)

---

## 🎯 Quick Reference

| Profile | Tools | Tokens | Savings | Best For |
|---------|-------|--------|---------|----------|
| minimal | 0 | 0 | 100% | No swarm features |
| dev-minimal | 16 | 10.2k | 92% | Bug fixes, simple tasks |
| dev-standard | 24 | 15.3k | 88% | Feature development |
| dev-github | 36 | 23k | 83% | GitHub automation |
| dev-research | 42 | 27k | 80% | ML research |

**Full catalog** with 30+ profiles below.

---

## 📊 Understanding Profiles

### Control Levels

**Level 1**: Server-level control (available now)
- Enable/disable entire MCP servers
- Savings: 60% (80k tokens)

**Level 2**: Tool group control (requires implementation)
- Enable/disable tool groups within servers
- Savings: 70-89% (93-118k tokens)

### Profile Format

Each profile includes:
- **Use Case**: What it's designed for
- **Target Users**: Who should use it
- **Configuration**: JSON configuration
- **Tools/Tokens**: Resource usage
- **Features**: What's enabled/disabled
- **Best For**: Specific scenarios

---

## 🔧 Task-Based Profiles

### Profile: `minimal`
**Level**: 1 (Server Control)
**Use Case**: Standalone Claude Code without swarm features
**Target Users**: Beginners, simple tasks, no orchestrator

```json
{
  "enabledMcpjsonServers": []
}
```

**Metrics**:
- **Tools**: 0
- **Tokens**: 0
- **Savings**: 132.9k tokens (100%)

**Features**:
- ✅ Claude Code native Task tool
- ✅ File operations (Read, Write, Edit)
- ✅ Git, Bash, npm, etc.
- ❌ Swarm coordination
- ❌ Memory persistence
- ❌ Advanced workflows

**Best For**:
- Learning Claude Code basics
- Simple file edits
- Quick code reviews
- No orchestration needed

---

### Profile: `core`
**Level**: 1 (Server Control)
**Use Case**: Basic swarm features, local development
**Target Users**: Standard development, local orchestrator

```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

**Metrics**:
- **Tools**: 88
- **Tokens**: 52.8k
- **Savings**: 80.1k tokens (60%)

**Features**:
- ✅ Swarm coordination
- ✅ Memory persistence
- ✅ Workflows
- ✅ All claude-flow features
- ❌ Advanced topologies (ruv-swarm)
- ❌ Cloud features (flow-nexus)

**Best For**:
- Daily development work
- Local-first workflows
- No cloud dependencies
- General-purpose coding

---

### Profile: `dev-minimal`
**Level**: 2 (Tool Group Control)
**Use Case**: Simple development tasks
**Target Users**: Junior developers, bug fixes, small features

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory"]
    }
  }
}
```

**Metrics**:
- **Tools**: 16
- **Tokens**: 10.2k
- **Savings**: 122.7k tokens (92%)

**Features**:
- ✅ Basic swarm coordination
- ✅ Memory persistence
- ❌ Workflows
- ❌ GitHub integration
- ❌ Neural/Performance tools

**Best For**:
- Bug fixes
- Code review
- Simple refactoring
- Documentation updates
- Quick fixes

---

### Profile: `dev-standard`
**Level**: 2 (Tool Group Control)
**Use Case**: Standard feature development
**Target Users**: Full-stack developers

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Metrics**:
- **Tools**: 24
- **Tokens**: 15.3k
- **Savings**: 117.6k tokens (88%)

**Features**:
- ✅ Swarm coordination
- ✅ Memory persistence
- ✅ Multi-step workflows
- ❌ GitHub tools
- ❌ Neural/Performance tools

**Best For**:
- Feature development
- Integration work
- Complex tasks
- Local workflows
- Standard coding tasks

---

### Profile: `dev-github`
**Level**: 2 (Tool Group Control)
**Use Case**: GitHub automation workflows
**Target Users**: Open source maintainers, DevOps

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "github"]
    }
  }
}
```

**Metrics**:
- **Tools**: 36
- **Tokens**: 23k
- **Savings**: 109.9k tokens (83%)

**Features**:
- ✅ All dev-standard features
- ✅ GitHub repo analysis
- ✅ PR management
- ✅ Issue triage
- ✅ Code review automation
- ✅ Release management

**Best For**:
- PR reviews
- Issue management
- Repository maintenance
- Release automation
- Open source projects

---

### Profile: `dev-research`
**Level**: 2 (Tool Group Control)
**Use Case**: AI/ML research, pattern learning
**Target Users**: ML engineers, researchers

```json
{
  "enabledMcpjsonServers": ["claude-flow", "ide"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "neural", "performance"]
    }
  }
}
```

**Metrics**:
- **Tools**: 42
- **Tokens**: 27k
- **Savings**: 105.9k tokens (80%)

**Features**:
- ✅ Neural pattern training
- ✅ Performance monitoring
- ✅ Jupyter notebooks (ide)
- ✅ Workflow automation
- ✅ Pattern discovery

**Best For**:
- ML experiments
- Pattern discovery
- Performance optimization
- Research workflows
- Notebook development

---

## 👤 Role-Based Profiles

### Profile: `role-backend-dev`
**Target**: Backend/API developers

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Metrics**: 24 tools | 15.3k tokens | 88% savings

**Optimized For**:
- REST/GraphQL API development
- Database design
- Backend services
- Microservices architecture
- Server-side logic

---

### Profile: `role-frontend-dev`
**Target**: Frontend/UI developers

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Metrics**: 24 tools | 15.3k tokens | 88% savings

**Optimized For**:
- React/Vue/Angular development
- Component design
- UI/UX implementation
- Frontend tooling
- State management

---

### Profile: `role-data-scientist`
**Target**: Data scientists, analysts

```json
{
  "enabledMcpjsonServers": ["claude-flow", "ide"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "neural"]
    }
  }
}
```

**Metrics**: 28 tools | 17.9k tokens | 87% savings

**Optimized For**:
- Jupyter notebooks
- Data analysis
- ML model training
- Visualization
- Statistical analysis

---

### Profile: `role-devops`
**Target**: DevOps engineers, SREs

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "performance", "github"]
    }
  }
}
```

**Metrics**: 42 tools | 26.8k tokens | 80% savings

**Optimized For**:
- CI/CD pipelines
- Infrastructure automation
- Performance monitoring
- GitHub Actions workflows
- Deployment automation

---

### Profile: `role-ml-engineer`
**Target**: ML/AI engineers

```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm", "ide"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "neural", "performance"]
    },
    "ruv-swarm": {
      "toolGroups": ["topology", "performance"]
    }
  }
}
```

**Metrics**: 46 tools | 29.4k tokens | 78% savings

**Optimized For**:
- Distributed training
- Model optimization
- Experiment tracking
- Performance tuning
- Advanced topologies

---

### Profile: `role-qa-tester`
**Target**: QA engineers, testers

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "workflows", "performance"]
    }
  }
}
```

**Metrics**: 26 tools | 16.6k tokens | 88% savings

**Optimized For**:
- Test automation
- Bug reproduction
- Performance testing
- Test case generation
- QA workflows

---

### Profile: `role-architect`
**Target**: Software architects, tech leads

```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "performance"]
    },
    "ruv-swarm": {
      "toolGroups": ["topology", "performance"]
    }
  }
}
```

**Metrics**: 48 tools | 30.7k tokens | 77% savings

**Optimized For**:
- System design
- Architecture decisions
- Performance analysis
- Multi-agent coordination
- Distributed systems

---

### Profile: `role-security`
**Target**: Security engineers, researchers

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "github"]
    }
  }
}
```

**Metrics**: 36 tools | 23k tokens | 83% savings

**Optimized For**:
- Security audits
- Code review for vulnerabilities
- GitHub security automation
- Dependency scanning
- Compliance checking

---

### Profile: `role-mobile-dev`
**Target**: Mobile app developers (iOS/Android/React Native)

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Metrics**: 24 tools | 15.3k tokens | 88% savings

**Optimized For**:
- React Native development
- iOS/Android native apps
- Mobile UI/UX
- Cross-platform development
- App testing

---

### Profile: `role-tech-writer`
**Target**: Technical writers, documentarians

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory"]
    }
  }
}
```

**Metrics**: 16 tools | 10.2k tokens | 92% savings

**Optimized For**:
- API documentation
- User guides
- Code examples
- Documentation maintenance
- Content generation

---

## 🔄 Workflow-Based Profiles

### Profile: `workflow-debugging`
**Use Case**: Debug existing code

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory"]
    }
  }
}
```

**Metrics**: 16 tools | 10.2k tokens | 92% savings

**Features**:
- ✅ Code analysis
- ✅ Issue identification
- ❌ No workflows (simple bug fixes)

**Best For**:
- Finding bugs
- Root cause analysis
- Quick fixes
- Error investigation

---

### Profile: `workflow-feature-dev`
**Use Case**: Build new features

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Metrics**: 24 tools | 15.3k tokens | 88% savings

**Features**:
- ✅ Multi-step implementation
- ✅ State management
- ✅ Testing coordination

**Best For**:
- New feature implementation
- Complex feature sets
- Multi-component features
- Integration tasks

---

### Profile: `workflow-integration`
**Use Case**: Integration testing

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "performance"]
    }
  }
}
```

**Metrics**: 32 tools | 20.4k tokens | 85% savings

**Features**:
- ✅ Multi-service coordination
- ✅ Performance monitoring
- ✅ Test orchestration

**Best For**:
- Integration tests
- E2E testing
- Service coordination
- System testing

---

### Profile: `workflow-refactoring`
**Use Case**: Code refactoring

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "performance"]
    }
  }
}
```

**Metrics**: 32 tools | 20.4k tokens | 85% savings

**Features**:
- ✅ Code analysis
- ✅ Pattern detection
- ✅ Performance impact tracking

**Best For**:
- Code restructuring
- Performance optimization
- Technical debt reduction
- Architecture improvements

---

### Profile: `workflow-testing`
**Use Case**: Test creation and execution

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Metrics**: 24 tools | 15.3k tokens | 88% savings

**Features**:
- ✅ Test generation
- ✅ Test orchestration
- ✅ Coverage tracking

**Best For**:
- Unit test creation
- Integration test suites
- Test maintenance
- TDD workflows

---

### Profile: `workflow-deployment`
**Use Case**: Deployment and release management

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "workflows", "github", "performance"]
    }
  }
}
```

**Metrics**: 38 tools | 24.3k tokens | 82% savings

**Features**:
- ✅ Release automation
- ✅ GitHub integration
- ✅ Performance validation

**Best For**:
- Production deployments
- Release management
- Rollback procedures
- Post-deployment monitoring

---

### Profile: `workflow-documentation`
**Use Case**: Documentation generation

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory"]
    }
  }
}
```

**Metrics**: 16 tools | 10.2k tokens | 92% savings

**Features**:
- ✅ Code documentation
- ✅ API docs generation
- ❌ Minimal tooling

**Best For**:
- README creation
- API documentation
- Code comments
- User guides

---

### Profile: `workflow-learning`
**Use Case**: Learning and experimentation

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Metrics**: 24 tools | 15.3k tokens | 88% savings

**Features**:
- ✅ Full feature set for learning
- ✅ Workflow experimentation
- ✅ Pattern exploration

**Best For**:
- Learning claude-flow
- Trying new patterns
- Tutorial following
- Skill development

---

## ☁️ API-Based Profiles

### Profile: `offline`
**Use Case**: No internet/API access

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "performance"]
    }
  }
}
```

**Metrics**: 32 tools | 20.4k tokens | 85% savings

**Disabled**:
- ❌ flow-nexus (all tools - cloud dependent)
- ❌ agentic-payments (blockchain)
- ❌ GitHub tools (API dependent)

**Best For**:
- Offline development
- Air-gapped environments
- No API budget
- Local-only work

---

### Profile: `api-enabled`
**Use Case**: GitHub API available

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "github"]
    }
  }
}
```

**Metrics**: 36 tools | 23k tokens | 83% savings

**Enabled**:
- ✅ GitHub integration (free API)
- ❌ flow-nexus (paid)
- ❌ agentic-payments (not needed)

**Best For**:
- GitHub projects
- Open source work
- API-enabled workflows
- Repository automation

---

### Profile: `cloud-full`
**Use Case**: All cloud/API features

```json
{
  "enabledMcpjsonServers": ["claude-flow", "flow-nexus"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "github", "neural"]
    },
    "flow-nexus": {
      "toolGroups": ["sandboxes", "neural"]
    }
  }
}
```

**Metrics**: 63 tools | 40.3k tokens | 70% savings

**Requires**:
- flow-nexus account + API key
- Budget for API fees
- Cloud execution needs

**Best For**:
- Cloud-native development
- Distributed execution
- Team collaboration
- Advanced neural training

---

## 🎯 Agent-Specific Profiles

### Profile: `agent-coder`
**For**: Coder agents (implementation)

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Metrics**: 24 tools | 15.3k tokens | 88% savings

**Optimized For**:
- Code implementation
- Feature building
- Integration work

---

### Profile: `agent-reviewer`
**For**: Code review agents

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "performance", "github"]
    }
  }
}
```

**Metrics**: 30 tools | 19.2k tokens | 86% savings

**Optimized For**:
- Code quality review
- Performance analysis
- GitHub PR reviews

---

### Profile: `agent-tester`
**For**: Testing and QA agents

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "workflows", "performance"]
    }
  }
}
```

**Metrics**: 26 tools | 16.6k tokens | 88% savings

**Optimized For**:
- Test generation
- Test execution
- Performance testing

---

### Profile: `agent-researcher`
**For**: Research and analysis agents

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "neural"]
    }
  }
}
```

**Metrics**: 26 tools | 16.6k tokens | 88% savings

**Optimized For**:
- Pattern discovery
- Code analysis
- Research workflows

---

### Profile: `agent-planner`
**For**: Planning and architecture agents

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

**Metrics**: 24 tools | 15.3k tokens | 88% savings

**Optimized For**:
- Task planning
- Architecture design
- Workflow creation

---

## 🛠️ Using Profiles

### Method 1: Manual Configuration

Edit `.claude/settings.json`:

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows"]
    }
  }
}
```

Restart Claude Code for changes to take effect.

---

### Method 2: cf-profile Script (Level 1 only)

```bash
# Install cf-profile script (from Investigation 07)
# See vladks-drafts/questions/07-mcp-context-mystery/research_results.md

# Create profile
cf-profile create dev-minimal --server claude-flow

# Switch to profile
cf-profile switch dev-minimal

# List profiles
cf-profile list
```

**Note**: cf-profile currently only supports Level 1 (server control). Level 2 support requires implementation.

---

### Method 3: Environment Variable (Level 2 - After Implementation)

```bash
export CLAUDE_FLOW_TOOL_GROUPS="core,memory,workflows"
npx claude-flow@alpha mcp start
```

---

## 📊 Profile Comparison Matrix

| Profile | Level | Tools | Tokens | Savings | Use Case |
|---------|-------|-------|--------|---------|----------|
| minimal | 1 | 0 | 0 | 100% | No MCP |
| core | 1 | 88 | 52.8k | 60% | Basic swarm |
| dev-minimal | 2 | 16 | 10.2k | 92% | Bug fixes |
| dev-standard | 2 | 24 | 15.3k | 88% | Features |
| dev-github | 2 | 36 | 23k | 83% | GitHub |
| dev-research | 2 | 42 | 27k | 80% | ML/AI |
| role-backend-dev | 2 | 24 | 15.3k | 88% | Backend |
| role-frontend-dev | 2 | 24 | 15.3k | 88% | Frontend |
| role-data-scientist | 2 | 28 | 17.9k | 87% | Data |
| role-devops | 2 | 42 | 26.8k | 80% | DevOps |
| workflow-debugging | 2 | 16 | 10.2k | 92% | Debug |
| workflow-feature-dev | 2 | 24 | 15.3k | 88% | Features |
| offline | 2 | 32 | 20.4k | 85% | No API |
| api-enabled | 2 | 36 | 23k | 83% | GitHub API |

---

## 🎯 Choosing the Right Profile

### Decision Tree

**Question 1**: Do you need swarm features at all?
- **No** → Use `minimal` (100% savings)
- **Yes** → Continue to Question 2

**Question 2**: Do you need GitHub integration?
- **No** → Continue to Question 3
- **Yes** → Use `dev-github` or `api-enabled`

**Question 3**: Do you need multi-step workflows?
- **No** → Use `dev-minimal` (92% savings)
- **Yes** → Use `dev-standard` (88% savings)

**Question 4**: Do you need ML/neural features?
- **No** → Stay with choice from Q3
- **Yes** → Use `dev-research` (80% savings)

**Question 5**: Do you need advanced topologies?
- **No** → Stay with choice above
- **Yes** → Add `ruv-swarm` server

---

## 💡 Custom Profiles

### Creating Your Own Profile

**Step 1**: Identify needed tool groups

```bash
# Review available groups (after Level 2 implementation)
cf-profile groups claude-flow
```

**Step 2**: Create configuration

```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": [
        // Add only what you need
        "core",           // Always include
        "memory",         // Usually needed
        // Pick from:
        // "workflows", "github", "neural",
        // "performance", "daa", "hooks"
      ]
    }
  }
}
```

**Step 3**: Test and measure

```bash
# Start Claude Code
# Use /context command to check token usage
# Verify needed functionality works
```

---

## 📋 Profile Recommendations by Scenario

### Scenario: "I'm learning claude-flow"
**Recommended**: `dev-standard`
- Good balance of features
- Not overwhelming
- Enough to learn workflows

### Scenario: "I work on open source projects"
**Recommended**: `dev-github`
- GitHub integration included
- PR and issue management
- Repository automation

### Scenario: "I'm a backend developer"
**Recommended**: `role-backend-dev`
- API-focused
- No frontend noise
- Workflow support

### Scenario: "I need to save maximum context"
**Recommended**: `dev-minimal`
- 92% savings
- Core features only
- Minimal footprint

### Scenario: "I have no API access"
**Recommended**: `offline`
- No API dependencies
- All local tools
- 85% savings

---

## 🔧 Profile Maintenance

### Updating Profiles

As claude-flow evolves:
1. New tools may be added
2. Tool groups may be reorganized
3. Profiles may need updates

**Stay Updated**:
- Check claude-flow changelog
- Review tool-groups.json updates
- Test profiles after upgrades

### Validating Profiles

```bash
# After Level 2 implementation
cf-profile inspect my-profile

# Shows:
# - Enabled servers
# - Active tool groups
# - Tool count
# - Estimated tokens
```

---

**Total Profiles**: 30+ configurations
**Coverage**: All major use cases
**Status**: Level 1 ready, Level 2 requires implementation

For implementation details, see [IMPLEMENTATION.md](./IMPLEMENTATION.md)
