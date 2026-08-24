# Investigation 03: Build & Package Automation - Research Plan

**Status**: 📋 Planning Complete - Ready for Research
**Created**: 2025-10-08
**Investigation Owner**: vladks
**Priority**: High (Priority 2)

---

## Executive Summary

**Goal**: Create an agent that automates building claude-flow from source, applying vladks customizations, and creating installable packages - optimized for API-free usage.

**End Deliverable**: `vladks/agents/build-and-package.md` + supporting feature documentation

**Success Pattern**: Following Investigation 01 model with compressed, table-driven documentation.

---

## Research Questions to Answer

### 1. Build System Architecture
**Questions**:
- What build tools are used? (TypeScript, SWC, Webpack, Rollup?)
- What is the complete build workflow?
- What are all build outputs and their purposes?
- How long does build take? How to optimize?
- What are build dependencies?

**Research Methodology**:
- [ ] Read and analyze `package.json` scripts
- [ ] Trace build process execution
- [ ] Identify build tools and configurations
- [ ] Map input files → output files
- [ ] Measure build time and bottlenecks

**Expected Findings**:
- Build tool chain diagram
- Build script documentation
- Build output manifest
- Performance benchmarks
- Optimization opportunities

---

### 2. Customization Injection Points
**Questions**:
- Where can vladks code be injected?
- Build-time patches vs runtime overrides - which for what?
- How to maintain customizations across upstream updates?
- What's the hybrid strategy?
- How to version customizations?

**Research Methodology**:
- [ ] Identify code modification points
- [ ] Test build-time patching
- [ ] Test runtime override loading
- [ ] Design hybrid approach
- [ ] Create patch management system

**Expected Findings**:
- Customization taxonomy
- Patch application strategy
- Runtime override mechanism
- Hybrid architecture diagram
- Version compatibility matrix

---

### 3. Package Creation Process
**Questions**:
- npm pack vs custom installer - which is better?
- How to structure installable package?
- What about MCP server auto-configuration?
- How to validate package integrity?
- What installation methods to support?

**Research Methodology**:
- [ ] Research npm pack output
- [ ] Test direct path installation
- [ ] Design custom installer
- [ ] Plan MCP auto-configuration
- [ ] Test package validation

**Expected Findings**:
- Package structure specification
- Installation method comparison
- MCP configuration automation
- Validation checklist
- Distribution strategy

---

### 4. API-Free Optimization
**Questions**:
- Which features require paid Claude API?
- Which MCP servers need API keys?
- How to disable API-dependent features?
- What's the minimal viable build?
- How to measure API usage?

**Research Methodology**:
- [ ] Inventory API-dependent features
- [ ] Map MCP servers to API requirements
- [ ] Design minimal build profile
- [ ] Test without API keys
- [ ] Document limitations

**Expected Findings**:
- API dependency map
- Minimal build configuration
- Feature toggle system
- API usage tracking
- Free-tier optimization guide

---

## Research Phases

### Phase 1: Build System Analysis (4-6 hours)
**Objective**: Understand complete build process

**Tasks**:
1. Read build configuration
   - `package.json` scripts
   - `tsconfig.json` (if exists)
   - `webpack.config.js` / `rollup.config.js` (if exists)
   - Build tool configs

2. Trace build execution
   - Run `npm run build` with verbose logging
   - Map script dependencies
   - Identify critical vs optional steps
   - Document build outputs

3. Analyze build tools
   - TypeScript compiler?
   - Bundler (webpack/rollup)?
   - Minifier?
   - Asset processors?

4. Performance profiling
   - Measure total build time
   - Identify slowest steps
   - Find optimization opportunities
   - Test incremental builds

**Deliverables**:
- `build-system-architecture.md` - Complete build documentation
- `build-tool-analysis.md` - Tool chain breakdown
- `build-output-manifest.md` - What gets built and why
- `build-performance-profile.md` - Timing and optimization

---

### Phase 2: Customization Strategy Design (3-5 hours)
**Objective**: Define how vladks code integrates with upstream

**Tasks**:
1. Identify customization types
   - **Type A**: Core functionality changes (build-time patch)
   - **Type B**: Feature additions (runtime override)
   - **Type C**: Configuration changes (both)
   - **Type D**: New agents/commands (runtime load)

2. Design build-time patching
   - Which files to patch?
   - When to apply patches?
   - How to track patches?
   - How to update patches when upstream changes?

3. Design runtime override system
   - How to load vladks/ at runtime?
   - Priority order (vladks vs upstream)
   - Feature toggle mechanism
   - Profile-based loading

4. Plan patch management
   - vladks-enhancements.md role
   - Patch versioning
   - Compatibility tracking
   - Automated patch updates

**Deliverables**:
- `customization-taxonomy.md` - Types of customizations
- `build-time-patch-strategy.md` - When/how to patch
- `runtime-override-design.md` - How to load vladks code
- `patch-management-system.md` - Maintaining patches across updates

---

### Phase 3: Package Creation Engineering (3-4 hours)
**Objective**: Design installable package structure and process

**Tasks**:
1. Research package formats
   - `npm pack` output
   - Tarball structure
   - Direct directory installation
   - Custom installer scripts

2. Design package structure
   ```
   claude-flow-vladks-v2.5.0/
   ├── bin/              # Executables
   ├── dist/             # Built files
   ├── vladks/           # vladks customizations
   │   ├── agents/
   │   ├── features/
   │   └── profiles/
   ├── package.json      # With vladks metadata
   ├── README.md         # vladks installation guide
   └── .npmrc            # Package configuration
   ```

3. Plan installation methods
   - **Method 1**: Global install via npm link
   - **Method 2**: Project install via npm install /path
   - **Method 3**: MCP server only
   - Which to support? All three?

4. Design MCP auto-configuration
   - Detect if Claude Code installed
   - Auto-add MCP server entry
   - Configure fork path
   - Verify installation

5. Create validation system
   - Package integrity checks
   - Installation verification
   - Post-install testing
   - Health checks

**Deliverables**:
- `package-structure-spec.md` - Complete package layout
- `installation-methods.md` - All installation approaches
- `mcp-auto-configuration.md` - Auto-setup design
- `package-validation-system.md` - Integrity and verification

---

### Phase 4: API-Free Build Configuration (2-4 hours)
**Objective**: Create truly API-free build with clear ROI for paid features

**Tasks**:
1. Inventory API dependencies
   - Which tools call Claude API?
   - Which features need API keys?
   - Which MCP servers require paid access?
   - What's the cost per operation?

2. Map features to API usage
   ```
   Feature                  | API Required | Cost      | Alternative
   ------------------------|--------------|-----------|------------------
   Neural training         | Yes          | $X/session| Local training
   Cloud sandboxes (E2B)   | Yes          | $X/hour   | Local containers
   Code generation         | Yes          | $X/1k tok | Templates
   Local file operations   | No           | Free      | N/A
   ```

3. Design minimal build
   - Remove API-dependent code
   - Disable cloud features
   - Strip unused MCP servers
   - Local-only operation

4. Create build profiles
   - **minimal**: Core functionality, no API
   - **development**: Local dev tools, no cloud
   - **full**: Everything (for testing)
   - **custom**: User-configurable

5. Test API-free mode
   - Install without API keys
   - Verify all core features work
   - Document limitations
   - Measure performance

**Deliverables**:
- `api-dependency-map.md` - Complete API usage inventory
- `feature-to-api-matrix.md` - Feature costs and alternatives
- `minimal-build-config.md` - API-free build specification
- `build-profiles.md` - All profile definitions

---

### Phase 5: Automation Agent Design (3-4 hours)
**Objective**: Create agent that orchestrates entire build & package process

**Tasks**:
1. Design agent workflow
   - Pre-flight checks
   - Build execution
   - Customization application
   - Package creation
   - Validation
   - Distribution

2. Plan user interaction
   - Which build profile?
   - Include which customizations?
   - Optimization level?
   - Package format?

3. Error handling strategy
   - Build failures
   - Patch application failures
   - Validation failures
   - Recovery procedures

4. Reporting system
   - Build metrics (time, size)
   - Customizations applied
   - Tests passed/failed
   - Package location
   - Installation instructions

**Deliverables**:
- `agent-workflow-design.md` - Complete agent logic
- `user-interaction-flows.md` - Prompts and choices
- `error-handling-strategy.md` - Failure recovery
- `reporting-format.md` - Output specification

---

### Phase 6: Testing & Validation (3-4 hours)
**Objective**: Verify build & package process across scenarios

**Tasks**:
1. Test build variations
   - Clean build (no prior build)
   - Incremental build
   - Rebuild after changes
   - Cross-platform (macOS, Linux)

2. Test customization application
   - Build-time patches
   - Runtime overrides
   - Hybrid approach
   - Patch version updates

3. Test package creation
   - npm pack output
   - Direct installation
   - MCP configuration
   - Validation checks

4. Test API-free mode
   - Install without credentials
   - Verify core functionality
   - Test all profiles
   - Measure limitations

5. Performance benchmarking
   - Build time by profile
   - Package size by profile
   - Installation time
   - Optimization impact

**Deliverables**:
- `build-test-matrix.md` - All build scenarios tested
- `customization-test-results.md` - Patch/override validation
- `package-test-results.md` - Installation testing
- `api-free-validation.md` - Free-tier verification
- `performance-benchmarks.md` - Speed and size metrics

---

## Final Deliverables Structure

Create in `vladks/features/03-build-packaging/`:

### 1. FEATURE.md (Target: ~600 lines)
**Contents**:
- Feature overview and motivation
- Requirements (functional + non-functional)
- Build system architecture
- Customization strategy
- Package structure
- Build profiles
- Success criteria

---

### 2. AGENT_SPEC.md (Target: ~750 lines)
**Contents**:
- Agent identity and mission
- Pre-flight checks (Node.js, npm, disk space)
- Build profile selection
- Build execution workflow
- Customization application
- Package creation
- Validation procedures
- Error handling
- Rollback capability

**Format**: Tables for checks, scenarios, profiles, errors

---

### 3. USER_GUIDE.md (Target: ~850 lines)
**Contents**:
- Quick start (build in 3 commands)
- Prerequisites
- Build profiles explained
- Usage scenarios:
  - First build
  - Rebuild after upstream sync
  - Custom build
  - API-free build
- Advanced customization
- FAQ

---

### 4. TROUBLESHOOTING.md (Target: ~550 lines)
**Contents**:
- Common build errors (table format)
- Patch application failures
- Package validation failures
- Installation issues
- Manual recovery procedures

---

### 5. build-and-package.md (Target: ~650 lines)
**Location**: `vladks/agents/build-and-package.md`
**Contents**:
- Production-ready agent specification
- Complete workflow with user interaction
- References to AGENT_SPEC.md
- Examples for each profile
- Safety rules

---

### 6. Supporting Files

**Configuration Files**:
- `build-profiles/*.json` - All build profiles
- `.vladks-build-config.json.template` - User configuration
- `patches/` - Build-time patches

**Helper Scripts**:
- `quick-build.sh` - One-command build
- `validate-package.sh` - Package integrity check
- `install-package.sh` - Simplified installer

---

## Documentation Compression Strategy

Target metrics (following Investigation 01):
- Research phase: 18-25 files, ~10,000 lines (comprehensive)
- Final deliverables: 5 core files, ~3,400 lines (polished)
- Compression ratio: ~66% reduction
- Format: Tables, cross-references, single source of truth

---

## Success Criteria

### Research Phase Complete When:
- [ ] Build system fully understood
- [ ] Customization strategy designed
- [ ] Package format defined
- [ ] API-free mode tested
- [ ] All deliverables created

### Ready to Refactor When:
- [ ] All research documented
- [ ] Testing validated
- [ ] Edge cases handled
- [ ] Performance benchmarked
- [ ] User feedback incorporated

### Production Ready When:
- [ ] All 5 final deliverables created
- [ ] Documentation compressed
- [ ] Agent tested across scenarios
- [ ] Moved to `vladks/features/03-build-packaging/`
- [ ] Moved to `vladks/agents/build-and-package.md`

---

## Timeline Estimate

**Research Phase**: 18-27 hours
- Phase 1: 4-6 hours (Build Analysis)
- Phase 2: 3-5 hours (Customization)
- Phase 3: 3-4 hours (Packaging)
- Phase 4: 2-4 hours (API-Free)
- Phase 5: 3-4 hours (Agent Design)
- Phase 6: 3-4 hours (Testing)

**Refactoring Phase**: 5-7 hours
- Create all final deliverables
- Compress and polish
- Create supporting files

**Total Estimate**: 23-34 hours (3-4 full work days)

---

## Dependencies

**Investigation 01 (Local Build)**: ✅ Complete
- Provides installation context
- Build must produce installable output
- Related workflows

**Investigation 05 (MCP Analysis)**: ⚠️ Helpful
- Understanding which MCP tools to include
- API-free configuration input

**Build Tools Knowledge**: Required
- npm, TypeScript, bundlers
- Package management
- Node.js ecosystem

---

## Risk Mitigation

### Risk 1: Build Complexity
**Mitigation**:
- Start with default build
- Add customizations incrementally
- Test at each step
- Document failures

### Risk 2: Upstream Build Changes
**Mitigation**:
- Version patch files
- Automated compatibility testing
- Fallback to upstream build
- Clear documentation

### Risk 3: Package Compatibility
**Mitigation**:
- Test multiple installation methods
- Validate on fresh systems
- Document prerequisites
- Provide manual alternatives

### Risk 4: Performance Issues
**Mitigation**:
- Benchmark baseline
- Profile bottlenecks
- Implement caching
- Optimize critical paths

---

## Key Questions for Research

### Build System
- Is it TypeScript + SWC? Or different?
- How long does full build take?
- What can be cached?
- What are build outputs?

### Customization
- Can we use npm postinstall hooks?
- How to override specific files?
- How to load vladks/ at runtime?
- How to track patch versions?

### Packaging
- Does npm pack work with local customizations?
- How to bundle vladks/ with package?
- How to auto-configure MCP?
- How to validate integrity?

### API-Free
- Which features truly don't need API?
- Can core swarm orchestration run locally?
- What's minimal viable feature set?
- How to measure API usage?

---

**Investigation Owner**: vladks
**Created**: 2025-10-08
**Status**: 📋 Ready for Research
**Estimated Completion**: 23-34 hours of focused work
