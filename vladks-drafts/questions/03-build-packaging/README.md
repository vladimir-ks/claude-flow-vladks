# Investigation 03: Build & Package Automation

## 🎯 Goal
Create an agent that automates building claude-flow from source, applying vladks customizations, and creating an installable package - optimized for API-free usage.

## 📊 Status
🟢 **Extended Research Plan Created** - Ready to execute Phase 1

**See**: `EXTENDED-RESEARCH-PLAN.md` for comprehensive research strategy

## 🎯 Evolution

**Original Goal**: Build automation agent for creating installable packages

**Extended Goal**: Complete **Extension Development System** covering:
- Zero-modification extension patterns (agents, commands, hooks, MCP, settings)
- Comprehensive documentation of all extension points
- Robust upstream sync strategies
- Profile-based context optimization
- Production-ready templates and decision matrices

## 🔍 Investigation Questions (Expanded from 4 to 7 Areas)

### Primary Questions
1. **How does the current build process work?**
   - What build tools are used? (TypeScript, Webpack, Rollup?)
   - What are the build outputs?
   - How long does build take?
   - What dependencies are needed?

2. **Where can vladks customizations be injected?**
   - Build-time patches (modify src/ before build)
   - Runtime overrides (load vladks/ at runtime)
   - Hybrid approach (both)
   - Which is most maintainable?

3. **How to create an installable package?**
   - npm pack?
   - Direct installation from directory?
   - Custom installer script?
   - What about MCP server setup?

4. **How to optimize for API-free usage?**
   - Which features require paid Claude API?
   - Which MCP servers need API keys?
   - How to disable/remove API-dependent features?
   - Minimal build configuration

## 📋 Extended Investigation Plan

**See `EXTENDED-RESEARCH-PLAN.md` for complete details (2600 lines)**

### Phase 1: Source Code Archaeology (8-12 hours)
- [ ] Agent Loading System (`agent-loader.ts`) - 2h
- [ ] Command Discovery System - 1.5h
- [ ] Hooks Execution System (`hook.ts`) - 2h
- [ ] MCP Integration System - 2h
- [ ] Configuration Hierarchy (`config.ts`) - 1.5h
- [ ] Build Pipeline Analysis - 1h

### Phase 2: Pattern Discovery & Synthesis (6-8 hours)
- [ ] Extension Pattern Catalog - 3h
- [ ] Maintenance Strategy Design - 2h
- [ ] Decision Matrices Creation - 1.5h
- [ ] Anti-Pattern Documentation - 0.5h

### Phase 3: Template & Tool Creation (4-6 hours)
- [ ] Agent Templates (with frontmatter schema) - 1.5h
- [ ] Command Templates - 1h
- [ ] Hook Extension Templates - 1h
- [ ] Profile Templates (JSON schema) - 1h
- [ ] Build Patch Templates - 0.5h

### Phase 4: Documentation Synthesis (8-10 hours)
- [ ] EXTENSION-DEVELOPMENT-GUIDE.md structure - 1h
- [ ] Part 1: Architecture Overview - 1.5h
- [ ] Part 2: Zero-Modification Extensions - 2.5h
- [ ] Part 3: Code Modification Patterns - 1h
- [ ] Part 4: Profile-Based Architecture - 1.5h
- [ ] Part 5: Build & Package Process - 1h
- [ ] Part 6: Maintenance Playbook - 1h
- [ ] Part 7: Troubleshooting - 0.5h

### Phase 5: Validation & Testing (6-8 hours) ⭐ NEW
- [ ] Template Validation (test all templates) - 2h
- [ ] Pattern Testing (measure maintenance cost) - 2h
- [ ] Upstream Compatibility Testing - 1.5h
- [ ] Documentation Review - 1h
- [ ] Peer Review - 0.5h

## 📁 Investigation Files

### Planning
- `README.md` - This file (investigation overview)
- `RESEARCH_PLAN.md` - Original research plan (v1.0)
- `EXTENDED-RESEARCH-PLAN.md` ⭐ - Complete extended plan (v2.0, 2600 lines)
- `notes.md` - Research findings and observations

### Research Documentation (Will be created)
```
research/
├── agent-system-architecture.md (500 lines)
├── command-system-architecture.md (400 lines)
├── hooks-system-complete.md (600 lines)
├── mcp-tools-architecture.md (500 lines)
├── settings-hierarchy-complete.md (500 lines)
├── profile-system-specification.md (800 lines)
├── build-system-complete.md (500 lines)
├── zero-modification-patterns.md (700 lines)
├── upstream-sync-patterns.md (500 lines)
└── [9 more files] (~3300 lines)
```

### Templates (Will be created)
```
templates/
├── agent-template.md
├── command-template.md
├── hook-extension-example.sh
├── profile-*.json (4 profiles)
├── build-patch-template.sh
└── [8 more templates]
```

### Primary Deliverable (Will be created)
- `EXTENSION-DEVELOPMENT-GUIDE.md` ⭐ - Complete extension reference (~2000 lines)

## 🎯 End Goals (Expanded)

### Primary Deliverable
**EXTENSION-DEVELOPMENT-GUIDE.md** (~2000 lines)
- Complete reference for extending claude-flow
- Zero-modification patterns (agents, commands, hooks, MCP, settings)
- Build & package automation
- Upstream sync strategies
- Profile-based optimization
- Troubleshooting cookbook

### Production Outputs
1. **`vladks/agents/build-and-package.md`** - Automation agent
   ```bash
   # User invokes agent:
   claude code "use build-and-package to create vladks build"

   # Agent automatically:
   # 1. Validates environment
   # 2. Installs dependencies
   # 3. Applies vladks patches
   # 4. Runs build (SWC → dist/)
   # 5. Includes vladks/features/
   # 6. Optimizes per profile
   # 7. Creates installable package
   # 8. Tests package
   # 9. Provides installation instructions
   # 10. Reports build metrics
   ```

2. **`vladks/features/profile-system/`** - Profile implementation
3. **`vladks/features/extension-patterns/`** - Reusable pattern library

### Supporting Documentation
- 18 research documents (~8300 lines total)
- 13 production-ready templates
- 4 validation reports
- Complete decision matrices

## 🌟 Key Features

### Must Have
- [x] Build from source
- [x] Apply vladks customizations
- [x] Include vladks/features/
- [x] Create installable package
- [x] Optimize for API-free usage
- [x] Validate build output
- [x] Test package installation

### Nice to Have
- [ ] Build caching for speed
- [ ] Incremental builds
- [ ] Multiple build profiles (minimal, full)
- [ ] Build size optimization
- [ ] Performance benchmarking
- [ ] Automated changelog generation

## 🔗 Related Documentation

- package.json (build scripts)
- vladks-enhancements.md (customizations to apply)
- README.md (current installation instructions)
- Build tool configs (tsconfig.json, webpack.config.js, etc.)

## 📝 Progress Log

### 2025-10-08 (Extended Research Plan)
- ✨ Created extended research plan (EXTENDED-RESEARCH-PLAN.md)
- 🎯 Expanded scope: Build automation → Extension Development System
- 📚 Defined 7 research areas (up from 4)
- 📋 Created 5-phase research methodology (37-51 hours)
- 🎪 Primary deliverable: EXTENSION-DEVELOPMENT-GUIDE.md (~2000 lines)
- 📊 Expected outputs: 18 research docs (~8300 lines) + 13 templates
- ⏱️ Timeline: 5-7 full work days
- 🔜 Next: Begin Phase 1, Task 1.1 (Agent Loading System)

### 2025-10-08 (Initial)
- ✨ Created investigation directory
- 📋 Defined initial investigation questions
- 🎯 Outlined original investigation plan (v1.0)
- 📝 Created RESEARCH_PLAN.md

## 💡 Key Design Principles

1. **Hybrid Customization**: Use both build-time patches and runtime overrides
2. **API-Free First**: Default build works without any API keys
3. **Fast Builds**: Optimize for development speed
4. **Maintainable**: Easy to update when upstream changes
5. **Validated**: Always test package before distribution

## ⚠️ Build Considerations

### Build Types Needed
- **Development**: Fast, includes source maps, not optimized
- **Production**: Optimized, minified, no source maps
- **Minimal**: API-free, essential features only
- **Full**: Everything enabled (for testing)

### Customization Strategies

#### Build-Time Patches
**When to use**:
- Modifying core functionality
- Performance optimizations
- Removing unused code

**Example**:
```bash
# Before build, patch file
cp vladks/patches/config.ts src/core/config.ts
npm run build
```

#### Runtime Overrides
**When to use**:
- Agent customizations
- Profile system
- Feature toggles

**Example**:
```javascript
// At runtime, load vladks version if exists
const agent = loadAgent('coder') ||
              loadAgent('vladks/agents/coder') ||
              loadDefault('coder');
```

### Package Structure
```
claude-flow-vladks-v2.5.0/
├── bin/              # Executables
├── dist/             # Built files
├── vladks/           # vladks features
│   ├── agents/
│   ├── features/
│   └── profiles/
├── package.json      # With vladks version
└── README.md         # vladks installation guide
```

## ✅ Success Criteria

- [ ] Can build from source without errors
- [ ] vladks customizations applied correctly
- [ ] Package installs in another project
- [ ] MCP server configures automatically
- [ ] Works without any API keys
- [ ] All tests pass
- [ ] Build time < 5 minutes
- [ ] Package size reasonable

## 🎯 Optimization Targets

### API-Free Build
- Remove API-dependent MCP servers
- Disable cloud features (Flow Nexus)
- Local-only operation
- File-based memory (no cloud storage)

### Minimal Build
- Core agents only
- Basic commands only
- No neural features
- No consensus protocols
- Essential functionality only

### Size Optimization
- Tree-shaking unused code
- Minification
- Remove dev dependencies
- Compress assets

---

**Investigation Owner**: vladks
**Start Date**: 2025-10-08
**Target Completion**: TBD
**Priority**: High (Priority 2 overall)
