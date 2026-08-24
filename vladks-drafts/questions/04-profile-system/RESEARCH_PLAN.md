# Investigation 04: Profile System Design - Research Plan

**Status**: 📋 Planning Complete - Ready for Research
**Created**: 2025-10-08
**Investigation Owner**: vladks
**Priority**: Medium-High

---

## Executive Summary

**Goal**: Design and implement a profile system for quickly switching between agent/command/MCP configurations based on project context - dramatically reducing context usage.

**End Deliverable**: `vladks/features/profile-system/` with loader, switcher, and predefined profiles

**Success Pattern**: Following Investigation 01 model with emphasis on system integration and performance measurement.

---

## Research Questions to Answer

### 1. Current Loading Architecture
**Questions**:
- How are agents currently loaded? (startup vs on-demand)
- Where are agent definitions read from?
- How are slash commands registered?
- When does MCP server loading happen?
- Can any of this be controlled programmatically?

**Research Methodology**:
- [ ] Read agent loading code in claude-flow
- [ ] Trace command registration process
- [ ] Understand MCP initialization
- [ ] Identify extension points
- [ ] Map startup sequence

**Expected Findings**:
- Agent loading flow diagram
- Command registration mechanism
- MCP server configuration process
- Intervention points for profiles
- Initialization sequence

---

### 2. Profile Schema Design
**Questions**:
- What should profiles control?
- How to enable/disable specific agents?
- How to filter commands?
- How to configure MCP servers per profile?
- What about feature flags?

**Research Methodology**:
- [ ] List all controllable elements
- [ ] Design JSON schema
- [ ] Define profile types
- [ ] Plan inheritance/composition
- [ ] Design validation

**Expected Findings**:
- Complete profile JSON schema
- Profile type definitions
- Enable/disable syntax
- Feature flag system
- Validation rules

---

### 3. Profile Implementation Strategy
**Questions**:
- How to load profiles at runtime?
- CLI command vs config file vs env var?
- How to switch profiles mid-session?
- How to validate profile correctness?
- How to measure profile impact?

**Research Methodology**:
- [ ] Design profile loader architecture
- [ ] Plan CLI interface
- [ ] Design hot-reload mechanism
- [ ] Create validation system
- [ ] Build measurement tools

**Expected Findings**:
- Profile loader design
- CLI command specification
- Hot-reload feasibility
- Validation checklist
- Context measurement methodology

---

### 4. Context Reduction Measurement
**Questions**:
- How to measure current context usage?
- How much can minimal profile reduce?
- What's the performance impact?
- How to prove ROI?
- What are the trade-offs?

**Research Methodology**:
- [ ] Measure baseline context (full profile)
- [ ] Design minimal profile
- [ ] Measure minimal context
- [ ] Calculate reduction %
- [ ] Test functionality trade-offs

**Expected Findings**:
- Baseline context metrics
- Minimal profile context metrics
- Reduction percentage
- Performance comparison
- Feature trade-off matrix

---

## Research Phases

### Phase 1: Loading Mechanism Analysis (3-5 hours)
**Objective**: Understand how agents, commands, and MCP servers currently load

**Tasks**:
1. Trace agent loading
   - Find agent discovery code
   - Understand registration process
   - Identify when agents load (startup/lazy)
   - Map agent directory scanning

2. Trace command registration
   - Find command discovery code
   - Understand how `/` commands work
   - Map `.claude/commands/` scanning
   - Identify MCP command registration

3. Analyze MCP server loading
   - Read `.claude/settings.json` parsing
   - Understand MCP connection process
   - Identify tool discovery
   - Map server initialization

4. Find extension points
   - Where can we intervene?
   - What hooks exist?
   - What can be configured?
   - What's hardcoded?

**Deliverables**:
- `agent-loading-flow.md` - Complete agent discovery/registration
- `command-registration-flow.md` - Command loading process
- `mcp-initialization-flow.md` - MCP server startup
- `extension-points-map.md` - Where profiles can intervene

---

### Phase 2: Profile Schema Engineering (2-3 hours)
**Objective**: Design comprehensive, validated profile JSON structure

**Tasks**:
1. Define profile structure
   ```json
   {
     "name": "minimal",
     "description": "Minimal configuration",
     "version": "1.0.0",
     "metadata": {
       "created": "2025-10-08",
       "author": "vladks",
       "targetContextReduction": "80%"
     },
     "agents": {
       "mode": "whitelist",  // whitelist|blacklist|all
       "enabled": ["coder", "tester", "reviewer"],
       "disabled": []
     },
     "commands": {
       "mode": "whitelist",
       "enabled": ["/help", "/version"],
       "patterns": ["!/audit-flow:*", "!/flow-nexus:*"]
     },
     "mcpServers": {
       "mode": "whitelist",
       "enabled": [],
       "configuration": {}
     },
     "features": {
       "api": false,
       "cloud": false,
       "neural": false,
       "consensus": false,
       "github": false
     },
     "performance": {
       "lazyLoading": true,
       "caching": true,
       "preloading": []
     }
   }
   ```

2. Design profile types
   - **minimal**: Absolute basics
   - **development**: Local dev
   - **api-free**: No API dependencies
   - **full**: Everything
   - **custom**: User-defined

3. Plan validation
   - Schema validation (JSON Schema)
   - Semantic validation (agent exists?)
   - Dependency validation (commands need agents?)
   - Completeness check

4. Design inheritance
   - Base profile + overrides
   - Profile composition
   - Defaults and fallbacks

**Deliverables**:
- `profile-schema-spec.md` - Complete JSON schema
- `profile-types-definitions.md` - All predefined profiles
- `profile-validation-rules.md` - Validation logic
- `profile-inheritance-design.md` - Composition system

---

### Phase 3: Implementation Architecture (4-6 hours)
**Objective**: Design how profiles integrate with claude-flow

**Tasks**:
1. Design profile loader
   ```javascript
   class ProfileLoader {
     loadProfile(name) {
       // Read profile JSON
       // Validate
       // Apply to system
     }

     applyAgentFilter(profile) {
       // Filter agents based on profile.agents
     }

     applyCommandFilter(profile) {
       // Filter commands based on profile.commands
     }

     configureMCPServers(profile) {
       // Generate .claude/settings.json
     }
   }
   ```

2. Design CLI interface
   ```bash
   # List profiles
   claude-flow profile list

   # Show current profile
   claude-flow profile current

   # Switch profile
   claude-flow profile use minimal

   # Create custom profile
   claude-flow profile create my-profile --based-on minimal

   # Edit profile
   claude-flow profile edit my-profile

   # Validate profile
   claude-flow profile validate my-profile

   # Show profile diff
   claude-flow profile diff minimal full
   ```

3. Design configuration storage
   - `.claude-flow-profile` in project root
   - `~/.claude-flow/profiles/` for user profiles
   - Active profile tracking
   - Profile history

4. Plan hot-reload
   - Can profiles change mid-session?
   - Graceful agent unloading
   - Command re-registration
   - MCP server restart

5. Design fallback behavior
   - Profile not found → use default
   - Invalid profile → show errors, use default
   - Missing dependencies → warn, continue

**Deliverables**:
- `profile-loader-architecture.md` - Complete loader design
- `cli-interface-spec.md` - All CLI commands
- `configuration-storage-design.md` - Where profiles live
- `hot-reload-feasibility.md` - Can it work?

---

### Phase 4: Profile Creation (3-4 hours)
**Objective**: Create all predefined profiles with measured context reduction

**Tasks**:
1. Create `minimal.json`
   - **Goal**: Absolute minimum for basic usage
   - **Agents**: coder, tester, reviewer (3 total)
   - **Commands**: /help, /version, /init
   - **MCP**: None
   - **Target**: ~500 tokens (vs 2.8k baseline)

2. Create `development.json`
   - **Goal**: Local development, no cloud
   - **Agents**: coder, tester, reviewer, planner, researcher (5)
   - **Commands**: All SPARC, git helpers
   - **MCP**: Local only (IDE integration)
   - **Target**: ~1k tokens

3. Create `api-free.json`
   - **Goal**: Works completely without any API
   - **Agents**: Local-only agents
   - **Commands**: No cloud commands
   - **MCP**: No Flow Nexus, no neural
   - **Features**: All API flags false
   - **Target**: ~800 tokens

4. Create `full.json`
   - **Goal**: Everything enabled (baseline for comparison)
   - **Agents**: All 74 agents
   - **Commands**: All 38 commands
   - **MCP**: All servers
   - **Target**: ~3k tokens (current state)

5. Create `vladks-custom.json`
   - **Goal**: vladks fork-specific workflow
   - **Agents**: vladks agents + core
   - **Commands**: Fork management, build, sync
   - **MCP**: Minimal, local
   - **Target**: ~600 tokens

**Deliverables**:
- `profiles/minimal.json` - Minimal profile
- `profiles/development.json` - Development profile
- `profiles/api-free.json` - API-free profile
- `profiles/full.json` - Full profile
- `profiles/vladks-custom.json` - Custom vladks profile
- `profile-comparison-matrix.md` - Feature × Profile matrix

---

### Phase 5: Context Measurement (2-3 hours)
**Objective**: Measure actual context reduction and validate ROI

**Tasks**:
1. Measure baseline (full profile)
   - Count agents in context
   - Count commands in context
   - Count MCP tools in context
   - Total context tokens

2. Measure each profile
   - Apply profile
   - Measure context
   - Calculate reduction
   - Test functionality

3. Create measurement tool
   ```bash
   # Measure context for profile
   claude-flow profile measure minimal

   # Output:
   # Profile: minimal
   # Agents: 3 (vs 74 baseline) - 96% reduction
   # Commands: 3 (vs 38 baseline) - 92% reduction
   # MCP Tools: 0 (vs 216 baseline) - 100% reduction
   # Total Context: 487 tokens (vs 2,834 baseline) - 83% reduction
   ```

4. Validate functionality
   - Can minimal profile do basic tasks?
   - What breaks?
   - What are acceptable trade-offs?
   - Document limitations

5. Performance testing
   - Startup time
   - Command execution
   - Memory usage
   - Responsiveness

**Deliverables**:
- `context-measurement-tool.md` - How to measure
- `baseline-context-metrics.md` - Full profile measurements
- `profile-context-comparison.md` - All profiles measured
- `functionality-validation-matrix.md` - What works per profile
- `performance-benchmarks.md` - Speed/memory metrics

---

### Phase 6: Integration Testing (2-3 hours)
**Objective**: Test profile system end-to-end

**Tasks**:
1. Test profile switching
   - Switch between profiles
   - Verify agents load correctly
   - Verify commands available
   - Verify MCP servers configured

2. Test hot-reload
   - Change profile mid-session
   - Does it work?
   - What breaks?
   - Document behavior

3. Test edge cases
   - Invalid profile
   - Missing profile
   - Circular dependencies
   - Conflicting settings

4. Test across projects
   - Project A with minimal
   - Project B with development
   - Project C with custom
   - Verify isolation

5. Test custom profiles
   - Create custom profile
   - Validate
   - Use it
   - Edit it

**Deliverables**:
- `profile-switching-tests.md` - All switching scenarios
- `hot-reload-results.md` - Mid-session changing
- `edge-case-handling.md` - Error scenarios
- `cross-project-validation.md` - Isolation testing
- `custom-profile-workflow.md` - User customization flow

---

## Final Deliverables Structure

Create in `vladks/features/profile-system/`:

### 1. FEATURE.md (Target: ~550 lines)
**Contents**:
- Feature overview and motivation
- Context reduction importance
- Profile system architecture
- Profile types explained
- Success criteria

---

### 2. AGENT_SPEC.md (Target: ~650 lines)
**Contents**:
- Profile loader specification
- Profile validation logic
- CLI command implementation
- Configuration management
- Error handling

**Note**: This is not an "agent" in the Claude Code sense, but system code specification.

---

### 3. USER_GUIDE.md (Target: ~900 lines)
**Contents**:
- Quick start (switch to minimal in 1 command)
- Profile types explained
- CLI usage examples
- Creating custom profiles
- Validation and testing
- FAQ

---

### 4. TROUBLESHOOTING.md (Target: ~450 lines)
**Contents**:
- Profile validation errors
- Loading failures
- MCP configuration issues
- Hot-reload problems
- Recovery procedures

---

### 5. Implementation Files

**Core System**:
- `src/profile-loader.js` - Profile loading logic
- `src/profile-validator.js` - Validation
- `src/cli/profile-commands.js` - CLI interface

**Predefined Profiles**:
- `profiles/minimal.json`
- `profiles/development.json`
- `profiles/api-free.json`
- `profiles/full.json`
- `profiles/vladks-custom.json`

**Tools**:
- `tools/measure-context.js` - Context measurement
- `tools/validate-profile.js` - Profile validation
- `tools/profile-diff.js` - Compare profiles

---

## Documentation Compression Strategy

Target metrics:
- Research phase: 15-20 files, ~7,000 lines
- Final deliverables: 4 docs + 5 profiles + 3 tools, ~3,000 lines total
- Compression ratio: ~57% reduction
- Emphasis: Tables, schemas, clear examples

---

## Success Criteria

### Research Phase Complete When:
- [ ] Loading mechanisms understood
- [ ] Profile schema designed
- [ ] Implementation architecture complete
- [ ] All profiles created
- [ ] Context reduction measured
- [ ] Integration tested

### Ready to Implement When:
- [ ] All research documented
- [ ] Schema validated
- [ ] Measurements prove ROI
- [ ] Edge cases identified
- [ ] User workflow clear

### Production Ready When:
- [ ] All code implemented
- [ ] All tests passing
- [ ] Documentation complete
- [ ] Context reduction validated
- [ ] Moved to `vladks/features/profile-system/`

---

## Timeline Estimate

**Research Phase**: 16-24 hours
- Phase 1: 3-5 hours (Loading Analysis)
- Phase 2: 2-3 hours (Schema Design)
- Phase 3: 4-6 hours (Implementation Design)
- Phase 4: 3-4 hours (Profile Creation)
- Phase 5: 2-3 hours (Measurement)
- Phase 6: 2-3 hours (Testing)

**Implementation Phase**: 8-12 hours
- Code profile loader
- Implement CLI
- Create validation
- Write tests
- Documentation

**Total Estimate**: 24-36 hours (3-4 full work days)

---

## Dependencies

**Investigation 03 (Build & Packaging)**: ⚠️ Related
- Profiles should be included in build
- Build profiles vs runtime profiles

**Investigation 05 (MCP Analysis)**: ✅ Critical
- Need to know which MCP servers for which profile
- API-free profile depends on this

**Claude Flow Codebase**: Required
- Must understand internal loading
- May need code modifications
- Coordination with upstream

---

## Expected Context Reduction

| Profile | Agents | Commands | MCP Tools | Total Context | Reduction |
|---------|--------|----------|-----------|---------------|-----------|
| full | 74 | 38 | 216 | ~2,834 tokens | 0% (baseline) |
| development | 5 | 15 | 2 | ~1,000 tokens | 65% |
| api-free | 20 | 20 | 10 | ~800 tokens | 72% |
| minimal | 3 | 3 | 0 | ~500 tokens | 82% |
| vladks-custom | 8 | 10 | 2 | ~600 tokens | 79% |

---

## Risk Mitigation

### Risk 1: Breaking Existing Functionality
**Mitigation**:
- Full profile = current state (no change)
- Test each profile thoroughly
- Document limitations clearly
- Easy rollback to full

### Risk 2: Performance Overhead
**Mitigation**:
- Measure baseline performance
- Profile loader must be fast
- Cache loaded profiles
- Lazy loading where possible

### Risk 3: User Confusion
**Mitigation**:
- Clear documentation
- Sensible defaults
- Helpful error messages
- Example workflows

### Risk 4: Maintenance Burden
**Mitigation**:
- Automated validation
- Tests for profiles
- Documentation templates
- Community contributions

---

**Investigation Owner**: vladks
**Created**: 2025-10-08
**Status**: 📋 Ready for Research
**Estimated Completion**: 24-36 hours of focused work
