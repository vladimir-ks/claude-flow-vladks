# Build Modification Testing Checklist

**Version**: 1.0.0
**Last Updated**: 2025-10-08

---

## Pre-Modification Testing

Run these tests BEFORE making any build modifications:

### ✅ Baseline Tests

```bash
# 1. Clean build from scratch
npm run clean
npm run build
# Expected: No errors, ~45-65s duration

# 2. Verify binaries created
ls -lh bin/claude-flow*
# Expected: Binaries exist, ~44MB size

# 3. Test CLI
./bin/claude-flow --version
./bin/claude-flow --help
# Expected: Version shown, help displayed

# 4. Test TypeScript compilation
npm run typecheck
# Expected: Type checking passes (warnings OK)

# 5. Test ESM build
npm run build:esm
ls dist/src/cli/main.js
# Expected: File exists

# 6. Test CJS build
npm run build:cjs
ls dist-cjs/src/cli/main.js
# Expected: File exists
```

**Baseline Metrics** (record for comparison):
- Build time: _____ seconds
- Binary size: _____ MB
- Dist size: _____ MB
- Agent count: _____ agents

---

## Post-Modification Testing

Run these tests AFTER applying build modifications:

### Phase 1: Build Script Testing

```bash
# 1. Test vladks:pre-build
npm run vladks:pre-build
# Expected: No errors, agents copied

# 2. Verify pre-build artifacts
ls .claude/agents/ | grep "vladks"
cat .vladks-build-info.json
# Expected: vladks agents present, build info generated

# 3. Test vladks:clean
npm run vladks:clean
ls .claude/agents/ | grep "vladks"
# Expected: No vladks agents (cleaned)

# 4. Test full build with vladks hooks
npm run build
# Expected: No errors, build succeeds

# 5. Compare build metrics
# Build time: _____ seconds (should be +2-5s vs baseline)
# Binary size: _____ MB (should be similar to baseline)
# Dist size: _____ MB (should be similar to baseline)
```

### Phase 2: Output Validation

```bash
# 1. Verify vladks marker
cat src/.vladks-build-marker.json
# Expected: JSON with buildDate, agentsCopied, etc.

# 2. Check dist structure
find dist -name "*vladks*"
# Expected: vladks modules/files present

# 3. Verify commands injected
grep -r "vladks" dist/src/cli/commands/
# Expected: vladks command references found

# 4. Check version string
./bin/claude-flow --version | grep "vladks"
# Expected: Version includes -vladks suffix
```

### Phase 3: Functional Testing

```bash
# 1. Test CLI basics
./bin/claude-flow --help
# Expected: Help shows, mentions fork (optional)

# 2. Test agent list
./bin/claude-flow agents list | grep "vladks"
# Expected: vladks agents listed

# 3. Test swarm init
./bin/claude-flow swarm init hierarchical
# Expected: Swarm initializes

# 4. Test hooks
./bin/claude-flow hooks pre-task --description "test"
# Expected: Hook executes
```

### Phase 4: Package Testing

```bash
# 1. Dry-run pack
npm pack --dry-run | grep "vladks"
# Expected: vladks/ directory included

# 2. Create actual package
npm pack
# Expected: .tgz file created

# 3. Check package contents
tar -tzf claude-flow-*.tgz | grep "vladks"
# Expected: vladks/ files listed

# 4. Test install in clean directory
mkdir /tmp/test-vladks-install
cd /tmp/test-vladks-install
npm install /path/to/claude-flow-*.tgz
ls node_modules/*claude-flow/vladks/
# Expected: vladks/ directory present

# 5. Test installed CLI
npx claude-flow --version
# Expected: Works, shows vladks version
```

### Phase 5: Integration Testing

```bash
# 1. Test in real project
cd /path/to/test-project
npx claude-flow@file:/path/to/local/build init
# Expected: Initializes project

# 2. Test vladks agents available
npx claude-flow agents list
# Expected: Shows vladks agents

# 3. Test building project
npx claude-flow swarm init mesh
# Expected: Works as expected

# 4. Test MCP server
npx claude-flow mcp start
# Expected: Server starts (if applicable)
```

---

## Upstream Compatibility Testing

Run these tests AFTER merging upstream changes:

### ✅ Post-Merge Tests

```bash
# 1. Clean build with merged code
npm run clean
npm run build
# Expected: No errors (conflicts resolved)

# 2. Test patches apply cleanly
cd /tmp
git clone /path/to/fork test-patches
cd test-patches
git apply --check vladks/patches/*.patch
# Expected: All patches apply cleanly

# 3. Test upstream build still works
npm run build:upstream
# Expected: Upstream build succeeds

# 4. Test vladks build
npm run build
# Expected: vladks build succeeds

# 5. Verify no upstream features broken
./bin/claude-flow --help
./bin/claude-flow swarm init hierarchical
# Expected: All upstream features work
```

### ✅ Regression Tests

```bash
# Run all baseline tests again
# Compare metrics to pre-modification baseline
# Expected: Similar performance, no regressions
```

---

## Error Scenarios & Recovery

### Scenario 1: Pre-build Script Fails

```bash
# Symptom: npm run vladks:pre-build errors

# Debug:
npm run vladks:pre-build --verbose

# Check:
- Do vladks/agents/ files exist?
- Is .claude/agents/ writable?
- Are there file permission issues?

# Recovery:
npm run vladks:clean
npm run vladks:pre-build
```

### Scenario 2: Build Fails After Modification

```bash
# Symptom: npm run build errors

# Debug:
# Check TypeScript errors:
npm run typecheck

# Check SWC errors:
npm run build:esm 2>&1 | grep "error"

# Recovery:
# Revert modifications:
npm run vladks:clean
git checkout -- src/cli/commands/index.ts

# Rebuild:
npm run clean
npm run build:upstream
```

### Scenario 3: Patches Don't Apply

```bash
# Symptom: git apply vladks/patches/*.patch fails

# Debug:
git apply --check --verbose vladks/patches/package_json.patch

# Check conflicts:
git apply --reject vladks/patches/package_json.patch
cat package.json.rej

# Recovery:
# Manually apply changes:
vim package.json

# Regenerate patches:
bash scripts/vladks/generate-patches.sh

# Test again:
git apply --check vladks/patches/*.patch
```

### Scenario 4: Binary Doesn't Include vladks

```bash
# Symptom: ./bin/claude-flow --version doesn't show vladks

# Debug:
# Check dist/ includes vladks:
find dist -name "*vladks*"

# Check post-build ran:
grep "vladks" dist/src/cli/main.js

# Recovery:
# Re-run post-build:
npm run vladks:post-build

# Rebuild binary:
npm run build:binary

# Test:
./bin/claude-flow --version
```

---

## Performance Benchmarks

Track these metrics for each build:

```
METRIC                    BASELINE    VLADKS    ACCEPTABLE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Clean Build Time          45-65s      47-70s    < 70s
Incremental Build         6-10s       8-12s     < 15s
Binary Size               44MB        44-46MB   < 50MB
Package Size              45-50MB     47-52MB   < 55MB
Startup Time              0.1s        0.1-0.2s  < 0.3s
Agent Count               54          60-70     Any
Memory Usage (idle)       50MB        50-60MB   < 100MB
```

---

## Continuous Testing Automation

### GitHub Actions Workflow

```yaml
# .github/workflows/vladks-build-test.yml

name: vladks Build Tests

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  test-build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Setup Node.js
        uses: actions/setup-node@v3
        with:
          node-version: '20'

      - name: Install dependencies
        run: npm install

      - name: Run vladks pre-build
        run: npm run vladks:pre-build

      - name: Build
        run: npm run build

      - name: Verify vladks marker
        run: test -f src/.vladks-build-marker.json

      - name: Test CLI
        run: ./bin/claude-flow --version

      - name: Test package
        run: npm pack

  test-upstream-compatibility:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Test upstream build
        run: npm run build:upstream

      - name: Test patches apply
        run: git apply --check vladks/patches/*.patch
```

---

## Testing Sign-off

After completing all tests, sign off:

**Tester**: _______________
**Date**: _______________
**Build Version**: _______________
**All Tests Passed**: [ ] Yes [ ] No

**Notes**:
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________

**Issues Found**:
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________

**Recommended Actions**:
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________

---

**End of Testing Checklist**
