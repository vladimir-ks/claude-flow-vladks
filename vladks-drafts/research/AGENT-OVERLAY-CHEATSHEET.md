# Agent Overlay System - Cheat Sheet

Quick reference for the most common operations.

## 🚀 Setup (One-Time)

```bash
# Automated setup
./scripts/setup-agent-overlay.sh

# Manual setup
mkdir -p .claude/{agents-custom,agents-override,profiles}
```

## 📋 Profile Management

### List Profiles
```bash
ls .claude/profiles/
```

### Activate Profile
```bash
export CLAUDE_FLOW_PROFILE=minimal
```

### Create New Profile
```bash
cat > .claude/profiles/my-profile.json << 'EOF'
{
  "name": "my-profile",
  "description": "My custom profile",
  "agents": {
    "include": ["coder", "reviewer", "tester"]
  }
}
EOF
```

### Show Profile Agents
```bash
# Future command
claude-flow profile show minimal
```

## 🤖 Custom Agents

### Create Custom Agent
```bash
# Copy template
cp docs/templates/custom-agent-template.md \
   .claude/agents-custom/my-agent.md

# Edit agent
vim .claude/agents-custom/my-agent.md

# Add to profile
cat > .claude/profiles/my-profile.json << 'EOF'
{
  "agents": {
    "custom": {
      "my-agent": "agents-custom/my-agent.md"
    }
  }
}
EOF
```

### Minimal Agent Template
```markdown
---
name: my-agent
type: specialized
description: What this agent does
capabilities:
  - capability1
  - capability2
---

# My Agent

You are a specialized agent that...
```

## 🔄 Override Agents

### Override Existing Agent
```bash
# Copy to override directory
cp .claude/agents/core/coder.md \
   .claude/agents-override/coder.md

# Edit as needed
vim .claude/agents-override/coder.md

# It's automatically used (no profile change needed)
```

### Check Override Source
```bash
# Future command
claude-flow agent list --show-source

# Output shows: core, custom, or override
```

## 🎯 Profile Patterns

### Minimal Profile
```json
{
  "agents": {
    "include": ["coder", "reviewer", "tester", "planner"]
  }
}
```

### Exclude Pattern (Wildcards)
```json
{
  "agents": {
    "exclude": ["*-coordinator", "*-manager", "byzantine-*"]
  }
}
```

### Combined Include/Exclude
```json
{
  "agents": {
    "include": ["coder", "*-developer"],
    "exclude": ["ml-developer"]
  }
}
```

### Profile Inheritance
```json
{
  "name": "frontend",
  "extends": "base",
  "agents": {
    "include": ["mobile-dev"]
  }
}
```

## 🔍 Common Workflows

### Workflow 1: Simple Project
```bash
# Use minimal profile
export CLAUDE_FLOW_PROFILE=minimal

# Only loads: coder, reviewer, tester, planner
```

### Workflow 2: Frontend Development
```bash
# Activate frontend profile
export CLAUDE_FLOW_PROFILE=frontend

# Loads React-specific agents
```

### Workflow 3: Backend API
```bash
# Activate backend profile
export CLAUDE_FLOW_PROFILE=backend

# Loads API + docs + security agents
```

### Workflow 4: Custom Agent for Project
```bash
# Create custom agent
cat > .claude/agents-custom/project-docs.md << 'EOF'
---
name: project-docs
description: Project documentation generator
---

Generate docs using our internal standards...
EOF

# Add to profile
{
  "agents": {
    "custom": {
      "project-docs": "agents-custom/project-docs.md"
    }
  }
}
```

## 📦 Quick Profile Examples

### Frontend React
```json
{
  "name": "frontend",
  "agents": {
    "include": ["coder", "reviewer", "tester", "mobile-dev"],
    "exclude": ["*-coordinator", "ml-developer"]
  },
  "context": {
    "framework": "react",
    "language": "typescript"
  }
}
```

### Backend Node
```json
{
  "name": "backend",
  "agents": {
    "include": [
      "coder", "reviewer", "tester",
      "dev-backend-api", "docs-api-openapi", "security-manager"
    ],
    "exclude": ["mobile-*", "ml-*"]
  },
  "context": {
    "framework": "express",
    "database": "postgresql"
  }
}
```

### Data Science
```json
{
  "name": "data-science",
  "agents": {
    "include": [
      "researcher", "coder", "ml-developer",
      "code-analyzer", "tester"
    ],
    "exclude": ["*-coordinator", "mobile-*", "github-*"]
  },
  "context": {
    "language": "python",
    "frameworks": ["pytorch", "tensorflow"]
  }
}
```

## 🔐 Git Configuration

### .gitignore Entries
```bash
# Add to .gitignore
.claude/agents-custom/
.claude/agents-override/
.claude/profiles/*.local.json
```

### Skip-Worktree (Extra Protection)
```bash
# Prevent accidental commits
git update-index --skip-worktree .claude/agents-custom/**
git update-index --skip-worktree .claude/agents-override/**
```

### What to Commit
```
✅ Commit:
  - .claude/profiles/*.json (team profiles)
  - .claude/README-overlay.md

❌ Don't Commit:
  - .claude/agents-custom/ (personal agents)
  - .claude/agents-override/ (personal mods)
  - .claude/profiles/*.local.json (personal profiles)
```

## 🧪 Testing

### Verify Setup
```bash
# Check directories
ls -la .claude/

# Check profiles
ls .claude/profiles/

# Validate profile JSON
cat .claude/profiles/minimal.json | jq .
```

### Count Agents
```bash
# Upstream agents
find .claude/agents -name "*.md" -not -name "README.md" | wc -l

# Custom agents
find .claude/agents-custom -name "*.md" 2>/dev/null | wc -l

# Overrides
find .claude/agents-override -name "*.md" 2>/dev/null | wc -l
```

## 🐛 Troubleshooting

### Profile Not Loading
```bash
# Check syntax
cat .claude/profiles/my-profile.json | jq .

# Verify environment
echo $CLAUDE_FLOW_PROFILE

# Check file exists
ls -la .claude/profiles/
```

### Custom Agent Not Found
```bash
# Verify location
ls -la .claude/agents-custom/my-agent.md

# Check frontmatter
head -20 .claude/agents-custom/my-agent.md

# Validate YAML
grep -A 10 "^---" .claude/agents-custom/my-agent.md
```

### Override Not Working
```bash
# Check file exists
ls -la .claude/agents-override/coder.md

# Compare with original
diff .claude/agents/core/coder.md .claude/agents-override/coder.md

# Enable debug (future)
CLAUDE_FLOW_DEBUG=true claude-flow agent list
```

## 📊 Environment Variables

```bash
# Set profile
export CLAUDE_FLOW_PROFILE=minimal

# One-off profile
CLAUDE_FLOW_PROFILE=backend claude-flow sparc run coder "task"

# Local profile
CLAUDE_FLOW_PROFILE=my-custom.local claude-flow agent list

# Debug mode (future)
CLAUDE_FLOW_DEBUG=true claude-flow profile activate minimal
```

## 📱 Package.json Scripts

```json
{
  "scripts": {
    "dev:frontend": "CLAUDE_FLOW_PROFILE=frontend claude-flow sparc run",
    "dev:backend": "CLAUDE_FLOW_PROFILE=backend claude-flow sparc run",
    "dev:minimal": "CLAUDE_FLOW_PROFILE=minimal claude-flow sparc run",
    "agents:list": "claude-flow agent list",
    "agents:custom": "claude-flow agent list --custom",
    "profile:activate": "claude-flow profile activate $npm_config_name"
  }
}
```

Usage:
```bash
npm run dev:frontend
npm run profile:activate --name=backend
```

## 🎨 Directory Structure at a Glance

```
.claude/
├── agents/              # 🔒 Upstream (don't touch)
├── agents-custom/       # ✏️  Your custom agents
├── agents-override/     # 🔧 Modified agents
└── profiles/            # 📋 Profiles (commit these)
```

## 🔗 Quick Links

- **Full Docs**: [`docs/AGENT-OVERLAY-SYSTEM.md`](./AGENT-OVERLAY-SYSTEM.md)
- **Quick Start**: [`docs/AGENT-OVERLAY-QUICKSTART.md`](./AGENT-OVERLAY-QUICKSTART.md)
- **Summary**: [`docs/AGENT-OVERLAY-SUMMARY.md`](./AGENT-OVERLAY-SUMMARY.md)
- **Templates**: [`docs/templates/`](./templates/)
- **Examples**: [`docs/examples/`](./examples/)
- **Setup Script**: [`scripts/setup-agent-overlay.sh`](../scripts/setup-agent-overlay.sh)

## 💡 Pro Tips

1. **Start Small**: Use `minimal` profile first
2. **Copy Templates**: Don't create from scratch
3. **Test Profiles**: Validate JSON with `jq`
4. **Version Profiles**: Commit profile changes
5. **Document Custom Agents**: Add clear descriptions
6. **Use Wildcards**: `*-coordinator` excludes all coordinators
7. **Local Experiments**: Use `*.local.json` profiles
8. **Share Wisely**: Only commit team-wide profiles

---

**Quick Reference Version**: 1.0.0
**Last Updated**: 2024-01-20
