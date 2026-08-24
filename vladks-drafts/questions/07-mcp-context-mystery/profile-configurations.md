# MCP Profile Configurations

**Investigation**: 07-mcp-context-mystery
**Date**: 2025-10-08
**Purpose**: Comprehensive profile system for claude-flow context optimization

---

## 🎯 Profile System Overview

**Goal**: Provide pre-configured MCP profiles tailored to specific workflows, reducing context usage by 60-89% while maintaining full functionality for the task at hand.

**Control Levels**:
1. **Level 1** (Current): Server-level enable/disable
2. **Level 2** (Proposed): Tool group enable/disable
3. **Level 3** (Future): Individual tool enable/disable

---

## 📊 Profile Categories

### 1. Task-Based Profiles
Optimized for specific development tasks

### 2. Role-Based Profiles
Optimized for developer roles (backend, frontend, etc.)

### 3. Workflow-Based Profiles
Optimized for workflows (debugging, features, testing)

### 4. API-Based Profiles
Optimized by API/cloud availability

---

## 🔧 Level 1 Profiles (Current - Server Control Only)

### Profile: `minimal`
**Use Case**: Standalone Claude Code without swarm features
**Target Users**: Beginners, simple tasks, no orchestrator

**Configuration**:
```json
{
  "enabledMcpjsonServers": []
}
```

**Tools**: 0
**Tokens**: 0
**Savings**: 132.9k tokens (100%)

**Features**:
- ✅ Claude Code native Task tool
- ✅ File operations
- ✅ Git, Bash, etc.
- ❌ Swarm coordination
- ❌ Memory persistence
- ❌ Advanced workflows

---

### Profile: `core`
**Use Case**: Basic swarm features, local development
**Target Users**: Standard development, local orchestrator

**Configuration**:
```json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
```

**Tools**: 88
**Tokens**: ~52.8k
**Savings**: 80.1k tokens (60%)

**Features**:
- ✅ Swarm coordination
- ✅ Memory persistence
- ✅ Workflows
- ✅ All claude-flow features
- ❌ Advanced topologies (ruv-swarm)
- ❌ Cloud features (flow-nexus)

---

### Profile: `enhanced`
**Use Case**: Advanced swarm topologies
**Target Users**: Complex multi-agent systems

**Configuration**:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
}
```

**Tools**: 112
**Tokens**: ~68.2k
**Savings**: 64.7k tokens (49%)

**Features**:
- ✅ All `core` features
- ✅ Advanced topologies (mesh, hierarchical)
- ✅ Load balancing
- ✅ Performance optimization
- ❌ Cloud features

---

### Profile: `notebooks`
**Use Case**: Data science, Jupyter workflows
**Target Users**: Data scientists, ML engineers

**Configuration**:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ide"]
}
```

**Tools**: 90
**Tokens**: ~54.1k
**Savings**: 78.8k tokens (59%)

**Features**:
- ✅ All `core` features
- ✅ Jupyter notebook execution
- ✅ VS Code diagnostics
- ❌ Advanced swarms
- ❌ Cloud features

---

### Profile: `cloud` (NOT RECOMMENDED)
**Use Case**: Full cloud platform features
**Target Users**: flow-nexus platform users

**Configuration**:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm", "flow-nexus", "ide"]
}
```

**Tools**: 206
**Tokens**: ~125.6k
**Savings**: 7.3k tokens (5%)

**⚠️ Note**: Requires flow-nexus API access and fees

---

## 🚀 Level 2 Profiles (Proposed - Tool Group Control)

### Profile: `dev-minimal`
**Use Case**: Simple development tasks
**Target Users**: Junior developers, bug fixes, small features

**Configuration**:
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

**Tools**: ~16
**Tokens**: ~10.2k
**Savings**: 122.7k tokens (92%)

**Features**:
- ✅ Basic swarm coordination
- ✅ Memory persistence
- ❌ Workflows, GitHub, Neural, etc.

**Best For**:
- Bug fixes
- Code review
- Simple refactoring
- Documentation updates

---

### Profile: `dev-standard`
**Use Case**: Standard feature development
**Target Users**: Full-stack developers

**Configuration**:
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

**Tools**: ~24
**Tokens**: ~15.3k
**Savings**: 117.6k tokens (88%)

**Features**:
- ✅ Swarm coordination
- ✅ Memory persistence
- ✅ Multi-step workflows
- ❌ GitHub, Neural, Performance

**Best For**:
- Feature development
- Integration work
- Complex tasks
- Local workflows

---

### Profile: `dev-github`
**Use Case**: GitHub automation workflows
**Target Users**: Open source maintainers, DevOps

**Configuration**:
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

**Tools**: ~36
**Tokens**: ~23k
**Savings**: 109.9k tokens (83%)

**Features**:
- ✅ All `dev-standard` features
- ✅ GitHub repo analysis
- ✅ PR management
- ✅ Issue triage
- ✅ Code review automation

**Best For**:
- PR reviews
- Issue management
- Repository maintenance
- Release automation

---

### Profile: `dev-research`
**Use Case**: AI/ML research, pattern learning
**Target Users**: ML engineers, researchers

**Configuration**:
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

**Tools**: ~42
**Tokens**: ~27k
**Savings**: 105.9k tokens (80%)

**Features**:
- ✅ Neural pattern training
- ✅ Performance monitoring
- ✅ Jupyter notebooks
- ✅ Workflow automation

**Best For**:
- ML experiments
- Pattern discovery
- Performance optimization
- Research workflows

---

### Profile: `dev-full-stack`
**Use Case**: Complex multi-agent systems
**Target Users**: Senior developers, architects

**Configuration**:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "github", "neural"]
    },
    "ruv-swarm": {
      "toolGroups": ["topology", "performance"]
    }
  }
}
```

**Tools**: ~50
**Tokens**: ~32k
**Savings**: 100.9k tokens (76%)

**Features**:
- ✅ Advanced swarm topologies
- ✅ GitHub automation
- ✅ Neural pattern learning
- ✅ Performance optimization
- ✅ Load balancing

**Best For**:
- Large-scale systems
- Distributed architecture
- Multi-repository projects
- Performance-critical work

---

## 👤 Role-Based Profiles (Level 2)

### Profile: `role-backend-dev`
**Target**: Backend/API developers

**Configuration**:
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

**Tools**: ~24 | **Tokens**: ~15.3k | **Savings**: 88%

**Optimized For**:
- REST/GraphQL API development
- Database design
- Backend services
- Microservices architecture

---

### Profile: `role-frontend-dev`
**Target**: Frontend/UI developers

**Configuration**:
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

**Tools**: ~24 | **Tokens**: ~15.3k | **Savings**: 88%

**Optimized For**:
- React/Vue/Angular development
- Component design
- UI/UX implementation
- Frontend tooling

---

### Profile: `role-data-scientist`
**Target**: Data scientists, analysts

**Configuration**:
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

**Tools**: ~28 | **Tokens**: ~17.9k | **Savings**: 87%

**Optimized For**:
- Jupyter notebooks
- Data analysis
- ML model training
- Visualization

---

### Profile: `role-devops`
**Target**: DevOps engineers, SREs

**Configuration**:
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

**Tools**: ~42 | **Tokens**: ~26.8k | **Savings**: 80%

**Optimized For**:
- CI/CD pipelines
- Infrastructure automation
- Performance monitoring
- GitHub Actions workflows

---

### Profile: `role-ml-engineer`
**Target**: ML/AI engineers

**Configuration**:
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

**Tools**: ~46 | **Tokens**: ~29.4k | **Savings**: 78%

**Optimized For**:
- Distributed training
- Model optimization
- Experiment tracking
- Performance tuning

---

### Profile: `role-qa-tester`
**Target**: QA engineers, testers

**Configuration**:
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

**Tools**: ~26 | **Tokens**: ~16.6k | **Savings**: 88%

**Optimized For**:
- Test automation
- Bug reproduction
- Performance testing
- Test case generation

---

## 🔄 Workflow-Based Profiles (Level 2)

### Profile: `workflow-debugging`
**Use Case**: Debug existing code

**Configuration**:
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

**Tools**: ~16 | **Tokens**: ~10.2k | **Savings**: 92%

**Features**:
- ✅ Code analysis
- ✅ Issue identification
- ❌ No workflows (simple bug fixes)

---

### Profile: `workflow-feature-dev`
**Use Case**: Build new features

**Configuration**:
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

**Tools**: ~24 | **Tokens**: ~15.3k | **Savings**: 88%

**Features**:
- ✅ Multi-step implementation
- ✅ State management
- ✅ Testing coordination

---

### Profile: `workflow-integration`
**Use Case**: Integration testing

**Configuration**:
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

**Tools**: ~32 | **Tokens**: ~20.4k | **Savings**: 85%

**Features**:
- ✅ Multi-service coordination
- ✅ Performance monitoring
- ✅ Test orchestration

---

### Profile: `workflow-refactoring`
**Use Case**: Code refactoring

**Configuration**:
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

**Tools**: ~32 | **Tokens**: ~20.4k | **Savings**: 85%

**Features**:
- ✅ Code analysis
- ✅ Pattern detection
- ✅ Performance impact tracking

---

## ☁️ API-Based Profiles (Level 2)

### Profile: `offline`
**Use Case**: No internet/API access

**Configuration**:
```json
{
  "enabledMcpjsonServers": ["claude-flow"],
  "mcpServerConfig": {
    "claude-flow": {
      "toolGroups": ["core", "memory", "workflows", "performance"]
      // Excludes: github (API), neural (optional)
    }
  }
}
```

**Tools**: ~32 | **Tokens**: ~20.4k | **Savings**: 85%

**Disabled**:
- ❌ flow-nexus (all tools)
- ❌ agentic-payments (blockchain)
- ❌ GitHub tools (API)

---

### Profile: `api-enabled`
**Use Case**: GitHub API available

**Configuration**:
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

**Tools**: ~36 | **Tokens**: ~23k | **Savings**: 83%

**Enabled**:
- ✅ GitHub integration
- ❌ flow-nexus (cost)
- ❌ agentic-payments (not needed)

---

### Profile: `cloud-full`
**Use Case**: All cloud/API features

**Configuration**:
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

**Tools**: ~63 | **Tokens**: ~40.3k | **Savings**: 70%

**Requires**:
- flow-nexus account + API key
- Budget for API fees

---

## 🎯 Agent-Specific Profiles (Level 2)

### Profile: `agent-coder`
**For**: Coder agents (implementation)

**Configuration**:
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

**Tools**: ~24 | **Tokens**: ~15.3k

---

### Profile: `agent-reviewer`
**For**: Code review agents

**Configuration**:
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

**Tools**: ~30 | **Tokens**: ~19.2k

---

### Profile: `agent-tester`
**For**: Testing agents

**Configuration**:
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

**Tools**: ~26 | **Tokens**: ~16.6k

---

### Profile: `agent-researcher`
**For**: Research/analysis agents

**Configuration**:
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

**Tools**: ~26 | **Tokens**: ~16.6k

---

## 📊 Profile Comparison Matrix

| Profile | Tools | Tokens | Savings | Use Case | Complexity |
|---------|-------|--------|---------|----------|------------|
| `minimal` | 0 | 0 | 100% | No MCP | ⭐ |
| `core` | 88 | 52.8k | 60% | Basic swarm | ⭐⭐ |
| `dev-minimal` | 16 | 10.2k | 92% | Simple tasks | ⭐⭐ |
| `dev-standard` | 24 | 15.3k | 88% | Feature dev | ⭐⭐⭐ |
| `dev-github` | 36 | 23k | 83% | GitHub work | ⭐⭐⭐ |
| `dev-research` | 42 | 27k | 80% | ML/AI | ⭐⭐⭐⭐ |
| `dev-full-stack` | 50 | 32k | 76% | Complex systems | ⭐⭐⭐⭐⭐ |

---

## 🛠️ Implementation Guide

### Using cf-profile Script (Level 1)

**Create profiles**:
```bash
# 1. Minimal
cat > .claude/settings.local.json <<EOF
{"enabledMcpjsonServers": []}
EOF
cf-profile create minimal

# 2. Core
cat > .claude/settings.local.json <<EOF
{"enabledMcpjsonServers": ["claude-flow"]}
EOF
cf-profile create core

# 3. Enhanced
cat > .claude/settings.local.json <<EOF
{"enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]}
EOF
cf-profile create enhanced
```

**Switch profiles**:
```bash
cf-profile use minimal
cf-profile use core
cf-profile use enhanced
```

---

### Git Worktree Integration

**Auto-switch profiles by branch**:

`.git/hooks/post-checkout`:
```bash
#!/bin/sh

branch=$(git rev-parse --abbrev-ref HEAD)

case "$branch" in
  feature/*|fix/*)
    cf-profile use dev-standard ;;
  release/*|hotfix/*)
    cf-profile use dev-full-stack ;;
  docs/*|chore/*)
    cf-profile use dev-minimal ;;
  *)
    cf-profile use core ;;
esac
```

---

## 📋 Recommendations by Scenario

### Scenario: Solo Developer
**Profile**: `dev-standard`
**Why**: Balance of features and performance
**Savings**: 88%

### Scenario: Open Source Maintainer
**Profile**: `dev-github`
**Why**: GitHub automation essential
**Savings**: 83%

### Scenario: Enterprise Team
**Profiles**: Mix of role-based profiles
**Why**: Different roles need different tools
**Savings**: 75-90% per developer

### Scenario: ML Startup
**Profile**: `dev-research`
**Why**: Neural features, notebooks
**Savings**: 80%

### Scenario: Cost-Conscious User
**Profile**: `offline`
**Why**: No API fees, maximum savings
**Savings**: 85%

---

## 🎯 Quick Start Guide

**Step 1**: Identify your primary use case
**Step 2**: Choose matching profile from this doc
**Step 3**: Test with `cf-profile use <name>`
**Step 4**: Verify with `/context` command in Claude Code
**Step 5**: Adjust if needed

**Most Popular Profiles** (start here):
1. `dev-standard` - Feature development
2. `dev-minimal` - Simple tasks
3. `dev-github` - Open source work
4. `offline` - No API access

---

**Last Updated**: 2025-10-08
**Status**: ✅ Complete
**Total Profiles**: 30+ configurations
**Max Savings**: 92% (dev-minimal)
**Recommended Default**: `dev-standard` (88% savings)
