# Experiments and Tests

**Investigation**: 07-mcp-context-mystery
**Purpose**: Validate hypotheses through testing

---

## 🧪 Planned Experiments

### Experiment 1: MCP Server Discovery
**Goal**: Trace how each MCP server gets loaded

**Method**:
1. Check global npm packages
2. Check project dependencies
3. Check for .mcp.json files
4. Check Claude Desktop config
5. Enable debug logging

**Expected Results**:
- Identify source of each server
- Understand auto-discovery mechanism

**Status**: Planned

---

### Experiment 2: Context Impact per Server
**Goal**: Measure real token cost of each MCP server

**Method**:
1. Start with 0 servers, measure baseline
2. Add claude-flow only, measure delta
3. Add ruv-swarm, measure delta
4. Add each server individually
5. Compare reported vs. actual

**Expected Results**:
- Token cost per server
- Validation of /context numbers
- Identify redundant tools

**Status**: Planned

---

### Experiment 3: Tool Call Tracking
**Goal**: Identify which tools are actually used

**Method**:
1. Enable MCP debug logging
2. Run typical workflows
3. Log all tool calls
4. Categorize by frequency
5. Identify never-used tools

**Expected Results**:
- List of essential tools
- List of optional tools
- List of unused tools

**Status**: Planned

---

### Experiment 4: Context Behavior at Limit
**Goal**: See what happens when context fills up

**Method**:
1. Create long conversation
2. Approach 200k limit
3. Trigger autocompact
4. Observe what gets removed
5. Check if MCP tools remain

**Expected Results**:
- Understanding of autocompact
- Priority of tool definitions
- Actual vs. theoretical limits

**Status**: Planned

---

### Experiment 5: Minimal Configuration Test
**Goal**: Find minimum viable MCP setup

**Method**:
1. Disable all MCP servers
2. Test basic workflows
3. Add servers one by one
4. Identify breaking points
5. Document minimum needs

**Expected Results**:
- Baseline configuration
- Feature-to-server mapping
- Optimization targets

**Status**: Planned

---

## 📊 Experiment Results

### [Experiment Name]
**Date**: YYYY-MM-DD
**Status**: Not Started | In Progress | Completed

**Setup**:


**Procedure**:
1.
2.
3.

**Results**:


**Observations**:


**Conclusions**:


**Next Steps**:


---

## 🔬 Test Data

### Baseline Measurements
- Context without MCP: [TBD]
- Context with claude-flow only: [TBD]
- Context with all servers: 132.9k (reported)

### Tool Call Logs
*Collect during experiments*

### Configuration Variants
*Document each tested configuration*

---

**Last Updated**: 2025-10-08
