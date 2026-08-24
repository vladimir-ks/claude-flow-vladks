# vladks/ - Production Enhancements Index

This directory contains production-ready enhancements to claude-flow for the vladks fork.

**Status**: 🟢 Ready for use
**Fork**: [vladimir-ks/claude-flow-vladks](https://github.com/vladimir-ks/claude-flow-vladks)
**Upstream**: [ruvnet/claude-flow](https://github.com/ruvnet/claude-flow)
**Last Updated**: 2025-10-08

---

## 📁 Directory Structure

```
vladks/
├── agents/          # Custom agent definitions (1 agent)
├── features/        # Implemented enhancements (2 features)
│   ├── 01-local-build-installation/
│   └── 02-mcp-profile-system/
├── docs/            # Final documentation (3 guides)
├── CLAUDE.md        # Rules for this directory
└── README.md        # This file
```

---

## 🤖 Custom Agents (1)

- [`install-local-build.md`](./agents/install-local-build.md) — installs and validates a local fork build.

---

## ⚡ Features (2)

### 01-local-build-installation
**Status**: ✅ Production Ready
**Location**: `vladks/features/01-local-build-installation/`

Provides the tested workflow, agent contract, user guide, and troubleshooting material for installing a local fork build.

### 02-mcp-profile-system
**Status**: 📋 Specification Complete
**Location**: `vladks/features/02-mcp-profile-system/`
**Based on**: [Investigation 07](../vladks-drafts/questions/07-mcp-context-mystery/)

**Quick Summary**:
Enable 60-89% context reduction in claude-flow through profile-based MCP configuration.

**Key Deliverables**:
- ✅ 30+ ready-to-use profiles
- ✅ Complete technical specification
- ✅ 40-60 hour implementation roadmap
- ✅ Comprehensive user guide

**Immediate Action**:
```json
// Edit .claude/settings.json
{
  "enabledMcpjsonServers": ["claude-flow"]
}
// Result: 60% context savings (80k tokens) immediately!
```

**Documentation**:
- [README.md](./features/02-mcp-profile-system/README.md) - Feature overview
- [SPECIFICATION.md](./features/02-mcp-profile-system/SPECIFICATION.md) - Technical details
- [PROFILES.md](./features/02-mcp-profile-system/PROFILES.md) - 30+ configurations
- [IMPLEMENTATION.md](./features/02-mcp-profile-system/IMPLEMENTATION.md) - Development roadmap
- [USAGE.md](./features/02-mcp-profile-system/USAGE.md) - User guide

---

## 📚 Documentation (3)

- [Installing a local build](./docs/installing-local-build.md)
- [Local install quick reference](./docs/local-install-quickref.md)
- [Troubleshooting local installation](./docs/troubleshooting-local-install.md)

---

## 🚀 Quick Start

### Using Custom Agents
```bash
# Agents in vladks/agents/ are automatically available
# No additional configuration needed
```

### Using Features
```bash
# Features are documented in their respective directories
# See vladks/features/[feature-name]/README.md
```

---

## 🔄 Workflow

### From Draft to Production
When moving features from `vladks-drafts/` to `vladks/`:

1. Complete testing
2. Finish documentation
3. Verify upstream compatibility
4. Move files to vladks/
5. Update this README
6. Commit and push to fork

See `vladks/CLAUDE.md` for detailed rules.

---

## 🔗 Related Directories

- **vladks-drafts/**: Work in progress, experiments, research (local only)
- **workspace/**: Scratch space for experiments (local only)
- **.claude/agents/**: Upstream agents (read-only)
- **src/**: Upstream source code (read-only)

---

## 📋 Changelog

### 2025-10-08
- ✨ Created vladks/ directory structure
- 📝 Established production workflow
- 🎯 Ready for first enhancements
- 📊 Added MCP Profile System feature (02-mcp-profile-system)
  - 5 comprehensive documentation files
  - 30+ ready-to-use profiles
  - 60-89% context savings potential
  - Level 1 (server control) immediately usable
  - Level 2 (tool groups) specification complete

---

## 💡 Contributing

This is a personal fork. Changes here represent enhancements to claude-flow for vladks use cases.

To propose changes:
1. Create investigation in `vladks-drafts/questions/`
2. Experiment in `vladks-drafts/experiments/`
3. Document in `vladks-drafts/research/`
4. Implement in `vladks-drafts/`
5. Test thoroughly
6. Move to `vladks/` when production-ready
7. Update this README

---

**Built on top of claude-flow by [rUv](https://github.com/ruvnet)**
**Fork maintained by [vladks](https://github.com/vladimir-ks)**
