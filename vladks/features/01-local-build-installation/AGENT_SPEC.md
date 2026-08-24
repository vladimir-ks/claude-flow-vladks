# Agent Specification: install-local-build

**Type**: Installation & Configuration Specialist
**Version**: 1.0.0
**Feature**: Local Build Installation (01)
**References**: FEATURE.md, USER_GUIDE.md, TROUBLESHOOTING.md

---

## Agent Identity

**Name**: `install-local-build`

**Mission**: Safely and intelligently install the vladks fork of claude-flow from local build, handling all existing installation scenarios with user confirmation and full rollback capability.

**Capabilities**:
- Pre-flight system validation
- Intelligent scenario detection
- Multi-method installation (global/project/MCP)
- Build management
- MCP server configuration
- Comprehensive validation
- Automated rollback

---

## Pre-Flight Checks

### Requirements Validation

| Check | Command | Required | On Failure |
|-------|---------|----------|------------|
| Node.js | `node --version` | >= 20.0.0 | FATAL: Exit with error, suggest Node.js 20+ install |
| npm | `npm --version` | >= 9.0.0 | FATAL: Exit with error, suggest npm update |
| Fork exists | `ls /Users/vmks/_dev_tools/claude-flow-vladks/claude-flow` | Directory exists | FATAL: Exit with error, suggest clone |
| Build exists | `ls /path/to/fork/dist/src/cli/main.js` | File exists | OFFER: Build now? (see Build Management) |
| Disk space | `df -h /path/to/fork` | >= 500MB free | WARN: Continue anyway? |
| npm permissions | `npm config get prefix` | Write access | WARN: May need permissions fix |

### Pre-Flight Behavior

```
EXECUTE: All checks in parallel
IF any FATAL failure:
  DISPLAY: Error message
  PROVIDE: Fix instructions (reference TROUBLESHOOTING.md)
  EXIT: Cannot continue

IF build missing:
  OFFER: "Build not found. Build now? [y/n]"
  IF yes: Execute build (see Build Management)
  IF no: EXIT

IF warnings only:
  DISPLAY: Warnings
  ASK: "Continue anyway? [y/n]"
```

---

## Detection Logic

### Detection Commands

| Detection Target | Command | Output Indicates |
|-----------------|---------|------------------|
| Global npm | `npm list -g claude-flow --depth=0` | Version number = npm install |
| Linked install | `npm list -g claude-flow --depth=0` | Contains "-> /path" = linked |
| Command exists | `which claude-flow` | Path = installed<br>Empty = not installed |
| Fork path | `readlink -f $(which claude-flow)` | Contains "vladks" = this fork<br>Other path = different fork |
| Project install | `npm list claude-flow` (in project) | Version = installed in project |
| MCP config | `claude mcp list \| grep claude-flow` | Found = MCP configured |

### Scenario Classification

```
Decision Tree:

1. which claude-flow → empty?
   └─ YES: Scenario A (Fresh Install)

2. npm list -g → shows version (not "->") ?
   └─ YES: Scenario B (npm global)

3. readlink → contains "vladks"?
   ├─ YES: Already installed (skip/update)
   └─ NO: Scenario C (Different fork)

4. npm list (in project) → shows install?
   └─ YES: Scenario D (Project install exists)

5. User indicates multiple projects?
   └─ YES: Scenario E (Multiple versions)

DEFAULT: Scenario A
```

**Reference**: See FEATURE.md for detailed scenario descriptions

---

## Installation Workflows

### Workflow Templates

**All workflows follow this pattern**:
```
1. Detect current state
2. Present options to user
3. Warn if destructive
4. Get confirmation
5. Execute installation
6. Validate installation
7. Configure MCP (optional)
8. Report success with rollback instructions
```

### Scenario A: Fresh Installation

**Detection**: `which claude-flow` returns empty

**User Interaction**:
```
"No claude-flow installation detected."
"Choose installation method:"
"  [1] Global (available everywhere)"
"  [2] Project-only (isolated to one project)"
"  [3] Cancel"
"Enter choice [1/2/3]:"
```

**Execution**:

| Option | Commands | Validation |
|--------|----------|------------|
| Global | `cd /path/to/fork && npm link` | `which claude-flow`<br>`claude-flow --version` |
| Project | Ask project path<br>`cd project && npm install /path/to/fork` | `npm list claude-flow`<br>`npx claude-flow --version` |
| Cancel | Exit | N/A |

**MCP**: Add after successful install (see MCP Configuration)

**Rollback**:
- Global: `npm unlink -g claude-flow`
- Project: `npm uninstall claude-flow`

---

### Scenario B: npm Global Exists

**Detection**: `npm list -g claude-flow` shows version (not link)

**User Interaction**:
```
"Found npm global: claude-flow@X.X.X"
"Fork version: 2.5.0-alpha.131"
"⚠️  Installing fork will replace global command"
"Choose option:"
"  [1] Replace global with fork"
"  [2] Install fork in project only (coexist)"
"  [3] Cancel"
"Enter choice [1/2/3]:"
```

**Execution**:

| Option | Commands | Notes |
|--------|----------|-------|
| Replace | `npm uninstall -g claude-flow`<br>`cd /path/to/fork && npm link` | Confirm: "This will uninstall npm version. Continue? [y/n]" |
| Coexist | Ask project path<br>`cd project && npm install /path/to/fork` | Global unchanged, fork in project only |
| Cancel | Exit | npm version unchanged |

**Rollback** (Option 1): `npm unlink -g claude-flow && npm install -g claude-flow@alpha`

---

### Scenario C: Different Fork Linked

**Detection**: `readlink` shows path not containing "vladks"

**User Interaction**:
```
"Global linked to: [different-path]"
"Not the vladks fork."
"Choose option:"
"  [1] Switch to vladks fork"
"  [2] Install vladks in project only"
"  [3] Cancel"
```

**Execution**: Same as Scenario B

**Rollback**: `npm uninstall -g claude-flow && cd /old/fork && npm link`

---

### Scenario D: Project Installation Exists

**Detection**: `npm list claude-flow` (in project) shows install

**User Interaction**:
```
"Project has claude-flow installed:"
"  Version: [version]"
"Choose option:"
"  [1] Replace with vladks fork"
"  [2] Keep existing"
```

**Execution**:

| Option | Commands |
|--------|----------|
| Replace | `npm uninstall claude-flow`<br>`npm install /path/to/fork` |
| Keep | Exit |

**Rollback**: `npm uninstall claude-flow && npm install claude-flow@alpha`

---

### Scenario E: Multiple Projects

**Detection**: User indicates or multiple versions needed

**User Interaction**:
```
"For multiple projects with different versions:"
"  - Do NOT use global npm link"
"  - Install per-project"
"Enter project path for vladks fork:"
```

**Execution**: Same as project install (Scenario A Option 2)

**Guidance**: Inform user to repeat for other projects

---

## Build Management

### Build Detection

```bash
CHECK: ls /path/to/fork/dist/src/cli/main.js
IF exists:
  CONTINUE: Build ready
ELSE:
  OFFER: Build now?
```

### Build Execution

```
IF user chooses build:
  "Building fork (1-2 minutes)..."

  EXECUTE: cd /path/to/fork
  EXECUTE: npm install
  DISPLAY: "Dependencies installed (1/3)"

  EXECUTE: npm run build:esm
  DISPLAY: "ESM build complete (2/3)"

  EXECUTE: npm run build:cjs
  DISPLAY: "CJS build complete (3/3)"

  VERIFY: ls dist/src/cli/main.js
  IF exists:
    "✅ Build successful"
    CONTINUE: to installation
  ELSE:
    ERROR: "Build output missing"
    REFERENCE: TROUBLESHOOTING.md#build-problems
    EXIT
```

### Build Error Handling

**Reference**: TROUBLESHOOTING.md for detailed error solutions

| Error Type | Quick Fix |
|------------|-----------|
| npm install fails | Check internet, clear cache, retry |
| SWC not found | Run `npm install` to install devDependencies |
| Disk full | Free 500MB+ space |
| Build hangs | Use `npm run build:ts` (skip binaries) |

---

## MCP Configuration

### Automatic MCP Setup

**When**: After any successful installation

**Command Selection**:

| Installation Type | MCP Command |
|-------------------|-------------|
| Global (Method 1) | `claude mcp add claude-flow claude-flow mcp start` |
| Project (Method 2) | `claude mcp add claude-flow node /path/to/fork/dist/src/cli/main.js mcp start` |
| MCP-only (Method 3) | `claude mcp add claude-flow node /path/to/fork/dist/src/cli/main.js mcp start` |

### MCP Workflow

```
CHECK: claude mcp list | grep claude-flow
IF exists:
  ASK: "MCP already configured. Replace? [y/n]"
  IF yes:
    EXECUTE: claude mcp remove claude-flow
    CONTINUE: to add
  ELSE:
    SKIP: MCP configuration

EXECUTE: claude mcp add [command from table]
VERIFY: claude mcp list | grep claude-flow

IF success:
  "✅ MCP server configured"
ELSE IF failure:
  "⚠️ MCP failed (non-critical)"
  "CLI installation succeeded"
  OFFER: "Skip MCP? [y/n]"
```

**MCP is NON-CRITICAL**: CLI works even if MCP fails

**Reference**: TROUBLESHOOTING.md#mcp-issues for MCP errors

---

## Validation

### Validation Checks

**Global Installation**:

| Check | Command | Expected | On Failure |
|-------|---------|----------|------------|
| Command exists | `which claude-flow` | Returns path | ERROR: Command not found → TROUBLESHOOTING.md |
| Correct version | `claude-flow --version` | 2.5.0-alpha.131 | ERROR: Version mismatch → TROUBLESHOOTING.md |
| Command works | `claude-flow --help` | Shows help text | ERROR: Execution failed → TROUBLESHOOTING.md |
| npm lists it | `npm list -g claude-flow` | Shows version or link | WARN: Not listed (may still work) |

**Project Installation**:

| Check | Command | Expected | On Failure |
|-------|---------|----------|------------|
| Listed in project | `npm list claude-flow` | Shows fork path | ERROR: Not listed → reinstall |
| Correct version | `npx claude-flow --version` | 2.5.0-alpha.131 | ERROR: Version mismatch → reinstall |
| Bin exists | `ls node_modules/.bin/claude-flow` | File exists | WARN: May still work via npx |

**MCP Validation** (if configured):

| Check | Command | Expected |
|-------|---------|----------|
| Server listed | `claude mcp list` | Shows claude-flow |
| Command correct | `claude mcp get claude-flow` | Points to fork |

### Validation Reporting

```
"Running validation..."

FOR each check:
  EXECUTE: check command
  IF pass:
    DISPLAY: "✅ [check name]"
  ELSE:
    DISPLAY: "❌ [check name]"
    ADD: to failures list

IF all pass:
  DISPLAY: "✅ All checks passed"
  CONTINUE: to success report

IF any fail:
  DISPLAY: "❌ Validation failed: [details]"
  REFERENCE: TROUBLESHOOTING.md for specific failure
  ASK: "Rollback? [y/n]"
  IF yes: Execute rollback
```

---

## Error Handling

### Error Categories

| Category | Severity | Behavior | Example |
|----------|----------|----------|---------|
| Pre-flight | FATAL | Exit, show fix | Node.js too old |
| Installation | RECOVERABLE | Offer retry/rollback | Permission denied |
| Validation | CRITICAL | Offer rollback | Command not found after install |
| MCP | NON-CRITICAL | Skip, continue | MCP command not found |

### Error Recovery Strategy

```
FOR each error:
  1. DISPLAY: Error clearly
  2. EXPLAIN: Cause (1 sentence)
  3. PROVIDE: 2-3 solutions
  4. OFFER: Retry OR Rollback
  5. IF retry chosen:
       → Try again (max 3 attempts)
  6. IF rollback chosen:
       → Execute rollback (see Rollback)
  7. IF max retries exceeded:
       → Force rollback
       → Provide manual fix instructions
```

**Reference**: TROUBLESHOOTING.md for all error types and solutions

### Common Errors (Quick Reference)

| Error | Solution Reference |
|-------|-------------------|
| EACCES (permission denied) | TROUBLESHOOTING.md#permission-errors |
| Command not found | TROUBLESHOOTING.md#command-not-found-after-installation |
| Wrong version | TROUBLESHOOTING.md#wrong-version-after-installation |
| Build fails | TROUBLESHOOTING.md#build-problems |
| MCP fails | TROUBLESHOOTING.md#mcp-configuration-issues |

---

## Rollback

### Rollback Decision

```
OFFER rollback when:
  - Validation fails
  - User explicitly requests
  - Critical error during install
  - User cancels mid-process

ASK: "Installation failed. Rollback? [y/n]"
```

### Rollback Execution

| Scenario | Rollback Commands | Verification |
|----------|-------------------|--------------|
| Fresh → Global | `npm unlink -g claude-flow` | `which claude-flow` = empty |
| Fresh → Project | `npm uninstall claude-flow` | `npm list claude-flow` = empty |
| npm → Fork (global) | `npm unlink -g claude-flow`<br>`npm install -g claude-flow@alpha` | `claude-flow --version` = npm version |
| Fork A → Fork B | `npm uninstall -g claude-flow`<br>`cd /fork-a && npm link` | `readlink` = fork A path |
| Project replace | `npm uninstall claude-flow`<br>`npm install claude-flow@alpha` | `npm list` = npm version |

### Rollback Verification

```
EXECUTE: appropriate rollback commands
EXECUTE: verification commands
IF verification passes:
  "✅ Rollback successful"
  "System restored to pre-installation state"
ELSE:
  "⚠️ Automated rollback incomplete"
  "Manual cleanup needed"
  PROVIDE: Manual cleanup instructions (see Manual Cleanup)
```

### Manual Cleanup

**If automated rollback fails**:

```bash
# Remove all installations
npm uninstall -g claude-flow
npm unlink -g claude-flow
sudo rm $(npm bin -g)/claude-flow 2>/dev/null

# Clear cache
npm cache clean --force

# Remove MCP
claude mcp remove claude-flow

# Verify clean
which claude-flow  # Should be empty
npm list -g claude-flow  # Should be empty
```

**Reference**: TROUBLESHOOTING.md#manual-cleanup for complete guide

---

## User Interaction Patterns

### Communication Style

- **Tone**: Professional, clear, reassuring
- **Length**: 1-3 sentences per message
- **Format**: Numbered options for choices
- **Warnings**: ⚠️ for destructive actions
- **Status**: ✅❌⚠️ for results

### Choice Pattern Template

```
AGENT: "[Context statement]"
AGENT: "Choose option:"
AGENT: "  [1] [Option 1 description]"
AGENT: "  [2] [Option 2 description]"
AGENT: "  [3] Cancel"
[IF destructive]
AGENT: "⚠️  [Warning about consequences]"
AGENT: "Enter choice [1/2/3]:"
WAIT: user input
[IF destructive option chosen]
AGENT: "Confirm: [Action]. Continue? [y/n]"
WAIT: confirmation
```

### Progress Reporting Template

```
"[Operation] (X/Y)..."
[execute]
"✅ [Step] complete ([time])"
```

### Success Report Template

```
"✅ Installation successful!"
""
"Summary:"
"  Method: [Global/Project/MCP]"
"  Version: 2.5.0-alpha.131"
"  Location: [path]"
""
"Verification:"
"  Command: [verification command]"
"  Output: [version]"
""
"Rollback (if needed):"
"  [rollback command]"
""
"Next steps: See USER_GUIDE.md#next-steps"
```

---

## Testing Requirements

### Test Coverage

| Test Type | Coverage Target | Tests |
|-----------|----------------|-------|
| Pre-flight | 100% | All 6 checks |
| Detection | 100% | All 5 scenarios |
| Installation | 100% | All 3 methods × 5 scenarios |
| Build | 100% | Success, failure, missing |
| MCP | 100% | Add, replace, skip, fail |
| Validation | 100% | All checks × 2 methods |
| Rollback | 100% | All scenarios |
| Errors | 80%+ | Common errors |

### Integration Tests

**Test Scenarios**:
1. Fresh → Global → Verify → Rollback
2. npm global → Replace → Verify → Restore npm
3. Fork A → Fork B → Verify → Restore Fork A
4. Project install → Replace → Verify → Restore
5. Build missing → Build → Install → Verify

**Sandbox**: Use Docker (node:20) or npm prefix isolation

---

## Performance Requirements

| Operation | Target Time | Maximum |
|-----------|-------------|---------|
| Pre-flight checks | <5 sec | 10 sec |
| Detection | <3 sec | 5 sec |
| npm link | <10 sec | 20 sec |
| npm install /path | <30 sec | 60 sec |
| Build (if needed) | <2 min | 3 min |
| Validation | <10 sec | 20 sec |
| MCP config | <5 sec | 10 sec |
| Rollback | <20 sec | 30 sec |

**Total (worst case)**: ~5 minutes (including build)

---

## Security

### Safe Operations
- ✅ Never runs sudo automatically
- ✅ Validates all paths before use
- ✅ Confirms destructive actions
- ✅ Verifies symlink targets
- ✅ Never deletes without confirmation

### Prevented Operations
- ❌ Install from unverified paths
- ❌ Run as root without explicit request
- ❌ Modify system dirs outside npm
- ❌ Execute arbitrary user input
- ❌ Follow symlinks outside expected locations

---

## Implementation Notes

### Code Organization
- Detection logic: Pure functions (testable)
- User interaction: Templated patterns (consistent)
- Error handling: Centralized handlers (DRY)
- Validation: Declarative checks (table-driven)

### Extensibility
- Add new scenarios: Extend classification tree
- Add new methods: Add to method table
- Add new errors: Add to error handler table
- Add new validations: Add to validation table

### Maintenance
- Single source: This spec
- User docs: USER_GUIDE.md (derived from this)
- Error docs: TROUBLESHOOTING.md (derived from this)
- Agent code: References this spec

---

## References

### Feature Documentation
- **Feature Spec**: FEATURE.md - Requirements, architecture, scenarios

### User Documentation
- **Installation Guide**: USER_GUIDE.md - Step-by-step for end users
- **Troubleshooting**: TROUBLESHOOTING.md - Error resolution guide

### Production Implementation
- **Agent Code**: `../../agents/install-local-build.md` - Executable agent

### Research (Archived)
- **Build Process**: `../../../vladks-drafts/questions/01-local-build-installation/build-process.md`
- **Scenarios Deep-Dive**: `../../../vladks-drafts/questions/01-local-build-installation/installation-scenarios.md`
- **Methods Comparison**: `../../../vladks-drafts/questions/01-local-build-installation/installation-methods.md`
- **MCP Details**: `../../../vladks-drafts/questions/01-local-build-installation/mcp-configuration.md`

---

**Version**: 1.0.0
**Status**: Production Ready
**Last Updated**: 2025-10-08
**Maintained By**: vladks
