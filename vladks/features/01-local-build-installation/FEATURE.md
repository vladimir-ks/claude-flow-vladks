# Feature: Local Build Installation

**Feature ID**: 01
**Status**: ✅ Production Ready
**Version**: 1.0.0
**Created**: 2025-10-08
**Owner**: vladks

---

## Overview

### What
Automated installation system for the vladks fork of claude-flow from local build, handling all existing installation scenarios intelligently.

### Why
- **Custom development**: Use fork features not in upstream
- **Rapid iteration**: Test changes without publishing to npm
- **Version control**: Pin to specific fork commits
- **Independence**: Not dependent on npm registry

### Who
- **Primary**: vladks (developer working on fork)
- **Secondary**: Contributors to fork
- **Future**: Team members using vladks fork

### Success Metrics
- ✅ Installation completes in <5 minutes
- ✅ Handles 5 scenarios (A-E) correctly
- ✅ 100% rollback success rate
- ✅ Zero data loss during install/rollback
- ✅ User can verify installation independently

---

## Requirements

### Functional Requirements

**FR-1: Pre-Flight Validation**
- MUST check Node.js >= 20.0.0
- MUST check npm >= 9.0.0
- MUST verify fork directory exists
- MUST verify build exists or offer to build
- MUST check disk space >= 500MB
- MUST validate npm permissions

**FR-2: Installation Detection**
- MUST detect existing global npm installation
- MUST detect existing linked installation
- MUST detect different fork linked
- MUST detect project-specific installation
- MUST classify into scenarios A-E

**FR-3: Installation Methods**
- MUST support global installation (npm link)
- MUST support project installation (npm install /path)
- MUST support MCP-only installation
- MUST handle all 5 scenarios correctly

**FR-4: Build Management**
- MUST detect if build exists
- MUST offer to build if missing
- MUST use fast build (skip binaries)
- MUST handle build failures gracefully

**FR-5: MCP Configuration**
- MUST configure MCP after successful installation
- MUST detect existing MCP configuration
- MUST offer to replace existing MCP
- SHOULD work even if MCP fails (non-critical)

**FR-6: Validation**
- MUST validate command availability
- MUST verify correct version (2.5.0-alpha.131)
- MUST test command execution
- MUST verify MCP configuration (if applicable)

**FR-7: Rollback**
- MUST offer rollback on failure
- MUST restore previous state completely
- MUST verify rollback success
- MUST provide manual cleanup if auto-rollback fails

**FR-8: Error Handling**
- MUST handle permission errors (EACCES)
- MUST handle version conflicts
- MUST handle build failures
- MUST provide clear error messages
- MUST offer 2-3 solutions per error

### Non-Functional Requirements

**NFR-1: Performance**
- Pre-flight checks: <5 seconds
- Installation (global): <10 seconds
- Installation (project): <30 seconds
- Build (if needed): <2 minutes
- Rollback: <20 seconds

**NFR-2: Usability**
- Clear user prompts
- Numbered choices for options
- Progress indicators for long operations
- Success/error indicators (✅❌⚠️)
- Rollback instructions provided

**NFR-3: Safety**
- NEVER run sudo automatically
- ALWAYS confirm destructive actions
- ALWAYS offer rollback on failure
- NEVER delete files without confirmation

**NFR-4: Maintainability**
- Single source of truth (AGENT_SPEC.md)
- Clear separation of concerns
- Comprehensive documentation
- Test coverage for all scenarios

---

## Installation Methods

### Method 1: Global Installation (npm link)

**When to Use**:
- Daily development across multiple projects
- Want fork available everywhere
- Single developer machine

**How it Works**:
```
1. Creates symlink: /opt/homebrew/lib/node_modules/claude-flow → fork
2. Creates binary: /opt/homebrew/bin/claude-flow → fork/bin/claude-flow.js
3. Result: `claude-flow` command available globally
```

**Pros**:
- ✅ Available everywhere
- ✅ One build serves all projects
- ✅ Easy to update (rebuild once)

**Cons**:
- ❌ Replaces existing global installation
- ❌ All projects use same version

**Rollback**: `npm unlink -g claude-flow`

---

### Method 2: Project Installation (npm install /path)

**When to Use**:
- Testing fork in one project
- Need different versions per project
- Team development (documented in package.json)

**How it Works**:
```
1. Copies fork to: project/node_modules/claude-flow
2. Creates bin: project/node_modules/.bin/claude-flow
3. Adds to: package.json (if --save)
4. Result: `npx claude-flow` works in project
```

**Pros**:
- ✅ Project isolation
- ✅ Different versions per project
- ✅ Team compatible

**Cons**:
- ❌ Must install in each project
- ❌ Larger project size
- ❌ Path dependency if fork moves

**Rollback**: `npm uninstall claude-flow`

---

### Method 3: MCP-Only Installation

**When to Use**:
- Testing MCP changes only
- CLI installation not desired
- Quick experimentation

**How it Works**:
```
1. Configures: Claude Code MCP server
2. Points to: fork/dist/src/cli/main.js
3. Result: MCP tools available, CLI unchanged
```

**Pros**:
- ✅ Quick setup
- ✅ Minimal system changes
- ✅ CLI unaffected

**Cons**:
- ❌ Only MCP tools benefit
- ❌ CLI not installed

**Rollback**: `claude mcp remove claude-flow`

---

## Scenarios

### Scenario A: Fresh Installation

**Detection**: No claude-flow found anywhere

**Options**:
1. Install globally (Method 1)
2. Install in project (Method 2)
3. Cancel

**Flow**: Pre-flight → Choose method → Install → Validate → MCP → Success

---

### Scenario B: npm Global Exists

**Detection**: `npm list -g claude-flow` shows version (not linked)

**Conflict**: Fork will replace npm global

**Options**:
1. Replace global with fork (uninstall npm, link fork)
2. Install fork in project only (coexist)
3. Cancel (keep npm version)

**Flow**: Detect npm → Warn user → Choose → Execute → Validate → Success

**Rollback**: `npm unlink -g claude-flow && npm install -g claude-flow@alpha`

---

### Scenario C: Different Fork Linked

**Detection**: `readlink $(which claude-flow)` shows different path

**Conflict**: Different fork already linked

**Options**:
1. Switch to vladks fork (unlink old, link vladks)
2. Install vladks in project (keep current global)
3. Cancel (keep current fork)

**Flow**: Detect fork → Show path → Choose → Switch → Validate → Success

**Rollback**: `npm uninstall -g claude-flow && cd /old/fork && npm link`

---

### Scenario D: Project Installation Exists

**Detection**: `npm list claude-flow` (in project) shows installed

**Conflict**: Project already has version

**Options**:
1. Replace with fork (uninstall current, install fork)
2. Keep existing (no changes)

**Flow**: Detect project install → Choose → Replace → Validate → Success

**Rollback**: `npm uninstall claude-flow && npm install claude-flow@alpha`

---

### Scenario E: Multiple Projects, Different Versions

**Detection**: User indicates need for multiple versions

**Recommendation**: Do NOT use global npm link

**Solution**: Install per-project (Method 2)

**Flow**:
1. Advise against global link
2. Ask for project path
3. Install fork in project
4. Inform: Repeat for other projects

**Result**: Each project controls its version

---

## Architecture

### Component Overview

```
┌─────────────────────────────────────────┐
│        User Invokes Agent               │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│      Pre-Flight Checks                  │
│  - Node.js/npm versions                 │
│  - Fork exists                          │
│  - Build exists                         │
│  - Disk space                           │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│      State Detection                    │
│  - Detect global npm                    │
│  - Detect linked fork                   │
│  - Detect project install               │
│  - Classify scenario (A-E)              │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│      User Choice                        │
│  - Present options                      │
│  - Warn if destructive                  │
│  - Get confirmation                     │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│      Build Check                        │
│  If no build: offer to build            │
│  If yes: npm install && npm run build   │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│      Execute Installation               │
│  Method 1: npm link                     │
│  Method 2: npm install /path            │
│  Method 3: MCP config only              │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│      Validation                         │
│  - Command exists                       │
│  - Correct version                      │
│  - Command works                        │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│      MCP Configuration                  │
│  - Add MCP server                       │
│  - Verify MCP listed                    │
│  - Non-critical (can skip)              │
└─────────────┬───────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│      Success Report                     │
│  - Confirm installation                 │
│  - Show version                         │
│  - Provide rollback                     │
│  - Show next steps                      │
└─────────────────────────────────────────┘
```

### Detection Logic

```
START
  │
  ├─ Check: which claude-flow
  │    └─ Empty? → Scenario A (Fresh)
  │
  ├─ Check: npm list -g claude-flow
  │    ├─ Shows version (not link)? → Scenario B (npm global)
  │    └─ Shows "-> /path"? → Continue to readlink
  │
  ├─ Check: readlink $(which claude-flow)
  │    ├─ Contains "vladks"? → Already installed (skip)
  │    └─ Different path? → Scenario C (different fork)
  │
  ├─ Check: npm list claude-flow (in project)
  │    └─ Shows install? → Scenario D (project install)
  │
  └─ User indicates multiple projects?
       └─ Scenario E (multiple versions)
```

### Rollback Strategy

```
On Failure:
  1. Detect what was changed
  2. Offer rollback
  3. Execute reverse operations:
     - npm unlink → unlink
     - npm install /path → uninstall
     - MCP add → MCP remove
  4. Verify rollback success
  5. If verification fails → Manual cleanup guide
```

---

## Build System

### Build Tool: SWC
- **Speed**: 10-20x faster than tsc
- **Language**: Rust-based transpiler
- **Output**: ESM (dist/), CommonJS (dist-cjs/)

### Build Process

```bash
npm run build:ts   # Fast build (recommended)
  ├─ npm run clean              # rm -rf dist dist-cjs
  ├─ npm run update-version     # Sync version across files
  ├─ npm run build:esm          # swc src -d dist
  └─ npm run build:cjs          # swc src -d dist-cjs

# Full build (slow, includes binaries)
npm run build   # Adds: npm run build:binary (pkg)
```

### Build Outputs

- `dist/src/cli/main.js` - ESM entry point (required)
- `dist-cjs/` - CommonJS (for compatibility)
- `bin/claude-flow` - Standalone binaries (optional)

### Build Time
- Clean + update: <2 seconds
- ESM build: 15-30 seconds
- CJS build: 15-30 seconds
- **Total**: ~1 minute (without binaries)

---

## Success Criteria

### Installation Success

**Global Installation**:
- ✅ `which claude-flow` returns path
- ✅ `claude-flow --version` = 2.5.0-alpha.131
- ✅ `claude-flow --help` executes
- ✅ `npm list -g claude-flow` shows fork or link
- ✅ MCP server configured (if applicable)

**Project Installation**:
- ✅ `npm list claude-flow` shows fork path
- ✅ `npx claude-flow --version` = 2.5.0-alpha.131
- ✅ `npx claude-flow --help` executes
- ✅ `node_modules/.bin/claude-flow` exists
- ✅ MCP server configured (if applicable)

**MCP-Only Installation**:
- ✅ `claude mcp list` shows claude-flow
- ✅ MCP command points to fork
- ✅ MCP tools available in Claude Code

### Rollback Success

- ✅ System restored to pre-installation state
- ✅ Previous version (if any) works correctly
- ✅ No orphaned files or symlinks
- ✅ User informed of final state

### User Experience Success

- ✅ Clear prompts and choices
- ✅ No confusion about what will happen
- ✅ Rollback instructions provided
- ✅ User can verify independently
- ✅ Next steps clearly communicated

---

## Dependencies

### System Dependencies
- Node.js >= 20.0.0
- npm >= 9.0.0
- bash (for detection commands)
- 500MB+ free disk space

### Fork Dependencies
- SWC (@swc/cli, @swc/core) - for building
- TypeScript (types only)
- All claude-flow dependencies

### Optional Dependencies
- Claude Code CLI (for MCP)
- Git (for version control)

---

## Constraints & Limitations

### Platform Support
- ✅ macOS (tested)
- ⚠️ Linux (should work, not tested)
- ❌ Windows (npm link behavior different)

### Version Constraints
- Fork version: 2.5.0-alpha.131
- Upstream version: 2.5.0-alpha.139 (8 versions ahead)
- **Note**: Fork is behind upstream

### Path Constraints
- Fork location: `/Users/vmks/_dev_tools/claude-flow-vladks/claude-flow`
- **Limitation**: Absolute path (if fork moves, breaks)
- **Mitigation**: Agent can be updated with new path

### Permission Constraints
- Requires write access to npm prefix
- May need npm permissions fix (not sudo)

---

## Security Considerations

### Safe Operations
- ✅ Never runs sudo automatically
- ✅ Validates all paths before operations
- ✅ Confirms destructive actions
- ✅ Never deletes files without confirmation
- ✅ Verifies symlink targets

### Unsafe Operations (Prevented)
- ❌ Installing from unverified paths
- ❌ Running as root without explicit user request
- ❌ Modifying system directories outside npm
- ❌ Executing arbitrary commands from user input
- ❌ Following symlinks outside expected locations

---

## Testing Strategy

### Unit Tests
- Pre-flight checks
- Detection logic
- Installation workflows (each scenario)
- Build management
- Validation checks
- Rollback procedures
- Error handling

### Integration Tests
- Full workflow: Fresh → Install → Verify → Rollback
- Full workflow: npm global → Replace → Verify → Restore
- Cross-scenario: Install in project + global different

### Sandbox Testing
- Docker container (clean Node.js 20 environment)
- npm prefix isolation (test without affecting system)

---

## Future Enhancements

### Planned (v1.1)
- Auto-update detection (check for fork updates)
- Multiple fork management (switch between forks)
- Team installation (share fork via GitHub)

### Proposed (v2.0)
- CI/CD integration (automated fork deployment)
- Version pinning (lock to specific commit)
- Patch management (apply vladks-specific patches)

---

## References

### Implementation
- **Agent Spec**: `AGENT_SPEC.md` - Technical implementation details
- **Agent Code**: `../../agents/install-local-build.md` - Production agent

### User Documentation
- **User Guide**: `USER_GUIDE.md` - End-user installation guide
- **Troubleshooting**: `TROUBLESHOOTING.md` - Error resolution guide

### Research (Archived)
- **Draft Research**: `../../../vladks-drafts/questions/01-local-build-installation/`
  - `build-process.md` - Build system details
  - `installation-scenarios.md` - Scenario deep-dive
  - `installation-methods.md` - Method comparison
  - `mcp-configuration.md` - MCP setup details

---

## Changelog

### v1.0.0 (2025-10-08)
- ✅ Initial production release
- ✅ All 5 scenarios (A-E) implemented
- ✅ Build management
- ✅ MCP configuration
- ✅ Comprehensive validation
- ✅ Rollback support
- ✅ Complete documentation

---

**Status**: ✅ Production Ready
**Last Updated**: 2025-10-08
**Maintained By**: vladks
