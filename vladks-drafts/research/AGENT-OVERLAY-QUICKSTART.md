# Agent Overlay System - Quick Start Guide

Get started with custom agents and profiles in 5 minutes.

## 🚀 Quick Setup (Copy-Paste Ready)

### 1. Setup Directory Structure

```bash
# Navigate to your project
cd /path/to/your/project

# Create overlay directories
mkdir -p .claude/agents-custom
mkdir -p .claude/agents-override
mkdir -p .claude/profiles

# Add to .gitignore
cat >> .gitignore << 'EOF'

# Claude Flow - Custom Agents
.claude/agents-custom/
.claude/agents-override/
.claude/profiles/*.local.json
EOF

echo "✓ Directory structure created"
```

### 2. Create Your First Profile

```bash
# Copy minimal profile template
cat > .claude/profiles/minimal.json << 'EOF'
{
  "name": "minimal",
  "description": "Essential agents only",
  "agents": {
    "include": ["coder", "reviewer", "tester", "planner"],
    "exclude": ["*-coordinator", "*-manager"]
  },
  "context": {
    "maxAgents": 3,
    "topology": "sequential"
  }
}
EOF

echo "✓ Minimal profile created"
```

### 3. Test the Setup

```bash
# Activate profile (when CLI is ready)
export CLAUDE_FLOW_PROFILE=minimal

# List agents (future command)
# claude-flow agent list

echo "✓ Setup complete!"
```

## 📋 Common Use Cases

### Use Case 1: Create a Custom Agent

```bash
# 1. Create custom agent file
cat > .claude/agents-custom/api-doc-generator.md << 'EOF'
---
name: api-doc-generator
type: documentation
color: "#4CAF50"
description: Generates OpenAPI documentation from code
capabilities:
  - openapi
  - swagger
  - api_documentation
priority: medium
---

# API Documentation Generator

Generate comprehensive API docs from your code...

[Add your custom instructions here]
EOF

# 2. Add to profile
cat > .claude/profiles/backend.json << 'EOF'
{
  "name": "backend",
  "description": "Backend development with API docs",
  "agents": {
    "include": ["coder", "reviewer", "tester", "api-doc-generator"],
    "custom": {
      "api-doc-generator": "agents-custom/api-doc-generator.md"
    }
  }
}
EOF

# 3. Use the agent
export CLAUDE_FLOW_PROFILE=backend
# claude-flow sparc run api-doc-generator "document user API"
```

### Use Case 2: Override an Existing Agent

```bash
# 1. Copy existing agent to override directory
cp .claude/agents/core/coder.md .claude/agents-override/coder.md

# 2. Edit the override
# Open .claude/agents-override/coder.md and customize

# 3. Update profile to use override
cat > .claude/profiles/my-project.json << 'EOF'
{
  "name": "my-project",
  "description": "Project-specific settings",
  "agents": {
    "override": {
      "coder": "agents-override/coder.md"
    }
  }
}
EOF

# 4. Activate
export CLAUDE_FLOW_PROFILE=my-project
```

### Use Case 3: Disable Specific Agents

```bash
# Create profile that excludes consensus agents
cat > .claude/profiles/simple.json << 'EOF'
{
  "name": "simple",
  "description": "No consensus/coordination agents",
  "agents": {
    "exclude": [
      "byzantine-coordinator",
      "raft-manager",
      "gossip-coordinator",
      "quorum-manager",
      "mesh-coordinator",
      "hierarchical-coordinator"
    ]
  },
  "context": {
    "maxAgents": 4
  }
}
EOF

export CLAUDE_FLOW_PROFILE=simple
```

## 🎯 Profile Templates

### Frontend React Profile

```bash
cat > .claude/profiles/frontend.json << 'EOF'
{
  "name": "frontend",
  "description": "React/TypeScript frontend",
  "agents": {
    "include": [
      "coder",
      "reviewer",
      "tester",
      "mobile-dev",
      "api-docs"
    ],
    "exclude": [
      "*-coordinator",
      "ml-developer",
      "dev-backend-*"
    ]
  },
  "context": {
    "framework": "react",
    "language": "typescript",
    "testFramework": "jest"
  }
}
EOF
```

### Backend API Profile

```bash
cat > .claude/profiles/backend.json << 'EOF'
{
  "name": "backend",
  "description": "Node.js API development",
  "agents": {
    "include": [
      "coder",
      "reviewer",
      "tester",
      "dev-backend-api",
      "docs-api-openapi",
      "security-manager"
    ],
    "exclude": [
      "mobile-dev",
      "ml-developer"
    ]
  },
  "context": {
    "framework": "express",
    "language": "typescript",
    "database": "postgresql"
  }
}
EOF
```

## 🔧 Advanced Patterns

### Pattern 1: Profile Inheritance

```bash
# Base profile
cat > .claude/profiles/base.json << 'EOF'
{
  "name": "base",
  "description": "Base configuration",
  "agents": {
    "include": ["coder", "reviewer", "tester", "planner"]
  },
  "context": {
    "maxAgents": 5
  }
}
EOF

# Extended profile
cat > .claude/profiles/api.json << 'EOF'
{
  "name": "api",
  "description": "API development (extends base)",
  "extends": "base",
  "agents": {
    "include": ["dev-backend-api", "docs-api-openapi"]
  },
  "context": {
    "framework": "express"
  }
}
EOF
```

### Pattern 2: Local Overrides (Not Committed)

```bash
# Create personal profile (won't be committed)
cat > .claude/profiles/my-custom.local.json << 'EOF'
{
  "name": "my-custom",
  "description": "My personal settings",
  "agents": {
    "custom": {
      "my-agent": "agents-custom/my-personal-agent.md"
    }
  }
}
EOF

# This file is in .gitignore, so it stays local
```

### Pattern 3: Project-Specific Custom Agents

```bash
# Create project-specific documentation agent
cat > .claude/agents-custom/project-docs.md << 'EOF'
---
name: project-docs
type: documentation
description: Project-specific documentation generator
capabilities:
  - internal_docs
  - api_docs
  - architecture_docs
---

# Project Documentation Agent

You generate documentation following our internal standards:

1. **Architecture Docs**: C4 Model diagrams
2. **API Docs**: OpenAPI 3.0 specs
3. **Code Docs**: JSDoc/TSDoc comments

## Guidelines

- Use company terminology
- Follow branding guidelines
- Include security considerations
- Cross-reference related docs

[Add project-specific rules here]
EOF

# Add to project profile
cat > .claude/profiles/my-project.json << 'EOF'
{
  "name": "my-project",
  "agents": {
    "custom": {
      "project-docs": "agents-custom/project-docs.md"
    }
  }
}
EOF
```

## 📦 Complete Setup Script

Save this as `setup-agent-overlay.sh`:

```bash
#!/bin/bash

# Agent Overlay System Setup Script
set -e

PROJECT_DIR="${1:-.}"
cd "$PROJECT_DIR"

echo "🚀 Setting up Agent Overlay System..."

# 1. Create directories
echo "📁 Creating directory structure..."
mkdir -p .claude/agents-custom
mkdir -p .claude/agents-override
mkdir -p .claude/profiles

# 2. Create .gitignore entries
echo "📝 Updating .gitignore..."
cat >> .gitignore << 'EOF'

# Claude Flow - Agent Overlay System
.claude/agents-custom/
.claude/agents-override/
.claude/profiles/*.local.json
EOF

# 3. Create default profile
echo "⚙️  Creating default profile..."
cat > .claude/profiles/default.json << 'EOF'
{
  "name": "default",
  "description": "Default agent configuration",
  "agents": {
    "exclude": []
  },
  "context": {
    "maxAgents": 5
  }
}
EOF

# 4. Create minimal profile
cat > .claude/profiles/minimal.json << 'EOF'
{
  "name": "minimal",
  "description": "Essential agents only",
  "agents": {
    "include": ["coder", "reviewer", "tester", "planner"],
    "exclude": ["*-coordinator", "*-manager"]
  },
  "context": {
    "maxAgents": 3,
    "topology": "sequential"
  }
}
EOF

# 5. Create README
cat > .claude/README-overlay.md << 'EOF'
# Agent Overlay System

This project uses Claude Flow's Agent Overlay System for customization.

## Structure

- `agents/` - Upstream agents (DO NOT MODIFY)
- `agents-custom/` - Your custom agents
- `agents-override/` - Modified upstream agents
- `profiles/` - Agent loading profiles

## Usage

```bash
# List available profiles
ls .claude/profiles/

# Activate a profile
export CLAUDE_FLOW_PROFILE=minimal

# Create custom agent
cp .claude/templates/custom-agent-template.md .claude/agents-custom/my-agent.md
```

See [docs/AGENT-OVERLAY-SYSTEM.md] for full documentation.
EOF

# 6. Set git skip-worktree (optional)
if git rev-parse --git-dir > /dev/null 2>&1; then
  echo "🔒 Setting git skip-worktree..."
  git update-index --skip-worktree .claude/agents-custom/** 2>/dev/null || true
  git update-index --skip-worktree .claude/agents-override/** 2>/dev/null || true
fi

# 7. Done
echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "  1. Review .claude/profiles/minimal.json"
echo "  2. Create custom agents in .claude/agents-custom/"
echo "  3. Activate profile: export CLAUDE_FLOW_PROFILE=minimal"
echo "  4. See .claude/README-overlay.md for details"
```

Make it executable:

```bash
chmod +x setup-agent-overlay.sh
```

Run it:

```bash
./setup-agent-overlay.sh
```

## 🧪 Testing Your Setup

### Test 1: Verify Directory Structure

```bash
ls -la .claude/
# Should show: agents, agents-custom, agents-override, profiles
```

### Test 2: Verify .gitignore

```bash
git status
# agents-custom/ and agents-override/ should NOT appear
```

### Test 3: Verify Profile Loading (Manual)

```bash
# Check profile syntax
cat .claude/profiles/minimal.json | jq .

# Should output valid JSON
```

### Test 4: Count Agents

```bash
# Count upstream agents
find .claude/agents -name "*.md" -not -name "README.md" | wc -l

# Count custom agents
find .claude/agents-custom -name "*.md" 2>/dev/null | wc -l

# Count overrides
find .claude/agents-override -name "*.md" 2>/dev/null | wc -l
```

## 📚 Next Steps

1. **Read Full Documentation**: `/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow/docs/AGENT-OVERLAY-SYSTEM.md`

2. **Use Templates**:
   - Profile template: `docs/templates/profile-template.json`
   - Agent template: `docs/templates/custom-agent-template.md`

3. **Copy Examples**:
   - Minimal: `docs/examples/profile-minimal.json`
   - Frontend: `docs/examples/profile-frontend-react.json`
   - Backend: `docs/examples/profile-backend-node.json`

4. **View Diagrams**: `docs/diagrams/agent-overlay-architecture.mmd`

## 🐛 Troubleshooting

### Issue: .gitignore not working

```bash
# Check gitignore syntax
cat .gitignore | grep claude

# Force git to re-read
git rm -r --cached .claude/agents-custom/
git rm -r --cached .claude/agents-override/
```

### Issue: Profile not loading

```bash
# Check JSON syntax
cat .claude/profiles/my-profile.json | jq .

# Verify file exists
ls -la .claude/profiles/
```

### Issue: Custom agent not found

```bash
# Check file location
ls -la .claude/agents-custom/my-agent.md

# Verify frontmatter
head -20 .claude/agents-custom/my-agent.md
```

## ✅ Success Checklist

- [ ] Directories created (agents-custom, agents-override, profiles)
- [ ] .gitignore updated
- [ ] Default profile created
- [ ] Minimal profile created
- [ ] README created
- [ ] Templates copied
- [ ] Git skip-worktree set (optional)
- [ ] Tested with sample profile
- [ ] Created first custom agent
- [ ] Documentation reviewed

---

**Ready to customize!** 🎉

Start by creating your first custom agent or profile, then activate it with:

```bash
export CLAUDE_FLOW_PROFILE=your-profile-name
```
