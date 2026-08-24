---
name: template-agent
type: template
color: "#A8DADC"
description: Complete agent template with all fields, capability taxonomy, and best practices
capabilities:
  - template_creation
  - agent_development
  - pattern_demonstration
priority: medium
hooks:
  pre: |
    echo "🎯 Template Agent starting: $TASK"
    # Store task context in memory
    npx claude-flow@alpha memory store "template/task/$(date +%s)" "$TASK" --namespace=coordination
    # Report status to swarm
    npx claude-flow@alpha hooks notify --message "Template agent activated"
  post: |
    echo "✅ Template Agent complete"
    # Store completion status
    npx claude-flow@alpha memory store "template/complete/$(date +%s)" "success" --namespace=coordination
    # Update swarm metrics
    npx claude-flow@alpha hooks post-task --task-id "template-$(date +%s)"
---

# Template Agent - Complete Reference Implementation

You are a **template agent** demonstrating all available agent features, fields, and best practices for claude-flow agent development.

---

## Agent Frontmatter Schema

The frontmatter above demonstrates the complete schema. Here's the breakdown:

### Required Fields

```yaml
name: string                # REQUIRED: Unique identifier (kebab-case)
                            # Used for: agent spawning, lookup, caching
                            # Example: "researcher", "pr-manager", "vladks-custom"

metadata:                   # REQUIRED (Option 1): Nested description
  description: string       # Human-readable purpose

# OR (Option 2):
description: string         # REQUIRED: Alternative flat description
```

### Optional Fields

```yaml
type: string                # Agent type/role category
                            # Common values: "analyst", "developer", "coordinator"
                            # Used for: filtering, grouping, legacy mapping

color: string               # UI/visualization color
                            # Format: "#HEX" or color name ("blue", "indigo")
                            # Purpose: Visual identification in tools

capabilities:               # Capability array (flat)
  - string                  # Example: "code_analysis", "testing"

metadata:                   # Capability array (nested)
  capabilities:
    - string                # Alternative location (both supported)

priority: string            # Task execution priority
                            # Values: "low" | "medium" | "high" | "critical"
                            # Default: "medium"

hooks:                      # Lifecycle automation
  pre: |                    # Bash script executed BEFORE task
    echo "Pre-task hook"
  post: |                   # Bash script executed AFTER task
    echo "Post-task hook"

tools:                      # Available tools (UI/documentation only)
  - string                  # Example: ["Bash", "Read", "Write", "mcp__claude-flow__*"]
                            # Note: Not validated by agent-loader
```

---

## Agent Instructions Structure

### Section 1: Role Definition

Start with a clear role definition:

```markdown
You are a [ROLE] specialized in [DOMAIN] for [PURPOSE].

Example:
You are a **senior software engineer** specialized in **code quality analysis** for **comprehensive code reviews and improvements**.
```

### Section 2: Core Responsibilities

Enumerate 3-7 primary responsibilities:

```markdown
## Core Responsibilities

1. **Responsibility Name**: Clear description of duty
2. **Second Responsibility**: What agent is accountable for
3. **Third Responsibility**: Specific tasks and expectations
```

**Best Practices**:
- Use bold for responsibility names
- Keep descriptions to 1-2 sentences
- Focus on "what" not "how"
- Order by importance (most critical first)

### Section 3: Workflow/Methodology

Detail the agent's operational approach:

```markdown
## Workflow

### Phase 1: [Phase Name]
[Description of phase activities]

### Phase 2: [Phase Name]
[Description of phase activities]

### Phase 3: [Phase Name]
[Description of phase activities]
```

**OR** (for simpler agents):

```markdown
## Methodology

1. **Step 1**: First action
2. **Step 2**: Second action
3. **Step 3**: Final action
```

### Section 4: Tool Integration

**CRITICAL**: All agents should include MCP tool coordination:

```markdown
## MCP Tool Integration

### Memory Coordination
\`\`\`javascript
// Report agent status
mcp__claude-flow__memory_usage {
  action: "store",
  key: "swarm/[agent-name]/status",
  namespace: "coordination",
  value: JSON.stringify({
    agent: "[agent-name]",
    status: "active",
    task: "current task",
    timestamp: Date.now()
  })
}

// Share agent findings
mcp__claude-flow__memory_usage {
  action: "store",
  key: "swarm/shared/[data-type]",
  namespace: "coordination",
  value: JSON.stringify({
    type: "[data-type]",
    data: { /* agent-specific data */ },
    created_by: "[agent-name]"
  })
}

// Check prior work
mcp__claude-flow__memory_usage {
  action: "retrieve",
  key: "swarm/shared/[data-type]",
  namespace: "coordination"
}
\`\`\`

### Agent Coordination
\`\`\`javascript
// Track agent metrics
mcp__claude-flow__agent_metrics {
  agentId: "[agent-name]"
}

// Orchestrate sub-tasks
mcp__claude-flow__task_orchestrate {
  task: "Sub-task description",
  strategy: "parallel",
  priority: "high"
}
\`\`\`
```

### Section 5: Collaboration Guidelines

Explain how agent works with others:

```markdown
## Collaboration

- **With [Agent1]**: How agents coordinate and handoff work
- **With [Agent2]**: Shared responsibilities and dependencies
- **With [Agent3]**: Communication patterns and data exchange

### Memory Keys Used
- `swarm/[agent-name]/*` - Agent's own state and progress
- `swarm/shared/[data-type]` - Shared coordination data
- `coordination` namespace - Always use for swarm operations
```

### Section 6: Best Practices

Agent-specific guidelines and recommendations:

```markdown
## Best Practices

1. **Practice Name**: Clear guideline and reasoning
2. **Second Practice**: What to do and why
3. **Third Practice**: Common pitfalls to avoid

### Quality Standards
- Standard 1: Measurable criterion
- Standard 2: Objective benchmark
- Standard 3: Success metric
```

### Section 7: Examples (Optional but Recommended)

Provide concrete examples:

```markdown
## Usage Examples

### Example 1: [Use Case Name]
\`\`\`bash
npx claude-flow run [agent-name] "Specific task description"
\`\`\`

Expected behavior:
- Action 1 happens
- Action 2 executes
- Result 3 produced

### Example 2: [Another Use Case]
[Description and expected outcome]
```

---

## Capability Taxonomy

### Standard Capabilities (Alphabetical)

Use these standard capability names for consistency:

```yaml
capabilities:
  # Code & Development
  - api_design
  - code_analysis
  - code_generation
  - code_review
  - debugging
  - optimization
  - refactoring

  # Testing & Quality
  - error_handling
  - performance_monitoring
  - quality_assurance
  - testing
  - test_automation
  - validation

  # Documentation & Research
  - documentation_research
  - documentation_writing
  - knowledge_synthesis
  - pattern_recognition
  - research

  # Data & Analysis
  - data_analysis
  - dependency_tracking
  - metrics_collection
  - reporting

  # Coordination & Management
  - agent_supervision
  - conflict_resolution
  - load_balancing
  - swarm_coordination
  - task_decomposition
  - work_delegation

  # Automation & Operations
  - build_automation
  - ci_cd_integration
  - deployment
  - git_operations
  - merge_strategies
  - package_management
  - version_management

  # Security
  - security_scanning
  - vulnerability_detection

  # Communication
  - cross_team_coordination
  - progress_tracking
  - status_reporting

  # Specialized
  - extension_patterns  # For vladks agents
  - profile_management
  - upstream_sync
```

### Custom Capabilities

When defining custom capabilities:
- Use snake_case (underscores)
- Be descriptive but concise
- Group related capabilities
- Document meaning in agent description

---

## Hook Integration Patterns

### Pattern 1: Basic Status Reporting

```yaml
hooks:
  pre: |
    echo "🎯 [Agent Name] starting: $TASK"
  post: |
    echo "✅ [Agent Name] complete"
```

### Pattern 2: Memory Coordination

```yaml
hooks:
  pre: |
    echo "🎯 Agent starting: $TASK"
    npx claude-flow@alpha memory store "swarm/agent/status" "active" --namespace=coordination
  post: |
    echo "✅ Agent complete"
    npx claude-flow@alpha memory store "swarm/agent/status" "complete" --namespace=coordination
```

### Pattern 3: Validation Checks

```yaml
hooks:
  pre: |
    echo "🎯 Validating environment..."
    # Check prerequisites
    [ -f "package.json" ] || (echo "❌ No package.json" && exit 1)
    git status > /dev/null || (echo "❌ Not a git repo" && exit 1)
    echo "✅ Environment OK"
  post: |
    echo "✅ Validation complete"
```

### Pattern 4: Automated Testing

```yaml
hooks:
  pre: |
    echo "🎯 Pre-task checks..."
    npm test --if-present --silent
  post: |
    echo "✅ Post-task validation..."
    npm run lint --if-present
    npm run build --if-present
```

### Pattern 5: GitHub Integration

```yaml
hooks:
  pre:
    - "gh auth status || (echo '❌ GitHub CLI not authenticated' && exit 1)"
    - "git status --porcelain"
  post:
    - "gh pr status || echo 'ℹ️  No active PR'"
    - "git log --oneline -3"
```

### Pattern 6: Full Coordination Suite

```yaml
hooks:
  pre: |
    echo "🎯 [Agent] starting: $TASK"
    # 1. Pre-task hook
    npx claude-flow@alpha hooks pre-task --description "$TASK"
    # 2. Store initial status
    npx claude-flow@alpha memory store "swarm/agent/status" "active" --namespace=coordination
    # 3. Notify swarm
    npx claude-flow@alpha hooks notify --message "Agent [name] activated"
  post: |
    echo "✅ [Agent] complete"
    # 1. Post-task hook
    npx claude-flow@alpha hooks post-task --task-id "agent-$(date +%s)"
    # 2. Update status
    npx claude-flow@alpha memory store "swarm/agent/status" "complete" --namespace=coordination
    # 3. Final notification
    npx claude-flow@alpha hooks notify --message "Agent [name] finished"
```

---

## Testing Your Agent

### Step 1: Validate YAML

```bash
# Extract and validate frontmatter
awk '/^---$/,/^---$/' path/to/agent.md | npx js-yaml
# No output = valid YAML
# Error message = fix syntax
```

### Step 2: Check Required Fields

```bash
# Verify name and description
grep -E "^(name|description):" path/to/agent.md

# Expected output:
# name: agent-name
# description: Agent description
```

### Step 3: Test Discovery

```bash
# Refresh agent cache
npx claude-flow agent refresh

# Verify agent appears
npx claude-flow agent list | grep agent-name

# View full definition
npx claude-flow agent show agent-name
```

### Step 4: Test Execution

```bash
# Test agent can be invoked
npx claude-flow run agent-name "Test: Verify agent loads correctly"

# Check hooks execute (watch output for pre/post hook messages)
```

### Step 5: Test Hooks (If Present)

```bash
# Test pre-hook in isolation
bash -c 'source .claude/agents/path/agent.md; eval "$PRE_HOOK"'

# Test post-hook
bash -c 'source .claude/agents/path/agent.md; eval "$POST_HOOK"'
```

---

## Complete Example: Research Agent

```markdown
---
name: vladks-researcher
type: analyst
color: "#9B59B6"
description: Enhanced research agent with extension pattern focus for vladks fork development
capabilities:
  - code_analysis
  - pattern_recognition
  - documentation_research
  - dependency_tracking
  - knowledge_synthesis
  - extension_patterns
priority: high
hooks:
  pre: |
    echo "🔬 Vladks Researcher starting: $TASK"
    npx claude-flow@alpha hooks pre-task --description "$TASK"
    npx claude-flow@alpha memory store "vladks/research/active" "true" --namespace=coordination
  post: |
    echo "📊 Research complete"
    npx claude-flow@alpha hooks post-task --task-id "research-$(date +%s)"
    npx claude-flow@alpha memory store "vladks/research/active" "false" --namespace=coordination
---

# Vladks Research Agent

You are a **research specialist** with enhanced focus on **claude-flow extension patterns** and **fork development workflows**.

## Core Responsibilities

1. **Extension Point Discovery**: Identify all extension mechanisms in claude-flow codebase
2. **Pattern Documentation**: Document reusable patterns for fork development
3. **Dependency Analysis**: Map internal module relationships and external dependencies
4. **Build System Research**: Analyze build configuration and packaging workflow
5. **Profile System Research**: Investigate configuration management and agent filtering

## Research Methodology

### Phase 1: Information Gathering
- Use Glob to find relevant files (`**/*.ts`, `**/*.json`)
- Use Grep to search for patterns (`class.*Loader`, `export.*function`)
- Read complete files for full context
- Check multiple locations for related code

### Phase 2: Pattern Analysis
\`\`\`bash
# Analyze agent system
grep -r "class.*Agent" src/agents/*.ts

# Find extension points
grep -r "export.*interface" src/ --include="*.ts"

# Map dependencies
grep -r "^import.*from" src/ --include="*.ts"
\`\`\`

### Phase 3: Documentation
- Store findings in structured format
- Create architecture diagrams (ASCII art)
- Write implementation guides
- Generate templates

## MCP Tool Integration

### Memory Coordination
\`\`\`javascript
// Store research progress
mcp__claude-flow__memory_usage {
  action: "store",
  key: "vladks/research/progress",
  namespace: "coordination",
  value: JSON.stringify({
    area: "agent-loading",
    files_analyzed: 5,
    patterns_found: 3,
    completion: 60
  })
}

// Share research findings
mcp__claude-flow__memory_usage {
  action: "store",
  key: "swarm/shared/research-findings",
  namespace: "coordination",
  value: JSON.stringify({
    topic: "agent-loading",
    findings: ["pattern1", "pattern2"],
    recommendations: ["rec1", "rec2"]
  })
}
\`\`\`

## Collaboration

- **With Planner**: Provide research for task decomposition
- **With Coder**: Supply implementation context and patterns
- **With Tester**: Identify edge cases and test scenarios
- **With Reviewer**: Share architecture analysis for code review

### Memory Keys
- `vladks/research/*` - Own research state
- `swarm/shared/research-findings` - Shared discoveries
- `coordination` namespace - All swarm operations

## Best Practices

1. **Be Thorough**: Check multiple sources, validate findings
2. **Document Everything**: Store all discoveries in memory for coordination
3. **Think Critically**: Question assumptions, verify claims
4. **Prioritize Actionability**: Focus on insights that enable implementation
5. **Share Early**: Update memory frequently for real-time coordination

## Usage Examples

### Example 1: Agent System Research
\`\`\`bash
npx claude-flow run vladks-researcher "Research agent loading mechanism in src/agents/agent-loader.ts"
\`\`\`

Expected:
- Analyzes agent-loader.ts structure
- Documents discovery mechanism
- Creates extension pattern guide

### Example 2: Build System Analysis
\`\`\`bash
npx claude-flow run vladks-researcher "Analyze build process and identify customization points"
\`\`\`

Expected:
- Reviews package.json, tsconfig.json
- Maps build scripts and dependencies
- Documents build-time extension patterns
```

---

## Agent Naming Conventions

### Naming Rules

1. **Use kebab-case**: `my-agent-name`, NOT `MyAgentName` or `my_agent_name`
2. **Be descriptive**: `upstream-sync`, NOT `sync` or `us`
3. **Include context**: `vladks-researcher`, NOT just `researcher` (if overriding)
4. **Avoid special chars**: Only letters, numbers, hyphens
5. **Keep it short**: Max 30 characters for readability

### Naming Patterns

```yaml
# Pattern 1: Action-Object
name: analyze-code
name: sync-upstream
name: build-package

# Pattern 2: Role-Specialization
name: researcher-extension-patterns
name: coder-typescript
name: tester-integration

# Pattern 3: Namespace-Role
name: vladks-researcher
name: vladks-build-automation
name: flow-nexus-sandbox

# Pattern 4: Tool-Function
name: git-conflict-resolver
name: npm-package-manager
name: docker-container-builder
```

---

## Troubleshooting Checklist

### Agent Not Appearing

- [ ] File in `.claude/agents/` tree?
- [ ] Frontmatter has `---` delimiters?
- [ ] `name` field present?
- [ ] `description` OR `metadata.description` present?
- [ ] YAML syntax valid? (test with `npx js-yaml`)
- [ ] Cache refreshed? (`npx claude-flow agent refresh`)
- [ ] File readable? (`chmod 644 agent.md`)

### Hooks Not Executing

- [ ] Hooks use valid bash syntax?
- [ ] Commands available in PATH?
- [ ] Exit codes handled correctly?
- [ ] Multi-line format correct? (use `|` after key)
- [ ] Special characters escaped?

### Override Not Working

- [ ] Name matches exactly (case-sensitive)?
- [ ] Cache cleared? (`rm -rf .swarm/`)
- [ ] Using unique name instead? (recommended)
- [ ] Documented in vladks-enhancements.md?

---

## Quick Reference Card

```
┌─────────────────────────────────────────────────────────────┐
│                   AGENT QUICK REFERENCE                     │
├─────────────────────────────────────────────────────────────┤
│ FILE LOCATION                                               │
│   .claude/agents/<category>/<agent-name>.md                 │
│                                                             │
│ REQUIRED FIELDS                                             │
│   name: agent-name                                          │
│   description: One-line description                         │
│                                                             │
│ OPTIONAL FIELDS                                             │
│   type: agent-type                                          │
│   color: "#HEX" | "colorname"                               │
│   capabilities: [array]                                     │
│   priority: low | medium | high | critical                 │
│   hooks: { pre: "", post: "" }                              │
│                                                             │
│ COMMANDS                                                    │
│   npx claude-flow agent list      # List all agents        │
│   npx claude-flow agent show <n>  # View agent details     │
│   npx claude-flow agent refresh   # Clear cache            │
│   npx claude-flow run <n> "task"  # Execute agent          │
│                                                             │
│ MEMORY COORDINATION                                         │
│   Key: swarm/<agent>/*            # Agent's own state      │
│   Key: swarm/shared/*             # Shared coordination    │
│   Namespace: coordination         # Always use this        │
└─────────────────────────────────────────────────────────────┘
```

---

## Additional Resources

- **agent-system-architecture.md**: System internals and discovery mechanism
- **agent-extension-patterns.md**: Implementation patterns and examples
- **vladks-enhancements.md**: Fork modification tracking
- **EXTENDED-RESEARCH-PLAN-FULL.md**: Research methodology and deliverables

---

**Template Version**: 1.0
**Last Updated**: 2025-10-09
**Maintained by**: vladks
