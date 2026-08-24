# Investigation 03: Build & Package Automation

## 🎯 Goal
Create an agent that automates building claude-flow from source, applying vladks customizations, and creating an installable package - optimized for API-free usage.

## 📊 Status
🟡 **In Progress** - Investigation started

## 🔍 Investigation Questions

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

## 📋 Investigation Plan

### Phase 1: Current Build Analysis
- [ ] Read package.json build scripts
- [ ] Identify build tools (tsc, webpack, etc.)
- [ ] Map build process flow
- [ ] Document build outputs
- [ ] Test current build locally

### Phase 2: Customization Points Research
- [ ] Identify where to inject vladks code
- [ ] Research build-time vs runtime approaches
- [ ] Design hybrid strategy
- [ ] Plan patch system architecture
- [ ] Test customization injection

### Phase 3: Package Creation Process
- [ ] Research npm pack vs custom installer
- [ ] Design installable package structure
- [ ] Include MCP server configuration
- [ ] Add installation validation
- [ ] Test package installation

### Phase 4: API-Free Optimization
- [ ] Identify API-dependent features
- [ ] Map MCP servers to API requirements
- [ ] Design minimal build configuration
- [ ] Create API-free profile
- [ ] Test without API keys

### Phase 5: Automation Agent Design
- [ ] Design build automation agent
- [ ] Include all customization steps
- [ ] Add validation and testing
- [ ] Create clear reporting
- [ ] Test end-to-end

## 📁 Investigation Files

- `README.md` - This file (investigation overview)
- `notes.md` - Research findings and observations
- `build-process.md` - Current build system documentation
- `customization-points.md` - Where to inject vladks code
- `package-creation.md` - How to create installable package
- `api-optimization.md` - API-free build configuration

## 🎯 End Goal

Create: `vladks/agents/build-and-package.md`

An agent that can be invoked to build and package the fork:
```bash
# User runs:
claude code "use build-and-package to create vladks build"

# Agent automatically:
# 1. Validates environment (node, npm versions)
# 2. Installs dependencies
# 3. Applies vladks patches (from vladks-enhancements.md)
# 4. Runs build process
# 5. Includes vladks/features/
# 6. Optimizes for API-free usage
# 7. Creates installable package
# 8. Tests package
# 9. Provides installation instructions
# 10. Reports build metrics
```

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

### 2025-10-08
- ✨ Created investigation directory
- 📋 Defined investigation questions
- 🎯 Outlined investigation plan
- 🔜 Next: Analyze package.json build scripts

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
