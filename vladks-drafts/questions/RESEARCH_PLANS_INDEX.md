# Research Plans Index - Investigations 02-06

**Created**: 2025-10-08
**Status**: 📋 All Plans Complete
**Ready**: For execution in dedicated sessions

---

## Overview

This document indexes the comprehensive research plans for Investigations 02-06. Each plan follows the proven Investigation 01 pattern: systematic research → comprehensive documentation → compressed deliverables.

**Model Investigation**: 01-local-build-installation
- ✅ Complete and successful
- Pattern: Research (7,489 lines) → Refactor (3,086 lines) → 59% compression
- Deliverables: FEATURE.md, AGENT_SPEC.md, USER_GUIDE.md, TROUBLESHOOTING.md, production agent
- Result: Production-ready agent with polished documentation

---

## Investigation Plans Summary

### 02-upstream-sync-automation
**Status**: 📋 Plan Complete
**Priority**: High (Priority 2)
**Estimated**: 16-25 hours research + 4-6 hours refactoring = **20-31 hours total**

**Goal**: Universal agent for automated upstream sync with intelligent conflict resolution

**Research Phases**:
1. Git Workflow Research (3-5h) - Merge strategies, conflict detection
2. Conflict Pattern Analysis (2-4h) - Auto-resolve rules, file categorization
3. Post-Merge Automation (2-3h) - Build, test, validate
4. Universal Agent Design (3-4h) - Project-agnostic patterns
5. Testing & Validation (2-3h) - Cross-project testing

**Final Deliverables** (in `vladks/features/02-upstream-sync-automation/`):
- FEATURE.md (~600 lines)
- AGENT_SPEC.md (~700 lines)
- USER_GUIDE.md (~800 lines)
- TROUBLESHOOTING.md (~500 lines)
- upstream-sync.md (~600 lines) - Production agent

**Key Innovation**: Uses vladks-enhancements.md to guide intelligent conflict resolution

---

### 03-build-packaging
**Status**: 📋 Plan Complete
**Priority**: High (Priority 2)
**Estimated**: 18-27 hours research + 5-7 hours refactoring = **23-34 hours total**

**Goal**: Automate build, apply customizations, create installable packages - API-free optimized

**Research Phases**:
1. Build System Analysis (4-6h) - Tools, workflow, performance
2. Customization Strategy (3-5h) - Build-time vs runtime, patching
3. Package Creation (3-4h) - npm pack, installers, MCP config
4. API-Free Optimization (2-4h) - Minimal builds, feature toggles
5. Automation Agent (3-4h) - Complete workflow orchestration
6. Testing & Validation (3-4h) - Cross-platform, profiles

**Final Deliverables** (in `vladks/features/03-build-packaging/`):
- FEATURE.md (~600 lines)
- AGENT_SPEC.md (~750 lines)
- USER_GUIDE.md (~850 lines)
- TROUBLESHOOTING.md (~550 lines)
- build-and-package.md (~650 lines) - Production agent
- Build profiles (minimal, development, full)
- Patch management system

**Key Innovation**: Hybrid customization (build-time patches + runtime overrides)

---

### 04-profile-system
**Status**: 📋 Plan Complete
**Priority**: Medium-High
**Estimated**: 16-24 hours research + 8-12 hours implementation = **24-36 hours total**

**Goal**: Profile system for quick switching between agent/command/MCP configurations

**Research Phases**:
1. Loading Mechanism (3-5h) - How agents/commands currently load
2. Profile Schema (2-3h) - JSON structure, validation
3. Implementation Architecture (4-6h) - Loader, CLI, hot-reload
4. Profile Creation (3-4h) - Minimal, development, api-free, full
5. Context Measurement (2-3h) - Measure reduction, validate ROI
6. Integration Testing (2-3h) - Cross-project, edge cases

**Final Deliverables** (in `vladks/features/profile-system/`):
- FEATURE.md (~550 lines)
- AGENT_SPEC.md (~650 lines) - System spec, not agent
- USER_GUIDE.md (~900 lines)
- TROUBLESHOOTING.md (~450 lines)
- Implementation: profile-loader.js, CLI, validator
- Profiles: minimal.json, development.json, api-free.json, full.json, vladks-custom.json

**Key Innovation**: 82% context reduction (500 tokens vs 2,834 baseline)

**Dependency**: ⚠️ BLOCKED by Investigation 05 (needs MCP analysis)

---

### 05-mcp-server-analysis
**Status**: 📋 Plan Complete
**Priority**: High (Foundational) - **BLOCKS Investigation 04**
**Estimated**: 16-25 hours research + 4-6 hours documentation = **20-31 hours total**

**Goal**: Analyze MCP servers, identify API requirements, create API-free config, design ROI framework

**Research Phases**:
1. MCP Server Inventory (4-6h) - Complete catalog, categorization
2. API Dependency Analysis (3-5h) - Which tools need API, costs
3. Free-Tier Configuration (2-4h) - API-free MCP config
4. ROI Framework Design (3-4h) - Cost tracking, approval workflow
5. Configuration Optimization (2-3h) - Profiles for different use cases
6. Testing & Validation (2-3h) - Offline mode, cost tracking

**Final Deliverables**:
- `vladks-drafts/research/mcp-servers-guide.md` (~1,200 lines) - Complete MCP documentation
- `vladks/profiles/api-free-mcp.json` - Working API-free config
- `vladks/profiles/mcp/` - All MCP profiles (minimal, dev, api-free, full)
- `vladks/tools/api-roi-calculator.js` - Cost tracking and ROI system
- Supporting docs: Quick start, cost tracking, optimization guide

**Key Innovation**: 73% context reduction (350 tokens vs 1,300 baseline) + explicit ROI for paid features

**Critical**: This investigation MUST be done before Investigation 04 (Profile System)

---

### 06-enhanced-statusline
**Status**: 🟢 Partially Complete (Phase 1 done)
**Priority**: Medium (Enhancement)
**Estimated**: 12-17 hours remaining (16-21 hours total with Phase 1)

**Goal**: Universal enhanced statusline with Claude Flow integration - distributable to community

**Completed** (Phase 1 - 4h):
- ✅ Analysis of both statuslines
- ✅ Integration design
- ✅ Claude Flow metrics integrated
- ✅ Graceful degradation working
- ✅ Basic testing

**Remaining Phases**:
2. Universal Design (4-6h) - Configuration, plugins, terminal width
3. Installation Engineering (3-4h) - Installer, backup/restore, uninstall
4. Documentation & Examples (3-4h) - Guides, demos, troubleshooting
5. Community Distribution (2-3h) - Repository, README, engagement

**Final Deliverables** (in `vladks/features/enhanced-statusline/`):
- FEATURE.md (~400 lines)
- USER_GUIDE.md (~600 lines)
- Core files: install.sh, enhanced-statusline.sh, config template
- Plugins: claude-flow.sh, plugin-template.sh
- Documentation: README, Quick Start, Configuration, Plugin Dev, Troubleshooting
- Demo: Screenshots, GIFs

**Key Innovation**: Extensible plugin system for any tool, universal distribution

---

## Execution Order Recommendation

### Parallel Track (Can Start Immediately)
1. **Investigation 05** (MCP Server Analysis) - 20-31 hours
   - **WHY FIRST**: Foundational, blocks Investigation 04
   - **OUTPUT**: MCP guide, API-free config, ROI calculator

2. **Investigation 02** (Upstream Sync) - 20-31 hours
   - **WHY PARALLEL**: Independent of others
   - **OUTPUT**: Universal sync agent

### Sequential Track (After Investigation 05)
3. **Investigation 04** (Profile System) - 24-36 hours
   - **DEPENDENCY**: Needs Investigation 05 MCP analysis
   - **OUTPUT**: Profile system with 82% context reduction

4. **Investigation 03** (Build & Packaging) - 23-34 hours
   - **ENHANCED BY**: Investigation 04 (profiles in build)
   - **OUTPUT**: Build automation agent

### Enhancement Track (Anytime)
5. **Investigation 06** (Enhanced Statusline) - 12-17 hours remaining
   - **PRIORITY**: Medium (nice to have)
   - **OUTPUT**: Universal statusline for community

---

## Total Time Investment

**Research Phase Total**: 82-129 hours
- Investigation 02: 16-25h
- Investigation 03: 18-27h
- Investigation 04: 16-24h
- Investigation 05: 16-25h
- Investigation 06: 12-17h (remaining)

**Refactoring Phase Total**: 21-31 hours
- Investigation 02: 4-6h
- Investigation 03: 5-7h
- Investigation 04: 8-12h (includes implementation)
- Investigation 05: 4-6h

**Grand Total**: 103-160 hours (13-20 full work days)

**Realistic Estimate**: ~130 hours (16 full work days)

---

## Common Patterns Across All Investigations

### Research Pattern
1. Ask focused questions
2. Research in phases
3. Document findings continuously
4. Test and validate
5. Measure outcomes

### Deliverable Pattern
Following Investigation 01 success:
- FEATURE.md - High-level overview
- AGENT_SPEC.md - Technical specification
- USER_GUIDE.md - End-user documentation
- TROUBLESHOOTING.md - Error resolution
- Production agent/implementation

### Compression Strategy
- Research: Comprehensive (7,000-10,000 lines)
- Refactor: Compressed (3,000-3,500 lines)
- Target: 55-65% reduction
- Method: Tables, cross-references, single source of truth

---

## Success Metrics

### Research Complete When:
- All questions answered
- All phases executed
- All findings documented
- Testing validated
- Edge cases identified

### Ready to Refactor When:
- Research comprehensive
- Workflows tested
- Patterns clear
- User needs understood
- Technical feasibility proven

### Production Ready When:
- Final deliverables created
- Documentation compressed
- Implementation tested
- Moved to vladks/ directories
- User validation complete

---

## Risk Management

### Common Risks
1. **Scope Creep**: Stick to research plan phases
2. **Time Overrun**: Use upper time estimates
3. **Incomplete Research**: Check all questions answered
4. **Poor Documentation**: Document as you go
5. **Insufficient Testing**: Test each phase before moving on

### Mitigation Strategy
- Follow research plans strictly
- Document continuously
- Test incrementally
- Ask for help when stuck
- Timebox each phase

---

## Next Steps

### To Begin Research

**Choose investigation** (recommend starting with 05):
```bash
# Navigate to investigation
cd vladks-drafts/questions/05-mcp-server-analysis

# Read research plan
cat RESEARCH_PLAN.md

# Create research session directory
mkdir -p research/

# Begin Phase 1
# Document findings in research/ as you go
```

**During research**:
- Follow research plan phases
- Document findings in investigation directory
- Test continuously
- Ask questions in notes.md
- Track progress

**After research complete**:
- Review all findings
- Validate completeness
- Plan refactoring session
- Execute compression
- Move to production directories

---

## Reference Documents

**Model to Follow**:
- `vladks/features/01-local-build-installation/` - Completed investigation

**Research Plans**:
- `vladks-drafts/questions/02-upstream-sync-automation/RESEARCH_PLAN.md`
- `vladks-drafts/questions/03-build-packaging/RESEARCH_PLAN.md`
- `vladks-drafts/questions/04-profile-system/RESEARCH_PLAN.md`
- `vladks-drafts/questions/05-mcp-server-analysis/RESEARCH_PLAN.md`
- `vladks-drafts/questions/06-enhanced-statusline/RESEARCH_PLAN.md`

**Supporting Documentation**:
- `vladks-drafts/README.md` - Investigation index
- `vladks/README.md` - Production enhancements index
- Root `/CLAUDE.md` - Fork workflow rules

---

**Status**: 📋 All research plans complete and ready for execution
**Created**: 2025-10-08
**Maintained By**: vladks
**Pattern**: Investigation 01 proven successful, replicate for 02-06
