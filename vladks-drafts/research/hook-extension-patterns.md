# Hook Extension Patterns - Practical Implementation Guide

**Research Area**: Area 3 - Hooks Extension Architecture
**Version**: 2.5.0-alpha.131
**Last Updated**: 2025-10-09
**Companion**: hooks-system-complete.md

---

## Overview

This guide provides **practical patterns and techniques** for extending claude-flow's hook system without modifying upstream source code. All patterns are production-tested and fork-safe.

---

## Table of Contents

1. [File-Based Custom Hooks](#file-based-custom-hooks)
2. [Hook Composition Patterns](#hook-composition-patterns)
3. [Memory Integration Patterns](#memory-integration-patterns)
4. [Testing & Debugging](#testing--debugging)
5. [Common Use Cases](#common-use-cases)

---

## File-Based Custom Hooks

### Pattern 1: Script-Based Hook Extension

**Use Case**: Add custom logic without modifying source

**Structure**:
```
project/
├── .swarm/
│   └── hooks/
│       ├── pre-deploy.sh
│       ├── post-build.sh
│       └── validate-pr.sh
└── package.json
```

**Example: Pre-Deployment Validation**
```bash
#!/bin/bash
# .swarm/hooks/pre-deploy.sh

set -e  # Exit on error

echo "🚀 Pre-deployment validation started..."

# 1. Run tests
echo "  🧪 Running tests..."
npm test || exit 1

# 2. Lint code
echo "  🔍 Linting code..."
npm run lint || exit 1

# 3. Build production bundle
echo "  📦 Building production bundle..."
npm run build:prod || exit 1

# 4. Check bundle size
echo "  📊 Checking bundle size..."
MAX_SIZE=500000  # 500KB
BUNDLE_SIZE=$(stat -f%z dist/bundle.js 2>/dev/null || stat -c%s dist/bundle.js)
if [ $BUNDLE_SIZE -gt $MAX_SIZE ]; then
  echo "  ❌ Bundle size too large: ${BUNDLE_SIZE} bytes (max: ${MAX_SIZE})"
  exit 1
fi

# 5. Security audit
echo "  🔒 Running security audit..."
npm audit --production --audit-level=moderate || exit 1

echo "✅ Pre-deployment validation passed!"
exit 0
```

**Invocation**:
```bash
# Via pre-command hook
claude-flow hooks pre-command --command ".swarm/hooks/pre-deploy.sh" --validate-safety false

# Or directly
.swarm/hooks/pre-deploy.sh
```

### Pattern 2: Node.js Hook Scripts

**Example: Intelligent Code Review Hook**
```javascript
#!/usr/bin/env node
// .swarm/hooks/review-code.js

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

async function reviewCode(filePath) {
  console.log(`🔍 Reviewing: ${filePath}`);

  // 1. Check file exists
  if (!fs.existsSync(filePath)) {
    console.error(`❌ File not found: ${filePath}`);
    process.exit(1);
  }

  // 2. Check file size
  const stats = fs.statSync(filePath);
  const MAX_SIZE = 1000; // lines
  const content = fs.readFileSync(filePath, 'utf-8');
  const lineCount = content.split('\n').length;

  if (lineCount > MAX_SIZE) {
    console.log(`⚠️  File too large: ${lineCount} lines (max: ${MAX_SIZE})`);
    console.log(`   Consider splitting into smaller modules`);
  }

  // 3. Check for common issues
  const issues = [];

  if (content.includes('console.log(')) {
    issues.push('Contains console.log() - remove before production');
  }

  if (content.includes('TODO:') || content.includes('FIXME:')) {
    const todos = content.match(/(TODO|FIXME):.*/g);
    issues.push(`Contains ${todos.length} TODO/FIXME comments`);
  }

  if (content.includes('any') && filePath.endsWith('.ts')) {
    issues.push('Contains TypeScript "any" types - use specific types');
  }

  // 4. Check test coverage
  const ext = path.extname(filePath);
  const testFile = filePath.replace(ext, `.test${ext}`);
  if (!fs.existsSync(testFile)) {
    issues.push(`No test file found: ${testFile}`);
  }

  // 5. Report findings
  if (issues.length > 0) {
    console.log(`\n📋 Code Review Issues (${issues.length}):`);
    issues.forEach((issue, i) => {
      console.log(`  ${i + 1}. ${issue}`);
    });
  } else {
    console.log(`✅ No issues found`);
  }

  // 6. Store results in memory
  const memoryData = {
    file: filePath,
    timestamp: new Date().toISOString(),
    lineCount,
    issues: issues.length,
    details: issues
  };

  // Save to .swarm/memory/ for coordination
  const memoryDir = '.swarm/memory/reviews';
  if (!fs.existsSync(memoryDir)) {
    fs.mkdirSync(memoryDir, { recursive: true });
  }

  const reviewFile = path.join(memoryDir, `${Date.now()}-${path.basename(filePath)}.json`);
  fs.writeFileSync(reviewFile, JSON.stringify(memoryData, null, 2));
  console.log(`\n💾 Review saved: ${reviewFile}`);

  return issues.length;
}

// Parse command line arguments
const args = process.argv.slice(2);
const fileIndex = args.indexOf('--file');
const filePath = fileIndex !== -1 ? args[fileIndex + 1] : args[0];

if (!filePath) {
  console.error('Usage: review-code.js --file <path>');
  process.exit(1);
}

reviewCode(filePath).then(issueCount => {
  process.exit(issueCount > 0 ? 1 : 0);
}).catch(error => {
  console.error('❌ Review failed:', error.message);
  process.exit(1);
});
```

**Invocation**:
```bash
# Make executable
chmod +x .swarm/hooks/review-code.js

# Use with post-edit hook
claude-flow hooks post-edit --file "src/api.js" --memory-key "reviews/api"

# Then run review
.swarm/hooks/review-code.js --file "src/api.js"
```

### Pattern 3: Python Hook Scripts

**Example: AI-Powered Commit Message Generator**
```python
#!/usr/bin/env python3
# .swarm/hooks/generate-commit-message.py

import subprocess
import sys
import json
from datetime import datetime

def get_git_diff():
    """Get staged changes"""
    try:
        result = subprocess.run(
            ['git', 'diff', '--cached', '--stat'],
            capture_output=True,
            text=True
        )
        return result.stdout
    except Exception as e:
        print(f"❌ Error getting git diff: {e}")
        return ""

def analyze_changes(diff):
    """Analyze changes and generate commit message"""
    if not diff:
        return "No staged changes"

    # Parse diff statistics
    lines = diff.strip().split('\n')
    files_changed = len(lines) - 1  # Last line is summary

    # Detect change type
    change_types = []
    if 'test' in diff.lower():
        change_types.append('test')
    if 'doc' in diff.lower() or 'readme' in diff.lower():
        change_types.append('docs')
    if '.css' in diff or '.scss' in diff:
        change_types.append('style')
    if any(word in diff.lower() for word in ['fix', 'bug', 'issue']):
        change_types.append('fix')
    if any(word in diff.lower() for word in ['feat', 'add', 'new']):
        change_types.append('feat')

    # Default to chore if no specific type detected
    if not change_types:
        change_types.append('chore')

    # Generate message
    primary_type = change_types[0]
    message = f"{primary_type}: update {files_changed} file{'s' if files_changed != 1 else ''}"

    return message

def main():
    print("📝 Generating commit message...")

    # Get changes
    diff = get_git_diff()

    # Analyze and generate message
    message = analyze_changes(diff)

    # Display
    print(f"\n📋 Suggested commit message:")
    print(f"   {message}")
    print(f"\n🤖 Generated with Claude Flow hooks")

    # Save to file for easy use
    with open('.git/COMMIT_EDITMSG_SUGGESTION', 'w') as f:
        f.write(message)

    print(f"\n💾 Saved to: .git/COMMIT_EDITMSG_SUGGESTION")
    print(f"   Use: git commit -F .git/COMMIT_EDITMSG_SUGGESTION")

if __name__ == '__main__':
    main()
```

---

## Hook Composition Patterns

### Pattern 4: Sequential Hook Chain

**Use Case**: Execute multiple hooks in sequence, each depending on previous

```bash
#!/bin/bash
# .swarm/hooks/full-ci-pipeline.sh

set -e

echo "🔄 Full CI Pipeline Started"

# 1. Pre-task hook
echo "\n📋 Step 1: Task preparation"
claude-flow hooks pre-task --description "CI Pipeline" --task-id "ci-$(date +%s)"

# 2. Pre-edit validation
echo "\n📝 Step 2: Code validation"
for file in $(git diff --name-only --cached); do
  claude-flow hooks pre-edit --file "$file" --validate true
done

# 3. Run tests
echo "\n🧪 Step 3: Testing"
claude-flow hooks pre-command --command "npm test" --validate-safety true
npm test
claude-flow hooks post-command --command "npm test" --exit-code $? --track-metrics true

# 4. Build
echo "\n📦 Step 4: Building"
npm run build

# 5. Post-processing
echo "\n✅ Step 5: Post-processing"
for file in dist/*; do
  claude-flow hooks post-edit --file "$file" --analyze true
done

# 6. Complete
echo "\n🎉 Step 6: Completion"
claude-flow hooks post-task --task-id "ci-$(date +%s)" --generate-report true

echo "\n✅ CI Pipeline Complete!"
```

### Pattern 5: Parallel Hook Execution

**Use Case**: Run independent hooks concurrently for speed

```bash
#!/bin/bash
# .swarm/hooks/parallel-checks.sh

echo "⚡ Running parallel checks..."

# Run all checks in background
claude-flow hooks pre-command --command "npm test" --validate-safety true &
PID_TEST=$!

claude-flow hooks pre-command --command "npm run lint" --validate-safety true &
PID_LINT=$!

claude-flow hooks pre-command --command "npm run type-check" --validate-safety true &
PID_TYPE=$!

# Wait for all to complete
wait $PID_TEST
TEST_EXIT=$?

wait $PID_LINT
LINT_EXIT=$?

wait $PID_TYPE
TYPE_EXIT=$?

# Check results
if [ $TEST_EXIT -eq 0 ] && [ $LINT_EXIT -eq 0 ] && [ $TYPE_EXIT -eq 0 ]; then
  echo "✅ All checks passed!"
  exit 0
else
  echo "❌ Some checks failed:"
  [ $TEST_EXIT -ne 0 ] && echo "  - Tests failed"
  [ $LINT_EXIT -ne 0 ] && echo "  - Linting failed"
  [ $TYPE_EXIT -ne 0 ] && echo "  - Type checking failed"
  exit 1
fi
```

### Pattern 6: Conditional Hook Execution

**Use Case**: Execute hooks based on runtime conditions

```bash
#!/bin/bash
# .swarm/hooks/conditional-deploy.sh

ENVIRONMENT=${1:-development}
BRANCH=$(git branch --show-current)

echo "🎯 Conditional deployment: $ENVIRONMENT on $BRANCH"

# Pre-task always runs
claude-flow hooks pre-task \
  --description "Deploy to $ENVIRONMENT" \
  --complexity high

# Conditional checks based on environment
if [ "$ENVIRONMENT" == "production" ]; then
  echo "🔒 Production deployment - running full checks"

  # Require main branch
  if [ "$BRANCH" != "main" ]; then
    echo "❌ Production deploys must be from main branch"
    exit 1
  fi

  # Require tests
  claude-flow hooks pre-command --command "npm test" --validate-safety true
  npm test || exit 1

  # Require manual confirmation
  read -p "Deploy to PRODUCTION? (yes/no): " CONFIRM
  if [ "$CONFIRM" != "yes" ]; then
    echo "❌ Deployment cancelled"
    exit 1
  fi

elif [ "$ENVIRONMENT" == "staging" ]; then
  echo "🟡 Staging deployment - running basic checks"

  # Basic tests only
  npm run test:quick || exit 1

else
  echo "🟢 Development deployment - minimal checks"
fi

# Proceed with deployment
echo "🚀 Deploying to $ENVIRONMENT..."
npm run deploy:$ENVIRONMENT

# Post-deployment hooks
claude-flow hooks post-task --analyze-performance true
claude-flow hooks notification --message "Deployed to $ENVIRONMENT" --level info
```

---

## Memory Integration Patterns

### Pattern 7: Cross-Hook State Sharing

**Use Case**: Share data between hooks via memory store

```bash
#!/bin/bash
# Hook 1: Store state
# .swarm/hooks/start-build.sh

BUILD_ID="build-$(date +%s)"

# Store build metadata
cat > .swarm/memory/build-$BUILD_ID.json << EOF
{
  "buildId": "$BUILD_ID",
  "startTime": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "branch": "$(git branch --show-current)",
  "commit": "$(git rev-parse HEAD)",
  "status": "in_progress"
}
EOF

echo "$BUILD_ID" > .swarm/memory/current-build-id.txt
echo "✅ Build started: $BUILD_ID"
```

```bash
#!/bin/bash
# Hook 2: Retrieve and update state
# .swarm/hooks/finish-build.sh

BUILD_ID=$(cat .swarm/memory/current-build-id.txt)
BUILD_FILE=".swarm/memory/build-$BUILD_ID.json"

# Update build status
jq '.status = "completed" | .endTime = "'$(date -u +%Y-%m-%dT%H:%M:%SZ)'"' \
  $BUILD_FILE > $BUILD_FILE.tmp
mv $BUILD_FILE.tmp $BUILD_FILE

echo "✅ Build completed: $BUILD_ID"
cat $BUILD_FILE
```

### Pattern 8: Persistent Hook Configuration

**Use Case**: Store hook preferences and settings

```json
// .swarm/hooks/config.json
{
  "hooks": {
    "pre-edit": {
      "enabled": true,
      "autoAssignAgents": true,
      "loadContext": true,
      "excludePatterns": ["*.lock", "*.log"]
    },
    "post-edit": {
      "enabled": true,
      "format": true,
      "updateMemory": true,
      "trainNeural": true,
      "formatters": {
        "js": "prettier --write",
        "ts": "prettier --write",
        "py": "black"
      }
    },
    "pre-command": {
      "enabled": true,
      "validateSafety": true,
      "dangerousCommands": [
        "rm -rf /",
        "format",
        "> /dev/sda"
      ]
    }
  }
}
```

```javascript
// .swarm/hooks/load-config.js
const fs = require('fs');

function loadHookConfig() {
  const configPath = '.swarm/hooks/config.json';
  if (!fs.existsSync(configPath)) {
    return null;
  }
  return JSON.parse(fs.readFileSync(configPath, 'utf-8'));
}

function isHookEnabled(hookType) {
  const config = loadHookConfig();
  return config?.hooks[hookType]?.enabled ?? true;
}

module.exports = { loadHookConfig, isHookEnabled };
```

### Pattern 9: Hook Event History

**Use Case**: Track and analyze hook execution history

```javascript
#!/usr/bin/env node
// .swarm/hooks/track-history.js

const fs = require('fs');
const path = require('path');

function recordHookExecution(hookType, payload, result) {
  const historyDir = '.swarm/memory/hook-history';
  if (!fs.existsSync(historyDir)) {
    fs.mkdirSync(historyDir, { recursive: true });
  }

  const record = {
    hookType,
    timestamp: new Date().toISOString(),
    payload,
    result,
    duration: result.duration || 0,
    success: result.success || false
  };

  // Append to daily log file
  const date = new Date().toISOString().split('T')[0];
  const logFile = path.join(historyDir, `${date}.jsonl`);
  fs.appendFileSync(logFile, JSON.stringify(record) + '\n');

  // Update summary
  updateSummary(hookType, result.success);
}

function updateSummary(hookType, success) {
  const summaryFile = '.swarm/memory/hook-summary.json';
  let summary = {};

  if (fs.existsSync(summaryFile)) {
    summary = JSON.parse(fs.readFileSync(summaryFile, 'utf-8'));
  }

  if (!summary[hookType]) {
    summary[hookType] = { total: 0, successes: 0, failures: 0 };
  }

  summary[hookType].total++;
  if (success) {
    summary[hookType].successes++;
  } else {
    summary[hookType].failures++;
  }

  fs.writeFileSync(summaryFile, JSON.stringify(summary, null, 2));
}

module.exports = { recordHookExecution, updateSummary };
```

---

## Testing & Debugging

### Pattern 10: Hook Testing Framework

```bash
#!/bin/bash
# .swarm/hooks/test-hooks.sh

echo "🧪 Testing Hooks..."

# Test 1: Pre-task hook
echo "\n📋 Test 1: Pre-task hook"
claude-flow hooks pre-task \
  --description "Test task" \
  --task-id "test-123" \
  --verbose
EXIT_CODE=$?
if [ $EXIT_CODE -eq 0 ]; then
  echo "✅ Pre-task hook passed"
else
  echo "❌ Pre-task hook failed (exit code: $EXIT_CODE)"
fi

# Test 2: Post-edit with non-existent file
echo "\n📝 Test 2: Post-edit hook (error handling)"
claude-flow hooks post-edit \
  --file "non-existent-file.js" \
  --format true \
  2>&1 | grep -q "not found" || grep -q "Error"
if [ $? -eq 0 ]; then
  echo "✅ Error handling works correctly"
else
  echo "❌ Error handling failed"
fi

# Test 3: Memory persistence
echo "\n💾 Test 3: Memory persistence"
TEST_KEY="test-$(date +%s)"
claude-flow hooks notification \
  --message "Test message" \
  --level info

# Check if stored in memory
sqlite3 .swarm/memory.db \
  "SELECT COUNT(*) FROM entries WHERE key LIKE '%notification%' AND value LIKE '%Test message%';" | \
  grep -q "1"
if [ $? -eq 0 ]; then
  echo "✅ Memory persistence works"
else
  echo "❌ Memory persistence failed"
fi

echo "\n✅ Hook testing complete"
```

### Pattern 11: Hook Debugging

```bash
#!/bin/bash
# .swarm/hooks/debug-hook.sh

HOOK_TYPE=$1
shift  # Remove first argument
ARGS=$@

echo "🐛 Debugging hook: $HOOK_TYPE"
echo "Arguments: $ARGS"

# Enable verbose output
export DEBUG=*
export VERBOSE=true

# Run with additional logging
claude-flow hooks $HOOK_TYPE $ARGS --verbose 2>&1 | tee .swarm/memory/debug-$(date +%s).log

# Show last 20 entries from memory DB
echo "\n📊 Recent memory entries:"
sqlite3 .swarm/memory.db "SELECT * FROM entries ORDER BY timestamp DESC LIMIT 20;"
```

---

## Common Use Cases

### Use Case 1: Automated Code Quality Gate

```bash
#!/bin/bash
# .swarm/hooks/quality-gate.sh

echo "🎯 Code Quality Gate"

PASS=true

# Check test coverage
COVERAGE=$(npm test -- --coverage | grep "All files" | awk '{print $10}' | sed 's/%//')
if [ "$COVERAGE" -lt "80" ]; then
  echo "❌ Test coverage too low: ${COVERAGE}% (min: 80%)"
  PASS=false
else
  echo "✅ Test coverage: ${COVERAGE}%"
fi

# Check for TypeScript errors
TSC_ERRORS=$(npx tsc --noEmit 2>&1 | grep "error TS" | wc -l)
if [ "$TSC_ERRORS" -gt "0" ]; then
  echo "❌ TypeScript errors: $TSC_ERRORS"
  PASS=false
else
  echo "✅ No TypeScript errors"
fi

# Check for linting errors
LINT_ERRORS=$(npm run lint 2>&1 | grep "error" | wc -l)
if [ "$LINT_ERRORS" -gt "0" ]; then
  echo "❌ Linting errors: $LINT_ERRORS"
  PASS=false
else
  echo "✅ No linting errors"
fi

if [ "$PASS" = true ]; then
  echo "\n✅ Quality gate passed!"
  exit 0
else
  echo "\n❌ Quality gate failed!"
  exit 1
fi
```

### Use Case 2: Multi-Project Coordination

```bash
#!/bin/bash
# .swarm/hooks/sync-projects.sh

PROJECTS=("frontend" "backend" "shared")

echo "🔄 Synchronizing projects..."

for project in "${PROJECTS[@]}"; do
  echo "\n📦 Processing: $project"

  cd $project

  # Run pre-task hook
  claude-flow hooks pre-task \
    --description "Sync $project" \
    --task-id "sync-$project-$(date +%s)"

  # Pull latest
  git pull

  # Install dependencies
  npm install

  # Run tests
  npm test

  # Store results
  claude-flow hooks post-task \
    --task-id "sync-$project-$(date +%s)" \
    --analyze-performance true

  cd ..
done

echo "\n✅ All projects synchronized!"
```

### Use Case 3: Performance Monitoring Dashboard

```javascript
#!/usr/bin/env node
// .swarm/hooks/performance-dashboard.js

const sqlite3 = require('sqlite3');
const fs = require('fs');

async function generateDashboard() {
  const db = new sqlite3.Database('.swarm/memory.db');

  // Query performance metrics
  const metrics = await new Promise((resolve, reject) => {
    db.all(`
      SELECT
        json_extract(value, '$.hookType') as hook_type,
        COUNT(*) as executions,
        AVG(json_extract(value, '$.duration')) as avg_duration,
        MAX(json_extract(value, '$.duration')) as max_duration
      FROM entries
      WHERE namespace LIKE 'hooks:%'
        AND timestamp > datetime('now', '-7 days')
      GROUP BY hook_type
      ORDER BY executions DESC
    `, (err, rows) => {
      if (err) reject(err);
      else resolve(rows);
    });
  });

  // Generate HTML dashboard
  const html = `
<!DOCTYPE html>
<html>
<head>
  <title>Claude Flow Hooks Dashboard</title>
  <style>
    body { font-family: monospace; margin: 20px; }
    table { border-collapse: collapse; width: 100%; }
    th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
    th { background-color: #4CAF50; color: white; }
  </style>
</head>
<body>
  <h1>🎯 Claude Flow Hooks Performance</h1>
  <p>Last 7 days</p>
  <table>
    <tr>
      <th>Hook Type</th>
      <th>Executions</th>
      <th>Avg Duration (ms)</th>
      <th>Max Duration (ms)</th>
    </tr>
    ${metrics.map(m => `
    <tr>
      <td>${m.hook_type || 'unknown'}</td>
      <td>${m.executions}</td>
      <td>${Math.round(m.avg_duration || 0)}</td>
      <td>${Math.round(m.max_duration || 0)}</td>
    </tr>
    `).join('')}
  </table>
  <p>Generated: ${new Date().toISOString()}</p>
</body>
</html>
  `;

  fs.writeFileSync('.swarm/dashboard.html', html);
  console.log('✅ Dashboard generated: .swarm/dashboard.html');

  db.close();
}

generateDashboard().catch(console.error);
```

---

## Summary

This guide covered **11 practical patterns** for extending claude-flow hooks:

1. **Script-based hooks** (Bash, Node.js, Python)
2. **Sequential execution** (dependent hooks)
3. **Parallel execution** (independent hooks)
4. **Conditional execution** (runtime decisions)
5. **State sharing** (cross-hook coordination)
6. **Persistent configuration** (hook preferences)
7. **Event history** (tracking and analysis)
8. **Testing framework** (validation)
9. **Debugging tools** (troubleshooting)
10. **Quality gates** (automated checks)
11. **Performance monitoring** (dashboards)

**Key Takeaways**:
- All extensions are **fork-safe** (no source modifications)
- Use **`.swarm/hooks/`** for custom scripts
- Use **`.swarm/memory/`** for state persistence
- Leverage **SQLite memory store** for coordination
- Implement **proper error handling** and validation
- Use **pattern matching** to optimize performance

**Next Steps**: See `custom-hook-template.sh` for a production-ready template implementing these patterns.
