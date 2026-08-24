# Investigation 05: MCP Server Analysis & Optimization

## 🎯 Goal
Analyze all MCP servers, understand API requirements, and optimize for API-free usage with explicit ROI for any paid API features.

## 📊 Status
🟡 **In Progress** - Investigation started

## 🔍 Investigation Questions

### Primary Questions
1. **Which MCP servers are currently configured?**
   - claude-flow MCP server
   - flow-nexus MCP server
   - ruv-swarm MCP server
   - Others?

2. **Which features require paid Claude API?**
   - Which tools need API keys?
   - Which features call Claude API?
   - Cost per API call?
   - Token usage per operation?

3. **What works completely API-free?**
   - Local-only features
   - File-based operations
   - No external calls
   - Self-contained tools

4. **How to measure ROI for API features?**
   - Cost calculation
   - Value measurement
   - Comparison with alternatives
   - Explicit opt-in required

## 📋 Investigation Plan

### Phase 1: MCP Server Inventory
- [ ] List all configured MCP servers
- [ ] Document each server's tools
- [ ] Map tools to features
- [ ] Identify tool dependencies

### Phase 2: API Requirement Analysis
- [ ] Identify API-dependent tools
- [ ] Document API endpoints used
- [ ] Calculate costs per operation
- [ ] Find API-free alternatives

### Phase 3: Free-Tier Optimization
- [ ] List features that work without API
- [ ] Create API-free configuration
- [ ] Test without API keys
- [ ] Document limitations

### Phase 4: ROI Framework
- [ ] Design cost tracking
- [ ] Define value metrics
- [ ] Create opt-in mechanism
- [ ] Build approval workflow

### Phase 5: Configuration Optimization
- [ ] Create minimal MCP config
- [ ] Create API-free profile
- [ ] Measure context reduction
- [ ] Document trade-offs

## 📁 Investigation Files

- `README.md` - This file
- `notes.md` - Research findings
- `mcp-inventory.md` - All MCP servers and tools
- `api-requirements.md` - What needs API, what doesn't
- `free-tier-config.md` - API-free configuration
- `roi-framework.md` - Cost/benefit analysis system

## 🎯 End Goals

### 1. MCP Server Documentation
**Location**: `vladks-drafts/research/mcp-servers-guide.md`
**Content**:
- Complete inventory of all MCP tools
- API requirements per tool
- Cost analysis
- Free alternatives

### 2. API-Free Build Configuration
**Location**: `vladks/profiles/api-free.json`
**Content**:
- MCP servers that work without API
- Disabled API-dependent features
- Local-only operation mode

### 3. ROI Calculator
**Location**: `vladks/tools/api-roi-calculator.js`
**Purpose**:
- Calculate cost before API calls
- Compare with alternatives
- Require explicit approval
- Track usage and costs

## 🌟 MCP Server Categories

### Category 1: Core (API-Free)
**Servers**: ?
**Tools**: ?
**Purpose**: Local file operations, git, etc.
**API Required**: No ✅

### Category 2: Advanced (May Use API)
**Servers**: ?
**Tools**: ?
**Purpose**: ?
**API Required**: Sometimes ⚠️

### Category 3: Cloud (Requires API)
**Servers**: flow-nexus, ?
**Tools**: ?
**Purpose**: Cloud features, neural training
**API Required**: Yes ❌

## 📊 Preliminary Analysis (From /context)

### Current MCP Tools (1.3k tokens)
```
mcp__ide__getDiagnostics (611 tokens)
mcp__ide__executeCode (682 tokens)
```

**Questions**:
- Do these require API?
- What do they do?
- Can they be disabled?

### MCP Tools Mentioned in CLAUDE.md

**claude-flow MCP**:
- swarm_init
- agent_spawn
- task_orchestrate
- memory_usage
- neural_status
- github_swarm
- etc.

**flow-nexus MCP**:
- user_register
- user_login
- swarm_init
- sandbox_create
- neural_train
- etc.

**Need to determine**:
- Which are local vs cloud?
- Which need API keys?
- Which can be disabled?

## 💡 API-Free Strategy

### Local-Only Features
- File operations (Read, Write, Edit)
- Git operations (via Bash)
- Build tools (npm, node)
- Local testing
- Agent coordination (without API calls)

### Disable These
- Flow Nexus cloud features
- Neural training (if requires API)
- Cloud sandboxes (E2B)
- API-based code generation
- External API integrations

### Keep These (If API-Free)
- Local memory (SQLite)
- Hooks system
- SPARC workflow
- Local agent spawning
- File-based coordination

## ⚠️ API Usage Scenarios

### Scenario 1: Code Generation via Claude API
**Cost**: $X per 1000 tokens
**Alternative**: Local code templates
**ROI Requirement**: Must save > $Y in developer time

### Scenario 2: Neural Training via Flow Nexus
**Cost**: $X per training session
**Alternative**: Local model training (if possible)
**ROI Requirement**: Must improve performance by > Z%

### Scenario 3: Cloud Sandboxes
**Cost**: $X per hour
**Alternative**: Local docker containers
**ROI Requirement**: Must provide unique value

## 📋 ROI Framework Design

### Before Any API Call
```javascript
// Pseudocode
function beforeAPICall(operation) {
  const cost = calculateCost(operation);
  const alternatives = findAlternatives(operation);
  const roi = calculateROI(cost, operation);

  if (!userApproved(operation, cost, roi)) {
    return useAlternative(alternatives[0]);
  }

  trackUsage(operation, cost);
  return executeAPICall(operation);
}
```

### Approval Workflow
1. System detects API call needed
2. Calculates estimated cost
3. Shows alternatives
4. Requires user confirmation
5. Tracks usage
6. Reports actual cost after

## ✅ Success Criteria

- [ ] Complete inventory of MCP tools
- [ ] Identified all API dependencies
- [ ] Created API-free configuration
- [ ] Tested without any API keys
- [ ] Documented all limitations
- [ ] Built ROI calculator
- [ ] Implemented approval workflow
- [ ] Reduced context in API-free mode

## 🎯 Optimization Targets

### Context Reduction
- Current MCP tools: 1.3k tokens
- Target (minimal): 0-200 tokens
- Method: Disable unused servers

### Cost Control
- Zero API costs by default
- Explicit opt-in for any API use
- Track and report all API usage
- Monthly cost caps

---

**Investigation Owner**: vladks
**Start Date**: 2025-10-08
**Target Completion**: TBD
**Priority**: High (Foundational)
