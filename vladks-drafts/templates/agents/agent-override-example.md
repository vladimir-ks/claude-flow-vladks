# Agent Override Pattern - Implementation Guide

**Purpose**: Demonstrates patterns for overriding existing upstream agents
**Source**: Research from agent-extension-patterns.md
**Status**: ✅ Production Ready

---

## 🎯 Overview

You want to customize an upstream agent's behavior without:
- Losing upstream updates
- Creating merge conflicts
- Duplicating code unnecessarily

**Two Methods Available**:
1. **Method 1**: Create variant agent with new name (RECOMMENDED)
2. **Method 2**: Override via loader modification (requires code changes)

---

## Method 1: Variant Agent (RECOMMENDED)

### Concept
Create a new agent that extends or wraps the original. Keep different name to avoid conflicts.

### Steps

#### 1. Create New Agent File
```bash
# Use descriptive name indicating customization
touch .claude/agents/vladks-coder.md
```

#### 2. Reference Original Agent
```markdown
---
name: vladks-coder
type: development
color: "#1E88E5"
description: "vladks-customized coder with additional patterns and constraints"
capabilities:
  - code_generation
  - pattern_enforcement
  - vladks_conventions
priority: high
metadata:
  extends: coder
  customization: vladks
---

# vladks Coder Agent

You are the **vladks coder**, extending the standard coder agent with vladks-specific patterns.

## Core Modifications

### 1. File Organization
Follow vladks directory structure:
- Production code: `vladks/`
- Draft work: `vladks-drafts/`
- Never modify upstream: `src/`, `.claude/agents/`

### 2. Documentation Requirements
- Add inline comments for complex logic
- Update relevant README files
- Track customizations in vladks-enhancements.md

### 3. Naming Conventions
- Use kebab-case for files
- Prefix with vladks- for custom agents
- Namespace commands as vladks:command-name

## Workflow

When coding:

1. **Check upstream first**: Review if standard coder approach works
2. **Apply vladks patterns**: If custom patterns needed, apply these rules
3. **Document deviations**: Note any deviations from standard patterns

## Standard Coder Behavior

Use all standard coder capabilities:
[Reference original coder agent behavior here]

Then apply vladks customizations above.
```

#### 3. Test Discovery
```bash
# Both agents should appear
npx claude-flow agent list | grep coder

# Output:
# coder               - Standard code generation agent
# vladks-coder        - vladks-customized coder with additional patterns
```

#### 4. Invoke Custom Agent
```bash
# Use custom agent explicitly
claude code "use vladks-coder to implement feature X"

# Use original agent
claude code "use coder to implement feature Y"
```

### Pros and Cons

**Pros**:
- ✅ No upstream conflicts
- ✅ Easy maintenance
- ✅ Can use both agents
- ✅ Clear which agent is which
- ✅ Zero code changes required

**Cons**:
- ⚠️ Must specify agent explicitly
- ⚠️ Slight duplication if referencing original
- ⚠️ Two agents with similar names

### Best For
- Adding capabilities to existing agents
- Project-specific customizations
- Experimental modifications
- Learning and prototyping

---

## Method 2: True Override (REQUIRES CODE CHANGES)

### Concept
Modify agent-loader.ts to scan vladks/agents/ directory first. Same agent name → vladks version loads.

### Steps

#### 1. Modify Agent Loader
```typescript
// src/agents/agent-loader.ts

// Add vladks directory to search paths
private async discoverAgentDirectories(): Promise<string[]> {
  const directories: string[] = [];

  // 1. vladks agents (highest priority)
  const vladksDir = path.join(this.projectRoot, 'vladks', 'agents');
  if (await this.directoryExists(vladksDir)) {
    directories.push(vladksDir);
  }

  // 2. upstream agents (lower priority)
  const claudeDir = path.join(this.projectRoot, '.claude', 'agents');
  if (await this.directoryExists(claudeDir)) {
    directories.push(claudeDir);
  }

  return directories;
}

// Modify loadAgents to handle precedence
async loadAgents(): Promise<Map<string, Agent>> {
  const agents = new Map<string, Agent>();
  const directories = await this.discoverAgentDirectories();

  // Load agents from all directories
  // Later directories override earlier ones with same name
  for (const dir of directories.reverse()) {  // Reverse for precedence
    const dirAgents = await this.loadAgentsFromDirectory(dir);
    for (const [name, agent] of dirAgents) {
      agents.set(name, agent);  // Later overwrites earlier
    }
  }

  return agents;
}
```

#### 2. Create Override Agent
```bash
# Create vladks agents directory
mkdir -p vladks/agents

# Create override with SAME name as upstream
cat > vladks/agents/coder.md <<'EOF'
---
name: coder
type: development
description: "vladks-customized coder agent"
---

# Coder Agent (vladks Override)

[Your customized agent instructions here]
EOF
```

#### 3. Track Modification
```bash
# Document in vladks-enhancements.md
cat >> vladks-enhancements.md <<'EOF'

### Modified Files (Code Changes)

#### src/agents/agent-loader.ts
**Why**: Enable vladks agent override precedence
**Changes**:
- Added vladks/agents/ to search paths
- Implemented precedence: vladks > upstream
**Upstream Version**: v2.5.0-alpha.131
**Merge Strategy**: Manual (custom logic)
EOF
```

#### 4. Test Override
```bash
# Refresh cache
npx claude-flow agent refresh

# Check which agent loads
npx claude-flow agent show coder

# Should show vladks version
# Verify by checking description or content
```

### Pros and Cons

**Pros**:
- ✅ Clean override (same name)
- ✅ No explicit agent selection needed
- ✅ Transparent to users

**Cons**:
- ❌ Requires code modification
- ❌ Merge conflicts on upstream updates
- ❌ Must track patch compatibility
- ❌ Build/deployment complexity
- ❌ Harder to test both versions

### Best For
- Production deployments
- Company-wide standardization
- When override should be default
- Long-term customizations

---

## Hybrid Approach

### Use Both Methods

**Scenario**: You want a vladks-specific default but also access to original.

#### Setup
```bash
# 1. Modify loader for override (Method 2)
# 2. Keep original with different name

# In vladks/agents/
vladks/agents/
├── coder.md              # Override (loads as 'coder')
└── upstream-coder.md     # Copy of original (different name)
```

#### Usage
```bash
# Default: vladks version
claude code "write hello world"  # Uses vladks coder

# Explicit: upstream version
claude code "use upstream-coder to write hello world"  # Uses original
```

---

## Testing Overrides

### Verification Checklist

- [ ] Agent appears in `agent list`
- [ ] Correct agent loads (check description)
- [ ] Agent executes successfully
- [ ] Both versions accessible (if applicable)
- [ ] Cache cleared (`agent refresh`)
- [ ] Documentation updated

### Testing Script
```bash
#!/bin/bash
# test-agent-override.sh

AGENT_NAME="coder"

echo "=== Testing Agent Override ==="

echo "1. Clearing cache..."
npx claude-flow agent refresh

echo "2. Listing agents..."
npx claude-flow agent list | grep "$AGENT_NAME"

echo "3. Showing agent details..."
npx claude-flow agent show "$AGENT_NAME"

echo "4. Test invocation..."
claude code "use $AGENT_NAME to write test function"

echo "=== Test Complete ==="
```

---

## Maintenance

### Updating Overrides

**After Upstream Update**:

1. **Check if upstream agent changed**
   ```bash
   git diff upstream/main -- .claude/agents/coder.md
   ```

2. **Review changes**
   - Read diff carefully
   - Identify improvements
   - Note breaking changes

3. **Update override**
   - Merge improvements into vladks version
   - Maintain vladks customizations
   - Test thoroughly

4. **Update documentation**
   - Update vladks-enhancements.md
   - Note upstream version compatibility

### Rollback Procedure

If override causes issues:

**Method 1 (Variant)**: Delete custom agent
```bash
rm .claude/agents/vladks-coder.md
npx claude-flow agent refresh
```

**Method 2 (True Override)**: Revert loader changes
```bash
git checkout -- src/agents/agent-loader.ts
rm vladks/agents/coder.md
npm run build
```

---

## Decision Guide

### When to Use Method 1 (Variant)

✅ **Use variant agent if**:
- You want both versions available
- Changes are experimental
- Customizations are project-specific
- You prefer zero code changes
- Easy rollback is important

### When to Use Method 2 (True Override)

✅ **Use true override if**:
- Override should be default
- Company-wide standardization
- Long-term, stable customizations
- Users shouldn't need to choose
- You can maintain code patches

---

## Examples

### Example 1: Enhanced Error Handling

**Scenario**: Add error handling conventions to coder agent.

**Recommended**: Method 1 (Variant)

```markdown
---
name: robust-coder
description: "Coder with enhanced error handling"
---

# Robust Coder

Extension of standard coder with enhanced error handling:

1. **Try-Catch Blocks**: Always wrap risky operations
2. **Error Logging**: Log to standardized format
3. **User Messages**: Provide helpful error messages
4. **Recovery**: Attempt graceful degradation

[Rest of standard coder behavior]
```

### Example 2: Team Coding Standards

**Scenario**: Enforce team coding standards by default.

**Recommended**: Method 2 (True Override)

```bash
# Override standard coder
vladks/agents/coder.md  # With team standards

# Track in vladks-enhancements.md
# Ensure all team members use same version
```

### Example 3: Learning Different Approaches

**Scenario**: Experiment with different coding philosophies.

**Recommended**: Method 1 (Variant)

```bash
.claude/agents/
├── coder.md              # Original (standard)
├── functional-coder.md   # Functional programming focus
├── oop-coder.md          # OOP focus
└── minimal-coder.md      # Minimal dependencies
```

---

## See Also

- **agent-template.md** - Complete agent structure
- **agent-category-example/** - Organizing agent collections
- **research/agent-extension-patterns.md** - Detailed patterns
- **research/agent-system-architecture.md** - Loader internals
- **vladks-enhancements.md** - Tracking modifications

---

**Best Practice**: Start with Method 1 (Variant). Migrate to Method 2 (True Override) only when:
- Proven stable
- Widely used
- Truly better default
- Worth maintenance cost
