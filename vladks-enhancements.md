# vladks Fork Enhancements Manifest

**Purpose**: Track all modifications made to claude-flow in the vladks fork. This file is used by automation agents (upstream-sync, build-and-package) to intelligently handle merges and builds.

**Last Updated**: 2025-10-08
**Fork**: [vladimir-ks/claude-flow-vladks](https://github.com/vladimir-ks/claude-flow-vladks)
**Upstream**: [ruvnet/claude-flow](https://github.com/ruvnet/claude-flow)

---

## 📋 Modified Upstream Files

### CLAUDE.md (Root)
```yaml
status: CUSTOMIZED
vladks_changes:
  - lines: 3-34
    description: Fork information and vladks workflow
  - lines: 78-120
    description: File organization rules for vladks/
merge_strategy: MANUAL_WITH_HINTS
conflict_resolution: |
  1. Extract vladks fork section (lines 3-34)
  2. Accept upstream version as base
  3. Re-inject fork section at line 3
  4. Merge vladks workflow documentation
  5. Remove any duplicates
  6. Verify both instructions don't conflict
priority: HIGH
test_after_merge: "Verify CLAUDE.md loads correctly in Claude Code"
```

### .git/info/exclude
```yaml
status: EXTENDED
vladks_changes:
  - vladks-drafts/ exclusion (changed to tracked 2025-10-08)
  - workspace/ (not tracked)
  - Legacy local directories
merge_strategy: AUTO_MERGE_BOTH
conflict_resolution: |
  Combine exclusion patterns from both versions
  Keep vladks-specific exclusions
test_after_merge: "git status (verify correct files shown)"
```

---

## 🤖 Overridden Agents

*No agent overrides yet. When created, document here.*

**Template**:
```markdown
### agent-name
- **Original**: .claude/agents/agent-name.md
- **Override**: vladks/agents/agent-name.md
- **Reason**: [why overridden]
- **Changes**: [what was modified]
- **Merge Strategy**: Keep vladks version, review upstream for improvements
```

---

## 🚫 Disabled Commands (Per Profile)

### Profile: minimal
**Disabled Commands**:
- `/audit-flow:*` (all 7 commands)
- `/flow-nexus:*` (all 9 commands)
- `/trinity:*` (1 command)
- `/doc-*` (doc management commands)

**Reason**: Not needed for basic usage, reduces context

### Profile: api-free
**Disabled Commands**:
- All commands requiring Claude API
- All cloud-dependent commands

**Reason**: Working without paid API

### Profile: development
**Disabled Commands**:
- `/flow-nexus:*` (cloud features)
- Consensus protocol commands (not needed for local dev)

**Reason**: Local development focus

---

## 🛠️ Build-Time Patches

*No build patches yet. When created, document here.*

**Template**:
```markdown
### Patch Name
- **Script**: vladks/scripts/patch-name.sh
- **Target Files**:
  - src/file1.js
  - src/file2.ts
- **Purpose**: [why patching]
- **Applied**: During build process, before compilation
- **Revert**: [how to undo if needed]
```

---

## 🔄 Runtime Overrides

### vladks/ Directory Structure
- **vladks/agents/**: Custom agent definitions
- **vladks/features/**: Additional features loaded at runtime
- **vladks/docs/**: Fork-specific documentation
- **vladks/profiles/**: Profile configurations

**Loading Order**:
1. Load upstream (src/, .claude/agents/)
2. Check for vladks override in vladks/
3. Use vladks version if exists, otherwise use upstream

---

## 📦 Build Configuration

### Standard Build
```bash
npm run build
```
**Includes**: All upstream features + vladks/

### Minimal Build
```bash
PROFILE=minimal npm run build
```
**Includes**: Core features only, no cloud/API dependencies

### API-Free Build
```bash
PROFILE=api-free npm run build
```
**Includes**: Everything except API-dependent features

---

## 🔌 MCP Server Configuration

### Default Configuration
**Servers**:
- claude-flow (required)

**Optional**:
- flow-nexus (cloud features, API required)
- ruv-swarm (advanced coordination, optional)

### Profile-Based Configuration

#### minimal Profile
**MCP Servers**: None
**Reason**: Reduce context, local operation only

#### development Profile
**MCP Servers**: claude-flow (local tools only)
**Reason**: Development features, no cloud

#### full Profile
**MCP Servers**: All available
**Reason**: Testing and exploration

---

## 🎯 Profile Configurations

### minimal
**File**: vladks/profiles/minimal.json
**Purpose**: Absolute minimum for basic usage
**Context Cost**: ~500 tokens (vs 2.8k baseline)
**Agents**: 3 (coder, tester, reviewer)
**Commands**: 3 (help, version, init)
**MCP**: None

### development
**File**: vladks/profiles/development.json
**Purpose**: Local development
**Context Cost**: ~1k tokens
**Agents**: 5 (core development agents)
**Commands**: SPARC commands + git helpers
**MCP**: claude-flow (local only)

### api-free
**File**: vladks/profiles/api-free.json
**Purpose**: No paid API dependencies
**Context Cost**: ~800 tokens
**Agents**: Local agents only
**Commands**: No cloud commands
**MCP**: None

### full
**File**: vladks/profiles/full.json
**Purpose**: Everything enabled
**Context Cost**: ~3k tokens (baseline)
**Agents**: All 74
**Commands**: All 38
**MCP**: All servers

---

## 📁 vladks Directory Structure

```
vladks/
├── agents/              # Custom agent definitions
│   ├── install-local-build.md (planned)
│   ├── upstream-sync.md (planned)
│   └── build-and-package.md (planned)
├── features/            # Additional features
│   └── profile-system/ (planned)
├── profiles/            # Profile configurations
│   ├── minimal.json (planned)
│   ├── development.json (planned)
│   ├── api-free.json (planned)
│   └── full.json (planned)
├── docs/                # Fork documentation
├── CLAUDE.md            # vladks production rules
└── README.md            # vladks enhancements index
```

```
vladks-drafts/
├── questions/           # Active investigations
│   ├── 01-local-build-installation/
│   ├── 02-upstream-sync-automation/
│   ├── 03-build-packaging/
│   ├── 04-profile-system/
│   └── 05-mcp-server-analysis/
├── research/            # Investigation findings
├── experiments/         # Prototypes
├── ideas/               # Enhancement proposals
├── CLAUDE.md            # vladks research rules
└── README.md            # WIP index
```

---

## 🔄 Upstream Sync Strategy

### Safe Files (Auto-Merge)
- Documentation not customized by vladks
- Test files not modified
- Example files
- New files added by upstream

### Manual Files (Require Review)
- CLAUDE.md (vladks customized)
- Files listed in "Modified Upstream Files" section
- package.json (if dependencies changed)
- Build configuration files

### vladks-Only Files (Never Conflict)
- vladks/
- vladks-drafts/
- workspace/
- .git/info/exclude

### Conflict Resolution Workflow
1. upstream-sync agent reads this file
2. Categorizes conflicted files
3. Auto-resolves safe files
4. Reports manual files with hints from this manifest
5. Rebuilds after resolution
6. Runs tests
7. Reports status

---

## 🧪 Testing After Changes

### After Upstream Merge
```bash
# Rebuild
npm run build

# Run tests
npm test

# Test vladks features
# (Add vladks-specific tests here)

# Verify key functionality
npx claude-flow@alpha --version
npx claude-flow@alpha init --help
```

### After vladks Customizations
```bash
# Build with customizations
npm run build

# Test custom agents
# (Test agent spawning)

# Test profile system
# (If implemented)

# Verify no regressions
npm test
```

---

## 📊 Maintenance Log

### 2025-10-08: Initial Setup
- Created vladks/ and vladks-drafts/ directory structure
- Updated root CLAUDE.md with fork information
- Configured .git/info/exclude for local-only files
- Created 5 investigations (01-05)
- Established manifest tracking system

### Future Entries
*Log all significant changes here*

---

## 🎯 Planned Enhancements

### Phase 1 (Current)
- [ ] Investigation 01: Local build and installation
- [ ] Investigation 02: Upstream sync automation
- [ ] Investigation 03: Build and packaging
- [ ] Investigation 04: Profile system
- [ ] Investigation 05: MCP server analysis

### Phase 2 (After Investigations)
- [ ] Implement profile system
- [ ] Create install-local-build agent
- [ ] Create upstream-sync agent
- [ ] Create build-and-package agent
- [ ] Optimize for API-free usage

### Phase 3 (Future)
- [ ] Additional custom agents as needed
- [ ] Advanced features based on usage
- [ ] Integration improvements
- [ ] Performance optimizations

---

## 📝 Notes for Automation Agents

### For upstream-sync Agent
- Read "Modified Upstream Files" section
- Use "Merge Strategy" hints for each file
- Follow "Conflict Resolution Workflow"
- Test using "Testing After Changes"

### For build-and-package Agent
- Apply "Build-Time Patches" if any
- Include "Runtime Overrides" from vladks/
- Use "Build Configuration" settings
- Package according to active profile

### For profile-switcher
- Read "Profile Configurations" section
- Load appropriate MCP servers
- Enable/disable agents as specified
- Enable/disable commands as specified

---

**This manifest is the source of truth for all vladks fork modifications.**
**Keep it updated as changes are made.**
