# Investigation 03: Extended Research Plan - Extension Development System

**Version**: 2.0 Extended
**Created**: 2025-10-08
**Status**: 📋 Ready to Execute
**Owner**: vladks
**Priority**: High (Priority 2)

---

## 🎯 Mission Evolution

**Original Goal**: Create build-and-package automation agent

**Extended Goal**: Build a comprehensive **Extension Development System** with:
- Crystal-clear patterns for extending claude-flow WITHOUT modifying upstream code
- Complete documentation of all extension points (agents, commands, hooks, MCP tools, settings)
- Robust maintenance strategies for upstream sync with minimal friction
- Profile-based architecture for context optimization
- Production-ready templates and decision matrices

**End Result**: A self-sufficient system where adding features is well-documented, low-maintenance, validated, scalable, and robust.

---

## 📚 Primary Deliverable

### EXTENSION-DEVELOPMENT-GUIDE.md
**Target**: ~2000 lines (comprehensive reference)
**Format**: Table-driven, decision trees, real examples
**Tone**: Cookbook-style with step-by-step procedures

**Purpose**: The definitive guide enabling developers to:
1. Add new agents, commands, hooks, MCP tools, and settings
2. Make decisions between runtime vs build-time approaches
3. Maintain fork with minimal upstream conflict
4. Optimize context usage through profiles
5. Troubleshoot common extension issues

---

## 🔍 Research Areas (7 Major Domains)

### Area 1: Agent System Architecture ⭐ CRITICAL
**Source Files**:
- `src/agents/agent-loader.ts` (primary)
- `src/agents/agent-manager.ts`
- `src/agents/agent-registry.ts`
- `.claude/agents/**/*.md` (examples)

**Research Questions**:
1. **Discovery Mechanism**:
   - How does `agent-loader.ts` find agents? (glob patterns: `**/*.md`)
   - What directories are scanned? (`.claude/agents/` only or extensible?)
   - Is there a vladks/ override path already? (need to check)
   - Cache mechanism and refresh strategy (60s cache expiry)

2. **Agent Definition Schema**:
   - Required frontmatter fields (name, metadata.description)
   - Optional fields (type, color, capabilities, priority, hooks)
   - Markdown content after frontmatter (agent instructions)
   - Category inference from directory structure

3. **Override Precedence**:
   - If same agent name in multiple locations, which loads?
   - Can we implement layered loading? (vladks extends upstream)
   - Legacy agent mapping for backward compatibility
   - Category organization (subdirectories like `consensus/`, `github/`)

4. **Extension Patterns**:
   - Adding new agent: Create `.md` in subdirectory
   - Overriding agent: Same name in vladks directory?
   - New categories: Create new subdirectory
   - Testing: Validation checklist

**Expected Findings**:
- Agent loading sequence diagram
- Frontmatter schema specification (YAML)
- Override precedence rules (table format)
- Agent extension template with all fields
- Category organizational patterns

**Deliverables**:
- `agent-system-architecture.md` (500 lines)
- `agent-template.md` (working template)
- `agent-override-patterns.md` (examples)

---

### Area 2: Slash Command System ⭐ CRITICAL
**Source Files**:
- `.claude/commands/**/*.md` (examples)
- Command loader (need to find in CLI code)
- Help system integration

**Research Questions**:
1. **Command Discovery**:
   - Where are commands discovered? (`.claude/commands/`)
   - File structure requirements (name, description, usage)
   - Subdirectory organization (like `swarm/swarm-init.md`)
   - Command registration mechanism

2. **Command Definition Schema**:
   - Markdown structure (title, description, usage, examples)
   - Metadata requirements
   - Help text generation
   - Command aliases or shortcuts

3. **Extension Patterns**:
   - Adding new command: Create `.md` in subdirectory
   - Namespacing: Use subdirectories (`vladks/command-name.md`)
   - Help integration: Automatic from markdown
   - Testing: Invocation validation

**Expected Findings**:
- Command discovery mechanism
- Markdown structure specification
- Command organization patterns
- Namespace strategies for fork commands

**Deliverables**:
- `command-system-architecture.md` (400 lines)
- `command-template.md` (working template)
- `command-naming-patterns.md`

---

### Area 3: Hooks Extension Architecture ⭐ CRITICAL
**Source Files**:
- `src/cli/commands/hook.ts` (14 hook types)
- `src/cli/commands/hook-types.ts` (type definitions)
- `src/cli/commands/hook-validator.ts`
- Hook execution examples in docs

**Research Questions**:
1. **Hook Type Catalog** (14 Types):
   ```
   1. pre-task         - Before task execution
   2. post-task        - After task completion
   3. pre-edit         - Before file edit
   4. post-edit        - After file edit
   5. pre-command      - Before CLI command
   6. post-command     - After CLI command
   7. session-start    - Session initialization
   8. session-end      - Session termination
   9. session-restore  - Resume from saved state
   10. pre-search      - Before file search
   11. notification    - User notifications
   12. performance     - Performance tracking
   13. memory-sync     - Memory coordination
   14. telemetry       - Event tracking
   ```

2. **Hook Handler Registration**:
   - Where are handlers registered? (in `hookHandlers` object)
   - Can we add custom handlers without modifying source?
   - Hook execution order and composition
   - Parameter passing and validation

3. **Extension Patterns**:
   - Adding custom hook logic: Shell scripts in `.claude-flow/hooks/`?
   - Hook chaining and composition
   - Memory integration (`--memory-key` parameter)
   - Conditional execution based on context

**Expected Findings**:
- Complete hook type reference table
- Hook handler extension mechanism
- Parameter specification for each hook
- Hook composition patterns

**Deliverables**:
- `hooks-system-complete.md` (600 lines)
- `hook-extension-patterns.md` (examples)
- `custom-hook-template.sh` (shell script template)

---

### Area 4: MCP Tools Extension ⭐ HIGH PRIORITY
**Source Files**:
- MCP server implementation (need to find in `src/mcp/` or `src/api/`)
- MCP tool registration code
- Tool discovery and documentation

**Research Questions**:
1. **MCP Server Architecture**:
   - Where is MCP server implemented?
   - Tool registration API (how tools are exposed)
   - Tool discovery mechanism (how Claude Code sees tools)
   - Tool documentation requirements

2. **Adding Tools to Existing Servers**:
   - Can we extend claude-flow MCP server?
   - Tool definition schema
   - Parameter validation and types
   - Response formatting

3. **Creating New MCP Servers**:
   - vladks-specific MCP server for custom tools
   - Server registration in settings
   - Tool namespace management
   - Testing and validation

**Expected Findings**:
- MCP server implementation details
- Tool registration API documentation
- Tool definition schema
- Extension patterns for MCP tools

**Deliverables**:
- `mcp-tools-architecture.md` (500 lines)
- `mcp-tool-template.ts` (working code template)
- `mcp-server-extension-guide.md`

---

### Area 5: Settings & Configuration Hierarchy ⭐ HIGH PRIORITY
**Source Files**:
- `src/core/config.ts` (primary config system)
- `src/config/config-manager.ts`
- `.claude/settings.json` (project settings)
- `~/.claude/settings.json` (user settings)
- Environment variables (70+ documented)

**Research Questions**:
1. **Config Loading Precedence**:
   ```
   Priority Order (highest to lowest):
   1. Environment variables (CLAUDE_FLOW_*)
   2. CLI arguments (--flag values)
   3. Project settings (.claude/settings.json)
   4. User settings (~/.claude/settings.json)
   5. Profile settings (vladks/profiles/*.json) - PLANNED
   6. Default values (hardcoded)
   ```

2. **Adding New Settings**:
   - Where to define new settings without source modification?
   - Settings schema and validation
   - Type safety for TypeScript
   - Documentation and discovery

3. **Profile-Based Overrides**:
   - Profile system design (planned feature)
   - Profile precedence in hierarchy
   - Profile inheritance and composition
   - Profile switching mechanism

**Expected Findings**:
- Complete settings hierarchy documentation
- Settings extension patterns
- Profile system architecture
- Configuration validation strategies

**Deliverables**:
- `settings-hierarchy-complete.md` (500 lines)
- `profile-system-design.md` (600 lines)
- `profile-schema.json` (template)

---

### Area 6: Build Profile System Design ⭐ NEW FEATURE
**Background**: Profile system is planned but not implemented. This research will design it.

**Research Questions**:
1. **Profile Schema Design**:
   ```json
   {
     "name": "minimal",
     "description": "Minimal feature set, lowest context",
     "context_budget": 500,
     "agents": {
       "enabled": ["coder", "tester", "reviewer"],
       "disabled": ["all others"]
     },
     "commands": {
       "enabled": ["help", "version", "init"],
       "disabled": ["all others"]
     },
     "mcp_servers": {
       "enabled": [],
       "disabled": ["all"]
     },
     "features": {
       "neural": false,
       "consensus": false,
       "cloud": false
     }
   }
   ```

2. **Implementation Strategy**:
   - Build-time filtering (remove disabled features from build)
   - Runtime filtering (skip loading disabled features)
   - Hybrid approach (partial build + runtime)
   - Performance impact of each approach

3. **Standard Profiles**:
   - **minimal**: Core only (3 agents, 3 commands, ~500 tokens)
   - **development**: Local dev (5 agents, SPARC commands, ~1k tokens)
   - **api-free**: No paid API dependencies (~800 tokens)
   - **full**: Everything enabled (baseline ~3k tokens)

4. **Profile Management**:
   - Switching profiles (environment variable? CLI flag?)
   - Profile discovery (`.claude/profiles/` and `vladks/profiles/`)
   - Profile inheritance (extend base profiles)
   - Profile validation and testing

**Expected Findings**:
- Complete profile schema specification
- Profile loading and application mechanism
- Context optimization measurements
- Profile management CLI design

**Deliverables**:
- `profile-system-specification.md` (800 lines)
- `profile-*.json` (4 standard profiles)
- `profile-switcher-design.md`

---

### Area 7: Zero-Modification Extension Patterns ⭐ CRITICAL
**Goal**: Document patterns that extend claude-flow WITHOUT modifying upstream source code.

**Research Questions**:
1. **Runtime Directory Scanning**:
   - Can agent-loader scan vladks/agents/ in addition to .claude/agents/?
   - Can command loader scan vladks/commands/?
   - Can hooks loader scan vladks/hooks/?
   - Implementation: Modify loaders or use wrapper pattern?

2. **Monkey-Patching vs Composition**:
   - When is monkey-patching acceptable? (Never? Only for critical fixes?)
   - Composition patterns (wrapper functions, proxy objects)
   - Dependency injection for extensibility
   - Feature flags for clean enable/disable

3. **Dynamic Loading Strategies**:
   - Lazy loading for optional features
   - Conditional imports based on profile
   - Plugin architecture patterns
   - Hot-reloading for development

4. **Graceful Degradation**:
   - Feature detection (is feature available?)
   - Fallback mechanisms when features missing
   - Error handling and user messaging
   - Compatibility layers for version differences

**Expected Findings**:
- Catalog of zero-modification patterns
- Decision tree for choosing patterns
- Implementation examples for each pattern
- Testing strategies for extensions

**Deliverables**:
- `zero-modification-patterns.md` (700 lines)
- `extension-pattern-decision-tree.md`
- `pattern-examples/` (code samples)

---

## 🔬 Research Methodology

### Phase 1: Source Code Archaeology (8-12 hours)

**Objective**: Deep understanding of 6 critical subsystems

#### Task 1.1: Agent Loading System (2 hours)
**Files to analyze**:
- `src/agents/agent-loader.ts` (primary - 275 lines)
- `src/agents/agent-manager.ts`
- `src/agents/agent-registry.ts`
- Sample agents: `.claude/agents/base-template-generator.md`

**Analysis approach**:
1. Read agent-loader.ts line-by-line
2. Map discovery process (glob patterns, directory scanning)
3. Document frontmatter parsing (YAML extraction)
4. Trace category inference from paths
5. Test override scenarios (create test agents)

**Output**: `agent-system-architecture.md`

#### Task 1.2: Command Discovery System (1.5 hours)
**Files to analyze**:
- `.claude/commands/**/*.md` (examples)
- Command loader (search in `src/cli/`)
- Help system (`src/cli/help-formatter.ts`)

**Analysis approach**:
1. Find command loading code
2. Document command structure requirements
3. Map help text generation
4. Test custom command directories

**Output**: `command-system-architecture.md`

#### Task 1.3: Hooks Execution System (2 hours)
**Files to analyze**:
- `src/cli/commands/hook.ts` (primary - 150+ lines read)
- `src/cli/commands/hook-types.ts`
- `src/cli/commands/hook-validator.ts`

**Analysis approach**:
1. Map all 14 hook types
2. Document hook handler registration (hookHandlers object)
3. Trace parameter parsing and validation
4. Test hook execution with examples

**Output**: `hooks-system-complete.md`

#### Task 1.4: MCP Integration System (2 hours)
**Files to analyze**:
- Search for MCP server implementation
- Tool registration code
- Integration with Claude Code

**Analysis approach**:
1. Locate MCP server entry point
2. Document tool registration API
3. Map tool discovery mechanism
4. Test adding custom tools

**Output**: `mcp-tools-architecture.md`

#### Task 1.5: Configuration Hierarchy (1.5 hours)
**Files to analyze**:
- `src/core/config.ts`
- `src/config/config-manager.ts`
- Settings JSON files

**Analysis approach**:
1. Trace config loading sequence
2. Document precedence rules
3. Map environment variable integration
4. Test settings overrides

**Output**: `settings-hierarchy-complete.md`

#### Task 1.6: Build Pipeline Analysis (1 hour)
**Files to analyze**:
- `package.json` (build scripts)
- `.swcrc` (SWC configuration)
- `tsconfig.json` (TypeScript config)

**Analysis approach**:
1. Trace build execution (clean → update-version → esm → cjs → binary)
2. Map input → output files
3. Identify customization injection points
4. Test incremental builds

**Output**: `build-system-complete.md`

---

### Phase 2: Pattern Discovery & Synthesis (6-8 hours)

**Objective**: Extract reusable patterns and create decision frameworks

#### Task 2.1: Extension Pattern Catalog (3 hours)
**Activities**:
1. Identify all successful extension patterns from source analysis
2. Categorize by type (agent, command, hook, MCP, config)
3. Document prerequisites, steps, and validation for each
4. Create decision tree (which pattern for which scenario?)

**Output**: `zero-modification-patterns.md`

#### Task 2.2: Maintenance Strategy Design (2 hours)
**Activities**:
1. Analyze upstream change patterns (git log analysis)
2. Categorize files by conflict risk (safe, moderate, high)
3. Design resolution workflows for each category
4. Create automated conflict detection scripts

**Output**: `upstream-sync-patterns.md`

#### Task 2.3: Decision Matrices Creation (1.5 hours)
**Matrices to create**:
1. Extension type → Implementation strategy
2. Code location → Override method → Maintenance cost
3. Feature complexity → Build/runtime choice
4. Conflict risk → Resolution pattern

**Output**: `extension-pattern-decision-tree.md`

#### Task 2.4: Anti-Pattern Documentation (0.5 hours)
**Activities**:
1. Document what breaks on upstream updates
2. List maintenance-heavy approaches to avoid
3. Identify brittle patterns
4. Suggest alternatives

**Output**: Section in main guide

---

### Phase 3: Template & Tool Creation (4-6 hours)

**Objective**: Production-ready templates for all extension types

#### Task 3.1: Agent Templates (1.5 hours)
**Templates to create**:
1. `agent-template.md` - Complete skeleton with all frontmatter
2. `agent-override-example.md` - How to override existing agent
3. `agent-category-example/` - New category structure

**Validation**: Create test agent using each template

**Output**: `templates/agent-*.md`

#### Task 3.2: Command Templates (1 hour)
**Templates to create**:
1. `command-template.md` - Complete command structure
2. `command-namespace-example.md` - Namespaced vladks command

**Validation**: Create test command using templates

**Output**: `templates/command-*.md`

#### Task 3.3: Hook Extension Templates (1 hour)
**Templates to create**:
1. `hook-extension-example.sh` - Custom hook logic
2. `hook-composition-example.sh` - Chaining multiple hooks

**Validation**: Test hooks in .claude-flow/hooks/

**Output**: `templates/hook-*.sh`

#### Task 3.4: Profile Templates (1 hour)
**Templates to create**:
1. `profile-schema.json` - Complete schema with all fields
2. `profile-minimal.json` - Minimal profile example
3. `profile-development.json` - Development profile
4. `profile-api-free.json` - API-free profile

**Validation**: Test profile loading (when implemented)

**Output**: `templates/profile-*.json`

#### Task 3.5: Build Patch Templates (0.5 hours)
**Templates to create**:
1. `build-patch-template.sh` - Safe patching pattern
2. `patch-version-tracker.json` - Track patch compatibility

**Validation**: Test patch application in build

**Output**: `templates/patch-*.sh`

---

### Phase 4: Documentation Synthesis (8-10 hours)

**Objective**: Create comprehensive EXTENSION-DEVELOPMENT-GUIDE.md

#### Task 4.1: Guide Structure & Outline (1 hour)
**Activities**:
1. Organize all findings into logical flow
2. Create detailed table of contents
3. Plan section dependencies and cross-references
4. Define terminology glossary

**Output**: Guide outline (skeleton)

#### Task 4.2: Part 1 - Architecture Overview (1.5 hours)
**Content** (~200 lines):
- System architecture diagram (ASCII art + description)
- Extension points map (table with all 5 systems)
- Loading order and precedence rules
- Profile system overview

**Output**: Part 1 complete

#### Task 4.3: Part 2 - Zero-Modification Extensions (2.5 hours)
**Content** (~400 lines):
- Adding new agents (step-by-step with examples)
- Adding slash commands (directory structure, templates)
- Extending hooks (custom logic without source changes)
- Adding MCP tools (tool registration, testing)
- Adding settings (configuration hierarchy)

**Each section includes**:
- Prerequisites
- Step-by-step procedure
- Working example
- Testing checklist
- Common issues

**Output**: Part 2 complete

#### Task 4.4: Part 3 - When Code Modification Required (1 hour)
**Content** (~300 lines):
- Safe modification patterns (wrappers, feature flags)
- Build-time patches (tracked, reversible)
- Patch management system (versioning, compatibility)
- Testing and rollback

**Output**: Part 3 complete

#### Task 4.5: Part 4 - Profile-Based Architecture (1.5 hours)
**Content** (~300 lines):
- Profile system design
- Profile JSON schema complete specification
- Feature toggle implementation
- Context optimization strategies
- Profile management (switching, inheritance)

**Output**: Part 4 complete

#### Task 4.6: Part 5 - Build & Package Process (1 hour)
**Content** (~400 lines):
- Build pipeline deep dive
- Customization injection points
- Package creation strategies
- Installation and validation

**Output**: Part 5 complete

#### Task 4.7: Part 6 - Maintenance Playbook (1 hour)
**Content** (~400 lines):
- Upstream sync workflow (fetch, review, resolve)
- Conflict categorization (safe vs manual files)
- Resolution patterns by file type
- Testing strategies (unit, integration, regression)
- Performance validation

**Output**: Part 6 complete

#### Task 4.8: Part 7 - Troubleshooting (0.5 hours)
**Content** (~200 lines):
- Common issues table (problem → diagnosis → solution)
- Debug techniques
- Cache clearing procedures
- Isolation testing

**Output**: Part 7 complete

---

### Phase 5: Validation & Testing (6-8 hours) ⭐ NEW PHASE

**Objective**: Validate all patterns, templates, and documentation with real implementations

#### Task 5.1: Template Validation (2 hours)
**Activities**:
1. Create test agent using agent template
2. Create test command using command template
3. Create test hook using hook template
4. Verify all templates produce working features

**Output**: Test implementations, validation report

#### Task 5.2: Pattern Testing (2 hours)
**Activities**:
1. Test each extension pattern from catalog
2. Measure maintenance cost (time to update on upstream change)
3. Validate zero-modification claims
4. Document any pattern limitations

**Output**: Pattern validation matrix

#### Task 5.3: Upstream Compatibility Testing (1.5 hours)
**Activities**:
1. Simulate upstream update (fetch changes from ruvnet/claude-flow)
2. Apply merge using documented strategies
3. Rebuild with customizations
4. Run test suite
5. Document conflicts and resolutions

**Output**: Compatibility test report

#### Task 5.4: Documentation Review (1 hour)
**Activities**:
1. Read EXTENSION-DEVELOPMENT-GUIDE.md end-to-end
2. Check all cross-references work
3. Verify all examples are complete
4. Test step-by-step procedures

**Output**: Documentation quality report

#### Task 5.5: Peer Review (0.5 hours)
**Activities**:
1. Review with fresh perspective (next day)
2. Identify unclear sections
3. Add missing examples
4. Polish language and formatting

**Output**: Final corrections

---

## 📋 Deliverables Structure

### Primary Documentation (Location: `vladks-drafts/questions/03-build-packaging/`)

#### Research Documentation (18 files)
```
research/
├── agent-system-architecture.md        (500 lines)
├── agent-override-patterns.md          (300 lines)
├── command-system-architecture.md      (400 lines)
├── command-naming-patterns.md          (200 lines)
├── hooks-system-complete.md            (600 lines)
├── hook-extension-patterns.md          (400 lines)
├── mcp-tools-architecture.md           (500 lines)
├── mcp-server-extension-guide.md       (400 lines)
├── settings-hierarchy-complete.md      (500 lines)
├── profile-system-specification.md     (800 lines)
├── profile-system-design.md            (600 lines)
├── build-system-complete.md            (500 lines)
├── dependency-architecture.md          (400 lines)
├── runtime-loader-analysis.md          (400 lines)
├── zero-modification-patterns.md       (700 lines)
├── upstream-sync-patterns.md           (500 lines)
├── extension-pattern-decision-tree.md  (300 lines)
└── patch-vs-override-decision.md       (300 lines)
```

**Total Research**: ~8,300 lines across 18 files

#### Templates (9 files)
```
templates/
├── agent-template.md
├── agent-override-example.md
├── agent-category-example/
├── command-template.md
├── command-namespace-example.md
├── hook-extension-example.sh
├── hook-composition-example.sh
├── profile-schema.json
├── profile-minimal.json
├── profile-development.json
├── profile-api-free.json
├── build-patch-template.sh
└── patch-version-tracker.json
```

#### Validation Reports (4 files)
```
validation/
├── template-validation-report.md
├── pattern-validation-matrix.md
├── upstream-compatibility-test.md
└── documentation-quality-report.md
```

### ⭐ Primary Deliverable
```
EXTENSION-DEVELOPMENT-GUIDE.md (~2000 lines)
```

**The Guide** - Complete reference structured as:
- Part 1: Architecture Overview (200 lines)
- Part 2: Zero-Modification Extensions (400 lines)
- Part 3: When Code Modification Required (300 lines)
- Part 4: Profile-Based Architecture (300 lines)
- Part 5: Build & Package Process (400 lines)
- Part 6: Maintenance Playbook (400 lines)
- Part 7: Troubleshooting & Patterns (200 lines)

---

## 🎯 Success Criteria

### Research Phase Complete When:
- ✅ All 6 subsystems fully documented with architecture diagrams
- ✅ Every extension point cataloged (agents, commands, hooks, MCP, settings)
- ✅ Decision matrices created for implementation strategies
- ✅ Templates created and tested for all extension types
- ✅ EXTENSION-DEVELOPMENT-GUIDE.md written (~2000 lines)
- ✅ Zero-modification patterns validated with real implementations
- ✅ All 18 research documents completed (~8300 lines total)

### Validation Phase Complete When:
- ✅ All templates tested with working implementations
- ✅ All patterns validated for maintainability
- ✅ Upstream compatibility tested with simulated merge
- ✅ Documentation reviewed and polished
- ✅ All examples verified as working

### Production Ready When:
- ✅ Guide enables extension development without questions
- ✅ All patterns tested with upstream v2.5.0-alpha.131
- ✅ Maintenance playbook prevents common errors
- ✅ Profile system specified and ready to implement
- ✅ Build-and-package agent can be created using the guide
- ✅ Documentation moved to `vladks/features/03-build-packaging/`

---

## ⏱️ Timeline Estimate

### Extended Research Phase: 26-36 hours
- **Phase 1**: Source Code Archaeology: 8-12 hours
  - Agent system: 2h
  - Command system: 1.5h
  - Hooks system: 2h
  - MCP integration: 2h
  - Config hierarchy: 1.5h
  - Build pipeline: 1h

- **Phase 2**: Pattern Discovery: 6-8 hours
  - Extension catalog: 3h
  - Maintenance strategy: 2h
  - Decision matrices: 1.5h
  - Anti-patterns: 0.5h

- **Phase 3**: Template Creation: 4-6 hours
  - Agent templates: 1.5h
  - Command templates: 1h
  - Hook templates: 1h
  - Profile templates: 1h
  - Build patches: 0.5h

- **Phase 4**: Documentation Synthesis: 8-10 hours
  - Guide outline: 1h
  - Part 1 (Architecture): 1.5h
  - Part 2 (Zero-mod): 2.5h
  - Part 3 (Code-mod): 1h
  - Part 4 (Profiles): 1.5h
  - Part 5 (Build): 1h
  - Part 6 (Maintenance): 1h
  - Part 7 (Troubleshooting): 0.5h

### Validation Phase: 6-8 hours
- Template validation: 2h
- Pattern testing: 2h
- Upstream compatibility: 1.5h
- Documentation review: 1h
- Peer review: 0.5h

### Refactoring Phase: 5-7 hours
- Compress research into final docs
- Create production templates
- Polish EXTENSION-DEVELOPMENT-GUIDE.md
- Move to vladks/features/

### **Total Estimate**: 37-51 hours (5-7 full work days)

---

## 🔗 Dependencies

### Investigation 01 (Local Build): ✅ Complete
- Provides build process understanding
- Installation context
- Testing infrastructure

### Investigation 05 (MCP Analysis): ⚠️ Helpful
- Understanding which MCP tools to include
- API-free configuration input
- Context optimization data

### Upstream Knowledge: Required
- TypeScript and Node.js ecosystem
- SWC build tooling
- Package management
- Git workflow patterns

---

## 📊 Expected Outputs Metrics

### Documentation Volume
- **Research Phase**: 18 files, ~8,300 lines (comprehensive)
- **Primary Deliverable**: 1 file, ~2,000 lines (EXTENSION-DEVELOPMENT-GUIDE.md)
- **Templates**: 13 files (working templates)
- **Validation**: 4 reports
- **Compression Ratio**: Research → Guide = 76% reduction (detail preserved in research)

### Knowledge Coverage
- **Extension Points**: 5 systems (agents, commands, hooks, MCP, settings)
- **Patterns**: 15-20 reusable patterns
- **Decision Matrices**: 4 comprehensive matrices
- **Templates**: 13 production-ready templates
- **Examples**: 30+ working code examples

---

## 🎓 Key Learning Goals

By completing this research, we will have definitive answers to:

1. **How to add features without touching upstream code** (agents, commands, hooks)
2. **When to use build-time vs runtime extension** (decision tree)
3. **How to maintain fork with minimal upstream conflict** (sync playbook)
4. **How to optimize context through profiles** (profile system design)
5. **How to package and distribute fork** (build & package process)
6. **How to troubleshoot extension issues** (debug cookbook)

---

## 🚀 Next Actions

### Immediate (Start Phase 1):
1. Read `src/agents/agent-loader.ts` completely
2. Document agent discovery mechanism
3. Create agent system architecture diagram
4. Test agent override scenarios

### Week 1 Goal:
- Complete Phase 1 (Source Code Archaeology)
- Start Phase 2 (Pattern Discovery)

### Week 2 Goal:
- Complete Phase 2 & 3
- Start Phase 4 (Documentation Synthesis)

### Week 3 Goal:
- Complete Phase 4 & 5 (Validation)
- Create EXTENSION-DEVELOPMENT-GUIDE.md

---

## 💡 Innovation Highlights

### What Makes This Research Special:

1. **Beyond Build Automation**: Not just "how to build", but "how to extend systematically"

2. **Zero-Modification First**: Prioritizes patterns that don't modify upstream code

3. **Maintenance-Focused**: Designed for long-term fork maintenance, not one-time setup

4. **Profile-Based**: Context optimization through intelligent feature filtering

5. **Comprehensive**: Covers ALL extension points (agents, commands, hooks, MCP, settings)

6. **Decision-Driven**: Provides decision trees and matrices, not just recipes

7. **Validated**: All patterns tested with real implementations

8. **Production-Ready**: Templates and examples are working code, not pseudocode

---

## 📌 Risk Mitigation

### Risk 1: Scope Creep
**Mitigation**: Strict adherence to 7 research areas, time-boxed phases

### Risk 2: Upstream API Changes
**Mitigation**: Document version compatibility, test against v2.5.0-alpha.131

### Risk 3: Incomplete Source Understanding
**Mitigation**: Iterative analysis with validation testing at each step

### Risk 4: Documentation Becoming Stale
**Mitigation**: Link docs to specific upstream version, include refresh procedures

---

## 🎯 Definition of Success

**This research is successful when:**

A developer can:
1. Add a new agent in 15 minutes using the guide
2. Add a new slash command in 10 minutes using the guide
3. Extend a hook in 20 minutes using the guide
4. Make decisions about extension strategy without asking questions
5. Sync with upstream updates in 30 minutes using the playbook
6. Troubleshoot extension issues using the cookbook

Without ever needing to:
- Modify upstream source code (except for tracked patches)
- Guess at file structures or schemas
- Search for extension points
- Debug mysterious loading issues
- Deal with unexpected upstream conflicts

---

**Investigation Owner**: vladks
**Created**: 2025-10-08
**Last Updated**: 2025-10-08
**Status**: 📋 Ready to Execute
**Estimated Completion**: 37-51 hours (5-7 full work days)
**Next Step**: Begin Phase 1, Task 1.1 (Agent Loading System)
