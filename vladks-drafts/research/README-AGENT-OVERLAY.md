# Agent Overlay System Documentation

Complete documentation suite for the Claude Flow Agent Overlay System.

## 📚 What is the Agent Overlay System?

The Agent Overlay System allows you to customize claude-flow agents per-project without modifying the core repository. You can:

- ✅ Create custom agents specific to your workflow
- ✅ Override existing agents with project-specific versions
- ✅ Disable agents you don't need
- ✅ Create reusable profiles for different project types
- ✅ Share profiles with your team while keeping personal agents private
- ✅ Pull upstream updates without conflicts

## 🚀 Quick Navigation

### Start Here (5 minutes)

1. **[AGENT-OVERLAY-INDEX.md](./AGENT-OVERLAY-INDEX.md)** - Complete file index and navigation guide
2. **[AGENT-OVERLAY-QUICKSTART.md](./AGENT-OVERLAY-QUICKSTART.md)** - Get started in 5 minutes
3. **[AGENT-OVERLAY-CHEATSHEET.md](./AGENT-OVERLAY-CHEATSHEET.md)** - Quick reference commands

### For Implementation (1 hour)

4. **[AGENT-OVERLAY-SUMMARY.md](./AGENT-OVERLAY-SUMMARY.md)** - Executive overview and deliverables
5. **[AGENT-OVERLAY-SYSTEM.md](./AGENT-OVERLAY-SYSTEM.md)** - Complete specification (30 min read)
6. **[AGENT-OVERLAY-ROADMAP.md](./AGENT-OVERLAY-ROADMAP.md)** - Implementation roadmap
7. **[diagrams/agent-overlay-architecture.mmd](./diagrams/agent-overlay-architecture.mmd)** - Visual architecture

### Templates & Examples

8. **[templates/profile-template.json](./templates/profile-template.json)** - Profile template
9. **[templates/custom-agent-template.md](./templates/custom-agent-template.md)** - Agent template
10. **[examples/](./examples/)** - 5 ready-to-use profile examples

### Automation

11. **[../scripts/setup-agent-overlay.sh](../scripts/setup-agent-overlay.sh)** - One-command setup

## 📋 Documents by Audience

### 👥 For All Users

- **Getting Started**: [AGENT-OVERLAY-QUICKSTART.md](./AGENT-OVERLAY-QUICKSTART.md)
- **Quick Reference**: [AGENT-OVERLAY-CHEATSHEET.md](./AGENT-OVERLAY-CHEATSHEET.md)
- **File Index**: [AGENT-OVERLAY-INDEX.md](./AGENT-OVERLAY-INDEX.md)

### 💻 For Developers

- **Architecture**: [AGENT-OVERLAY-SYSTEM.md](./AGENT-OVERLAY-SYSTEM.md)
- **Implementation**: [AGENT-OVERLAY-ROADMAP.md](./AGENT-OVERLAY-ROADMAP.md)
- **Diagrams**: [diagrams/agent-overlay-architecture.mmd](./diagrams/agent-overlay-architecture.mmd)

### 📊 For Stakeholders

- **Overview**: [AGENT-OVERLAY-SUMMARY.md](./AGENT-OVERLAY-SUMMARY.md)
- **Timeline**: [AGENT-OVERLAY-ROADMAP.md](./AGENT-OVERLAY-ROADMAP.md)

### 🎨 For Template Users

- **Profiles**: [templates/profile-template.json](./templates/profile-template.json)
- **Agents**: [templates/custom-agent-template.md](./templates/custom-agent-template.md)
- **Examples**: [examples/](./examples/)

## 🎯 Common Tasks

### I want to create a custom agent

```bash
# 1. Copy template
cp docs/templates/custom-agent-template.md .claude/agents-custom/my-agent.md

# 2. Edit agent definition
vim .claude/agents-custom/my-agent.md

# 3. Use it
export CLAUDE_FLOW_PROFILE=my-profile
```

**See**: [AGENT-OVERLAY-QUICKSTART.md#custom-agents](./AGENT-OVERLAY-QUICKSTART.md)

### I want to override an existing agent

```bash
# 1. Copy agent to override directory
cp .claude/agents/core/coder.md .claude/agents-override/coder.md

# 2. Modify as needed
vim .claude/agents-override/coder.md

# 3. It's automatically used
```

**See**: [AGENT-OVERLAY-QUICKSTART.md#override-agent](./AGENT-OVERLAY-QUICKSTART.md)

### I want to create a profile for my project

```bash
# 1. Copy template
cp docs/templates/profile-template.json .claude/profiles/my-project.json

# 2. Edit profile
vim .claude/profiles/my-project.json

# 3. Activate it
export CLAUDE_FLOW_PROFILE=my-project
```

**See**: [examples/](./examples/) for ready-to-use profiles

### I want to disable specific agents

```bash
# Create profile with exclusions
cat > .claude/profiles/minimal.json << 'EOF'
{
  "agents": {
    "exclude": ["*-coordinator", "*-manager"]
  }
}
EOF

# Activate
export CLAUDE_FLOW_PROFILE=minimal
```

**See**: [AGENT-OVERLAY-CHEATSHEET.md#disable-agents](./AGENT-OVERLAY-CHEATSHEET.md)

## 📖 Reading Order

### New Users (15 minutes)

```
1. AGENT-OVERLAY-QUICKSTART.md     (5 min)  - Setup & basics
2. AGENT-OVERLAY-CHEATSHEET.md      (3 min)  - Commands
3. examples/profile-minimal.json    (2 min)  - Example
4. Run: ./scripts/setup-agent-overlay.sh     - Setup
```

### Contributors (75 minutes)

```
1. AGENT-OVERLAY-SUMMARY.md        (10 min) - Overview
2. AGENT-OVERLAY-SYSTEM.md         (30 min) - Full spec
3. diagrams/agent-overlay-architecture.mmd   (5 min)
4. AGENT-OVERLAY-ROADMAP.md        (15 min) - Tasks
5. templates/ + examples/          (15 min) - Study
```

### Decision Makers (25 minutes)

```
1. AGENT-OVERLAY-SUMMARY.md        (10 min) - Overview
2. AGENT-OVERLAY-ROADMAP.md        (10 min) - Timeline
3. diagrams/agent-overlay-architecture.mmd   (5 min)
```

## 🏗️ Architecture at a Glance

### Directory Structure

```
.claude/
├── agents/              # 🔒 Upstream (don't modify)
├── agents-custom/       # ✏️  Your custom agents
├── agents-override/     # 🔧 Modified agents
└── profiles/            # 📋 Agent configurations
```

### Loading Priority

```
1. Override  (.claude/agents-override/)  ← Highest
2. Custom    (.claude/agents-custom/)    ← Medium
3. Upstream  (.claude/agents/)           ← Lowest
4. Filter    (profile include/exclude)   ← Applied
```

### Profile Structure

```json
{
  "name": "my-profile",
  "agents": {
    "include": ["coder", "tester"],
    "exclude": ["*-coordinator"],
    "override": { "coder": "agents-override/coder.md" },
    "custom": { "my-agent": "agents-custom/my-agent.md" }
  }
}
```

## 📊 Complete File List

### Documentation (6 files - ~82KB)

| File | Size | Purpose |
|------|------|---------|
| AGENT-OVERLAY-SYSTEM.md | 31KB | Complete specification |
| AGENT-OVERLAY-ROADMAP.md | 16KB | Implementation plan |
| AGENT-OVERLAY-SUMMARY.md | 15KB | Executive summary |
| AGENT-OVERLAY-QUICKSTART.md | 11KB | Quick start guide |
| AGENT-OVERLAY-INDEX.md | 11KB | File index |
| AGENT-OVERLAY-CHEATSHEET.md | 7.7KB | Quick reference |

### Visual (1 file - 6 diagrams)

| File | Content |
|------|---------|
| diagrams/agent-overlay-architecture.mmd | Loading flow, directory structure, sequence diagram, creation workflow, distribution chart, timeline |

### Templates (2 files - ~5KB)

| File | Purpose |
|------|---------|
| templates/profile-template.json | Profile template |
| templates/custom-agent-template.md | Agent template |

### Examples (5 files - ~6KB)

| File | Use Case |
|------|----------|
| examples/profile-minimal.json | 4 essential agents |
| examples/profile-frontend-react.json | React/TypeScript |
| examples/profile-backend-node.json | Node.js API |
| examples/profile-data-science.json | Python/ML |
| examples/profile-fullstack.json | Full-stack |

### Scripts (1 file - ~9KB)

| File | Purpose |
|------|---------|
| ../scripts/setup-agent-overlay.sh | Automated setup |

## 🔗 Quick Links

### Primary Documents

- 📖 [Complete Index](./AGENT-OVERLAY-INDEX.md)
- 🚀 [Quick Start](./AGENT-OVERLAY-QUICKSTART.md)
- 📊 [Summary](./AGENT-OVERLAY-SUMMARY.md)
- 📘 [Full Specification](./AGENT-OVERLAY-SYSTEM.md)
- 🗺️ [Roadmap](./AGENT-OVERLAY-ROADMAP.md)
- 📝 [Cheat Sheet](./AGENT-OVERLAY-CHEATSHEET.md)

### Supporting Materials

- 🎨 [Profile Template](./templates/profile-template.json)
- 🤖 [Agent Template](./templates/custom-agent-template.md)
- 📁 [Examples Directory](./examples/)
- 🖼️ [Architecture Diagrams](./diagrams/agent-overlay-architecture.mmd)
- 🔧 [Setup Script](../scripts/setup-agent-overlay.sh)

### External Resources

- 📚 [Main README](../README.md)
- 🔍 [Current Agent Loader](../src/agents/agent-loader.ts)
- 📋 [Agent Types](../src/constants/agent-types.ts)

## ⚡ Quick Commands

### Setup

```bash
# Automated setup
./scripts/setup-agent-overlay.sh

# Manual setup
mkdir -p .claude/{agents-custom,agents-override,profiles}
```

### Profile Management

```bash
# List profiles
ls .claude/profiles/

# Activate profile
export CLAUDE_FLOW_PROFILE=minimal

# Create from template
cp docs/templates/profile-template.json .claude/profiles/my-profile.json
```

### Agent Management

```bash
# Create custom agent
cp docs/templates/custom-agent-template.md .claude/agents-custom/my-agent.md

# Override agent
cp .claude/agents/core/coder.md .claude/agents-override/coder.md

# List agents (future)
claude-flow agent list
```

## 📈 Status

| Phase | Status | Progress |
|-------|--------|----------|
| Documentation | ✅ Complete | 100% |
| Templates | ✅ Complete | 100% |
| Examples | ✅ Complete | 100% |
| Automation | ✅ Complete | 100% |
| Implementation | 🔲 Planned | 0% |
| Testing | 🔲 Planned | 0% |
| Release | 🔲 Planned | 0% |

**Current Phase**: Design Complete ✅

## 🎉 What's Next?

1. **Review** design documents
2. **Approve** architecture
3. **Create** GitHub issues from roadmap
4. **Implement** `agent-loader-v2.ts`
5. **Test** thoroughly
6. **Release** v3.0.0

## 💡 Tips

- Start with the **Index** ([AGENT-OVERLAY-INDEX.md](./AGENT-OVERLAY-INDEX.md))
- Use the **Quick Start** for setup ([AGENT-OVERLAY-QUICKSTART.md](./AGENT-OVERLAY-QUICKSTART.md))
- Reference the **Cheat Sheet** daily ([AGENT-OVERLAY-CHEATSHEET.md](./AGENT-OVERLAY-CHEATSHEET.md))
- Copy from **Examples** ([examples/](./examples/))
- Run the **Setup Script** ([../scripts/setup-agent-overlay.sh](../scripts/setup-agent-overlay.sh))

---

**Documentation Suite Version**: 1.0.0
**Last Updated**: 2024-01-20
**Status**: Complete & Ready for Implementation ✅

**Need Help?** Start with [AGENT-OVERLAY-INDEX.md](./AGENT-OVERLAY-INDEX.md)
