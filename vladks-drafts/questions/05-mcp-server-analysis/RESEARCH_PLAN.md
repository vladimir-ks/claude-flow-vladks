# Investigation 05: MCP Server Analysis & Optimization - Research Plan

**Status**: 📋 Planning Complete - Ready for Research
**Created**: 2025-10-08
**Investigation Owner**: vladks
**Priority**: High (Foundational) - Blocks Investigation 04 (Profile System)

---

## Executive Summary

**Goal**: Analyze all MCP servers and tools, identify API requirements, create API-free configuration, and design ROI framework for paid features.

**End Deliverable**:
- `vladks-drafts/research/mcp-servers-guide.md` - Comprehensive MCP documentation
- `vladks/profiles/api-free-mcp.json` - API-free MCP configuration
- `vladks/tools/api-roi-calculator.js` - Cost tracking and approval

**Success Pattern**: Detailed inventory + practical configuration + cost transparency

---

## Research Questions to Answer

### 1. MCP Server Inventory
**Questions**:
- Which MCP servers are currently available?
- What tools does each server provide?
- How many tools total across all servers?
- What's the context cost per server?
- What's the overlap between servers?

**Research Methodology**:
- [ ] List all installed MCP servers
- [ ] Execute `claude mcp list` for details
- [ ] Document each server's tools
- [ ] Map tools to categories
- [ ] Measure context cost

**Expected Findings**:
- Complete MCP server inventory
- Tool count per server
- Tool categorization
- Context cost analysis
- Overlap/duplication map

---

### 2. API Requirement Analysis
**Questions**:
- Which tools call external APIs?
- Which APIs require paid access?
- What's the cost per API call?
- What are free alternatives?
- Can tools run offline?

**Research Methodology**:
- [ ] Read MCP server documentation
- [ ] Analyze tool source code
- [ ] Test tools without API keys
- [ ] Document API endpoints used
- [ ] Calculate costs

**Expected Findings**:
- API dependency map
- Cost per operation
- Free vs paid breakdown
- Offline capability matrix
- Alternative solutions

---

### 3. Free-Tier Optimization
**Questions**:
- What works completely API-free?
- What's the minimal viable MCP config?
- How much context can we save?
- What functionality do we lose?
- What are acceptable trade-offs?

**Research Methodology**:
- [ ] Test each server without credentials
- [ ] Document what works/breaks
- [ ] Create minimal configuration
- [ ] Measure context reduction
- [ ] Test core workflows

**Expected Findings**:
- API-free MCP server list
- Minimal configuration file
- Context reduction metrics
- Functionality trade-off matrix
- Core workflow validation

---

### 4. ROI Framework Design
**Questions**:
- How to calculate cost before API calls?
- How to track actual usage?
- When does paid API make sense?
- How to require explicit approval?
- How to measure value received?

**Research Methodology**:
- [ ] Design cost calculation formulas
- [ ] Create approval workflow
- [ ] Build usage tracking
- [ ] Define value metrics
- [ ] Plan reporting system

**Expected Findings**:
- Cost calculation methodology
- Approval workflow design
- Usage tracking architecture
- ROI measurement framework
- Reporting format

---

## Research Phases

### Phase 1: MCP Server Inventory (4-6 hours)
**Objective**: Complete catalog of all MCP servers and tools

**Tasks**:
1. List installed servers
   ```bash
   # Get all configured MCP servers
   claude mcp list

   # Installed servers in claude-flow
   ls /opt/homebrew/lib/node_modules/claude-flow/

   # Check for flow-nexus, ruv-swarm, etc.
   npm list -g | grep mcp
   ```

2. Document each server
   ```markdown
   ## MCP Server: claude-flow

   **Location**: `npx claude-flow@alpha mcp start`
   **Purpose**: Swarm orchestration and coordination
   **Tools Count**: X tools
   **Context Cost**: ~X tokens

   ### Tools:
   - swarm_init: Initialize swarm topology
   - agent_spawn: Spawn new agent
   - task_orchestrate: Coordinate tasks
   - ...
   ```

3. Categorize tools
   - **Coordination**: swarm_init, agent_spawn, task_orchestrate
   - **Monitoring**: swarm_status, agent_metrics, task_results
   - **Memory**: memory_usage, memory_store, memory_retrieve
   - **GitHub**: github_swarm, repo_analyze, pr_enhance
   - **Neural**: neural_train, neural_patterns
   - **System**: benchmark_run, features_detect

4. Measure context cost
   - Count tool descriptions
   - Measure token usage
   - Identify heavy servers
   - Find optimization opportunities

5. Map dependencies
   - Which tools depend on others?
   - Which are standalone?
   - What's the dependency graph?

**Deliverables**:
- `mcp-server-inventory.md` - Complete server list
- `mcp-tool-catalog.md` - All tools categorized
- `mcp-context-costs.md` - Token usage analysis
- `mcp-dependency-graph.md` - Tool relationships

---

### Phase 2: API Dependency Analysis (3-5 hours)
**Objective**: Identify which tools require API access and calculate costs

**Tasks**:
1. Read server documentation
   - claude-flow README
   - flow-nexus README
   - ruv-swarm README
   - Other servers

2. Analyze tool source code
   ```bash
   # Find API calls in claude-flow
   cd /opt/homebrew/lib/node_modules/claude-flow
   grep -r "anthropic.com/v1" .
   grep -r "api.openai.com" .
   grep -r "ANTHROPIC_API_KEY" .
   ```

3. Test without API keys
   ```bash
   # Remove API keys temporarily
   unset ANTHROPIC_API_KEY
   unset OPENAI_API_KEY

   # Try each MCP tool
   claude mcp test-tool swarm_init
   # Document: works / fails / partial
   ```

4. Document API endpoints
   ```markdown
   ## Tool: neural_train

   **API Required**: Yes
   **Endpoint**: Anthropic Claude API
   **Cost**: $X per 1M tokens
   **Alternative**: Local model training (if possible)
   ```

5. Calculate costs
   ```markdown
   | Operation | API Calls | Token Usage | Cost | Frequency |
   |-----------|-----------|-------------|------|-----------|
   | Swarm init | 0 | 0 | $0 | Once per session |
   | Neural train | 5-10 | 100k | $X | Per training |
   | Code gen | 1 | 10k | $X | Per generation |
   ```

**Deliverables**:
- `api-dependency-map.md` - Tool → API mapping
- `api-endpoint-inventory.md` - All APIs used
- `api-cost-analysis.md` - Cost per operation
- `offline-capability-matrix.md` - What works offline

---

### Phase 3: Free-Tier Configuration (2-4 hours)
**Objective**: Create working API-free MCP configuration

**Tasks**:
1. Identify API-free servers
   ```markdown
   ## API-Free MCP Servers:
   - claude-flow: Core coordination (local only)
   - ide integration: File operations (local)
   - NOT flow-nexus: Requires cloud access
   - NOT neural features: May require API
   ```

2. Create minimal config
   ```json
   // api-free-mcp.json
   {
     "mcpServers": {
       "claude-flow": {
         "command": "npx",
         "args": ["-y", "claude-flow@alpha", "mcp", "start"],
         "tools": {
           "enabled": [
             "swarm_init",
             "agent_spawn",
             "task_orchestrate",
             "memory_store",
             "memory_retrieve"
           ],
           "disabled": [
             "neural_*",
             "cloud_*",
             "api_*"
           ]
         }
       }
     }
   }
   ```

3. Test configuration
   - Apply config
   - Test core workflows
   - Verify no API calls
   - Document limitations

4. Measure context reduction
   ```bash
   # Before (all MCP servers)
   Context: 2,834 tokens (MCP: 1,300 tokens)

   # After (API-free only)
   Context: 1,534 tokens (MCP: 200 tokens)

   # Reduction: 1,300 tokens (45% of total)
   ```

5. Document trade-offs
   ```markdown
   ## What Works (API-Free):
   - ✅ Swarm coordination
   - ✅ Agent spawning
   - ✅ Memory management
   - ✅ File operations
   - ✅ Git integration

   ## What Doesn't Work:
   - ❌ Neural training
   - ❌ Cloud sandboxes
   - ❌ Flow Nexus features
   - ❌ AI-powered code generation
   ```

**Deliverables**:
- `api-free-servers.md` - Which servers work without API
- `api-free-mcp.json` - Working configuration
- `api-free-validation.md` - Test results
- `context-reduction-metrics.md` - Measurements
- `feature-trade-offs.md` - What you gain/lose

---

### Phase 4: ROI Framework Design (3-4 hours)
**Objective**: Create system for cost tracking and approval

**Tasks**:
1. Design cost calculation
   ```javascript
   class APICostCalculator {
     calculateCost(operation) {
       const pricing = {
         'neural_train': { tokens: 100000, cost: 0.30 },
         'code_gen': { tokens: 10000, cost: 0.03 },
         'cloud_sandbox': { hourly: 0.25 }
       };

       return pricing[operation] || { cost: 0 };
     }

     estimateMonthly(usage) {
       // Project monthly cost based on usage
     }
   }
   ```

2. Design approval workflow
   ```markdown
   ## API Call Detected

   **Operation**: neural_train
   **Estimated Cost**: $0.30
   **Alternative**: Local training (slower, free)

   **Question**: Proceed with paid API call?
   Options:
   1. Yes, use API ($0.30)
   2. No, use alternative (free, slower)
   3. No, skip this operation
   4. Always approve this operation
   5. Never approve, always use alternative

   Your choice: _
   ```

3. Design usage tracking
   ```javascript
   class APIUsageTracker {
     track(operation, cost, success) {
       // Log to database
       // Update running totals
       // Check against budget
     }

     getMonthlyReport() {
       // Generate usage report
       // Show cost breakdown
       // Project remaining budget
     }
   }
   ```

4. Define value metrics
   ```markdown
   ## ROI Measurement

   **Cost**: $X spent on API
   **Time Saved**: X hours (valued at $Y/hour)
   **Quality Improvement**: X% better outcomes
   **Net Value**: $Y - $X = $Z

   **Decision**: Worth it? Yes/No
   ```

5. Design reporting
   ```markdown
   ## Monthly API Usage Report

   **Period**: October 2025
   **Total Cost**: $12.34
   **Budget**: $50.00 (24% used)

   **Breakdown**:
   | Operation | Count | Total Cost | Avg Cost |
   |-----------|-------|------------|----------|
   | neural_train | 5 | $8.00 | $1.60 |
   | code_gen | 20 | $3.34 | $0.17 |
   | cloud_sandbox | 2h | $1.00 | $0.50/h |

   **Recommendations**:
   - Code gen ROI positive (saves 30min each)
   - Neural training ROI negative (local works fine)
   - Consider disabling neural_train
   ```

**Deliverables**:
- `cost-calculation-design.md` - How to calculate costs
- `approval-workflow-spec.md` - User approval process
- `usage-tracking-architecture.md` - Tracking system
- `roi-measurement-framework.md` - Value calculation
- `api-roi-calculator.js` - Implementation

---

### Phase 5: Configuration Optimization (2-3 hours)
**Objective**: Create optimized MCP configurations for different profiles

**Tasks**:
1. Create minimal MCP config
   ```json
   // profiles/minimal-mcp.json
   {
     "mcpServers": {}  // No MCP servers at all
   }
   ```

2. Create development MCP config
   ```json
   // profiles/development-mcp.json
   {
     "mcpServers": {
       "claude-flow": {
         "command": "npx",
         "args": ["-y", "claude-flow@alpha", "mcp", "start"],
         "disabled_tools": ["neural_*", "cloud_*"]
       }
     }
   }
   ```

3. Create api-free MCP config
   ```json
   // profiles/api-free-mcp.json
   {
     "mcpServers": {
       "claude-flow": {
         "command": "npx",
         "args": ["-y", "claude-flow@alpha", "mcp", "start"],
         "disabled_tools": [
           "neural_*",
           "cloud_*",
           "api_*",
           "flow-nexus_*"
         ]
       }
     }
   }
   ```

4. Create full MCP config
   ```json
   // profiles/full-mcp.json
   {
     "mcpServers": {
       "claude-flow": { ... },
       "flow-nexus": { ... },
       "ruv-swarm": { ... }
     }
   }
   ```

5. Measure each config
   ```markdown
   | Profile | MCP Servers | Tools | Context | API Req | Cost/mo |
   |---------|-------------|-------|---------|---------|---------|
   | minimal | 0 | 0 | 0 | No | $0 |
   | development | 1 | 20 | 200 | No | $0 |
   | api-free | 1 | 30 | 300 | No | $0 |
   | full | 3 | 216 | 1,300 | Yes | $X |
   ```

**Deliverables**:
- `profiles/minimal-mcp.json`
- `profiles/development-mcp.json`
- `profiles/api-free-mcp.json`
- `profiles/full-mcp.json`
- `mcp-profile-comparison.md` - Feature matrix

---

### Phase 6: Testing & Validation (2-3 hours)
**Objective**: Verify all configurations work as expected

**Tasks**:
1. Test each MCP profile
   - Apply configuration
   - Test core workflows
   - Verify tool availability
   - Check for API calls

2. Test cost tracking
   - Trigger API operation
   - Verify cost calculation
   - Test approval workflow
   - Check usage logging

3. Test offline mode
   - Disable network
   - Test API-free config
   - Verify graceful degradation
   - Document failures

4. Performance testing
   - Measure startup time per profile
   - Check memory usage
   - Test responsiveness
   - Optimize bottlenecks

5. Cross-profile testing
   - Switch between profiles
   - Verify clean transitions
   - Test profile inheritance
   - Check for conflicts

**Deliverables**:
- `mcp-profile-testing.md` - All test scenarios
- `cost-tracking-validation.md` - ROI system tests
- `offline-mode-testing.md` - Network-free validation
- `performance-benchmarks.md` - Speed/memory metrics
- `cross-profile-testing.md` - Switching validation

---

## Final Deliverables Structure

### 1. mcp-servers-guide.md (Target: ~1,200 lines)
**Location**: `vladks-drafts/research/mcp-servers-guide.md`
**Contents**:
- Complete MCP server inventory
- All tools documented
- API requirements per tool
- Cost analysis
- Free alternatives
- Configuration examples
- Usage patterns
- Troubleshooting

---

### 2. API-Free MCP Configuration
**Location**: `vladks/profiles/api-free-mcp.json`
**Contents**:
- Working API-free config
- Commented and explained
- Ready to use

---

### 3. MCP Profile Collection
**Location**: `vladks/profiles/mcp/`
**Contents**:
- `minimal-mcp.json` - No MCP servers
- `development-mcp.json` - Local MCP only
- `api-free-mcp.json` - No API dependencies
- `full-mcp.json` - Everything enabled

---

### 4. ROI Calculator Tool
**Location**: `vladks/tools/api-roi-calculator.js`
**Contents**:
- Cost calculation logic
- Usage tracking
- Approval workflow
- Reporting system

---

### 5. Supporting Documentation

**User-Facing**:
- `MCP_QUICK_START.md` - Getting started guide
- `API_FREE_SETUP.md` - No-API configuration
- `COST_TRACKING.md` - How to use ROI calculator

**Technical**:
- `MCP_ARCHITECTURE.md` - How MCP system works
- `OPTIMIZATION_GUIDE.md` - Reducing context
- `TROUBLESHOOTING_MCP.md` - Common issues

---

## Success Criteria

### Research Phase Complete When:
- [ ] All MCP servers inventoried
- [ ] API dependencies mapped
- [ ] API-free config created and tested
- [ ] ROI framework designed
- [ ] All profiles created
- [ ] Context reduction measured

### Production Ready When:
- [ ] MCP guide complete (1,200 lines)
- [ ] API-free config validated
- [ ] All MCP profiles working
- [ ] ROI calculator implemented
- [ ] Documentation polished
- [ ] Moved to appropriate directories

---

## Timeline Estimate

**Research Phase**: 16-25 hours
- Phase 1: 4-6 hours (Inventory)
- Phase 2: 3-5 hours (API Analysis)
- Phase 3: 2-4 hours (Free-Tier Config)
- Phase 4: 3-4 hours (ROI Framework)
- Phase 5: 2-3 hours (Optimization)
- Phase 6: 2-3 hours (Testing)

**Documentation Phase**: 4-6 hours
- Write comprehensive guide
- Polish configurations
- Create supporting docs

**Total Estimate**: 20-31 hours (2-4 full work days)

---

## Dependencies

**Investigation 04 (Profile System)**: ⚠️ BLOCKED by this
- Profile system needs MCP configuration knowledge
- Must know which servers for which profile
- This is foundational research

**Claude Code MCP Knowledge**: Required
- Understanding of MCP protocol
- How servers connect
- How tools register

---

## Expected Findings

### MCP Server Categories

**Category 1: Core (API-Free)**
- claude-flow coordination tools
- Local file operations
- Git integration
- **Total**: ~30 tools, ~200 tokens

**Category 2: Enhanced (Optional API)**
- Advanced coordination
- Performance monitoring
- GitHub integration (free tier)
- **Total**: ~20 tools, ~150 tokens

**Category 3: Cloud (Requires API/Payment)**
- flow-nexus features
- Neural training
- Cloud sandboxes (E2B)
- AI-powered code generation
- **Total**: ~166 tools, ~950 tokens

### Context Reduction Potential

| Configuration | Tools | Context | Reduction | API Required |
|---------------|-------|---------|-----------|--------------|
| Full (baseline) | 216 | 1,300 tokens | 0% | Yes |
| API-Free | 50 | 350 tokens | 73% | No |
| Development | 30 | 200 tokens | 85% | No |
| Minimal | 0 | 0 tokens | 100% | No |

---

**Investigation Owner**: vladks
**Created**: 2025-10-08
**Status**: 📋 Ready for Research
**Estimated Completion**: 20-31 hours of focused work
**Priority**: HIGH - Foundational for Profile System
