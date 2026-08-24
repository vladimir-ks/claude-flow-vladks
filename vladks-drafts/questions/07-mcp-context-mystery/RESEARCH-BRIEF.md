# Research Brief: claude-flow Context Optimization Investigation

**Investigation**: 07-mcp-context-mystery
**Date**: 2025-10-08
**Status**: Ready for Research Agent
**Priority**: High
**Scope**: claude-flow v2.5.0-alpha.131 specific (NOT generic MCP)

---

## 🚨 CRITICAL: This is About claude-flow, Not Generic MCP

**IMPORTANT**: We are specifically investigating **claude-flow**'s MCP implementation and context usage. We are **NOT** interested in:
- Generic MCP optimization strategies
- Other MCP servers' approaches
- Theoretical MCP protocol improvements
- Non-claude-flow specific solutions

**Focus Areas**:
1. claude-flow's specific MCP tool loading mechanism
2. claude-flow community solutions and workarounds
3. claude-flow configuration options and profiles
4. CLI tools that work with claude-flow's MCP setup
5. claude-flow forks/variants with optimizations

---

## 🎯 Primary Research Objective

**FIRST**: Validate whether this is actually a problem or a reporting issue.

**Our hypothesis**: The `/context` command may be misreporting, or the reported 132.9k tokens may not actually impact performance as much as the numbers suggest.

**We need to confirm**:
1. Do claude-flow users actually experience context overflow issues?
2. Is the 132.9k token consumption real or a reporting bug?
3. Does it impact workflow in practice or just look bad on paper?
4. Are there users happily using claude-flow with all tools loaded?

**ONLY IF problem is confirmed**: Then research solutions for selective tool loading.

---

## 📋 Background Context

### Our Specific Setup

**What we're running**:
- **claude-flow version**: v2.5.0-alpha.131
- **Claude Code**: Latest version (as of 2025-10-08)
- **Environment**: macOS (Darwin 23.6.0), Node.js v24.7.0
- **Configuration**: `.claude/settings.json` with `enabledMcpjsonServers: ["claude-flow", "ruv-swarm"]`

**What Claude Code reports** (via `/context`):
- 216 MCP tool schemas consuming 132.9k tokens (66.5% of 200k context)
- 5 MCP servers running: claude-flow (88 tools), ruv-swarm (24 tools), flow-nexus (92 tools), ide (2 tools), agentic-payments (10 tools)
- Total context: 280k/200k tokens (140% - appears over limit!)

**But the system works perfectly**:
- No performance issues observed
- Long conversations work fine
- No error messages about context
- No workflow disruptions

### What We've Discovered

**Architecture Reality**:
- Tool SCHEMAS (JSON definitions): ARE in Claude's context (~132.9k tokens)
- Tool HANDLERS (actual code): Run in separate stdio processes (NOT in context)
- Tool EXECUTION: Happens externally (NOT in context)
- Tool RESULTS: Temporary, autocompacted after use (NOT permanently in context)

**Auto-Discovery Mystery**:
- Only 2 servers explicitly enabled in settings
- But 5 servers actually loading
- Cause: Auto-discovery from `.roo/`, `.cursor/`, global npm packages
- This explains the "extra" 3 servers and ~74.1k extra tokens

**Tool Usage Pattern**:
- 216 tools available
- Only ~20-40 actually used in typical workflows
- 140-180 tool schemas loaded but never called
- All 88 claude-flow tools require orchestrator to run

**Key Question**: If it works fine, is it actually a problem?

---

## 🔍 Research Questions

### ⚠️ VALIDATION QUESTIONS (HIGHEST PRIORITY)

#### Q0: Is This Actually a Problem? (ANSWER FIRST!)
**Critical validation research**:
- Do claude-flow users report context overflow issues?
- Are there GitHub issues about claude-flow context problems?
- Do users complain about running out of context with claude-flow?
- Is anyone actively working around this in the claude-flow community?

**Search specifically**:
```
repo:ruvnet/claude-flow "context" "overflow"
repo:ruvnet/claude-flow "context" "limit"
repo:ruvnet/claude-flow "132k" OR "130k" OR "context usage"
repo:ruvnet/claude-flow "enabledMcpjsonServers" "reduce" OR "optimize"
"claude-flow" "too many tools" OR "context full"
```

**Expected Findings**:
- Either: "Yes, this is a known pain point with X issues and Y workarounds"
- Or: "No, users aren't experiencing this problem - reporting may be misleading"

**This determines whether we proceed with solution research!**

---

### Primary Questions (ONLY IF Problem Confirmed)

#### Q1: claude-flow Community Experience
**Search for claude-flow specific issues**:
- GitHub issues in ruvnet/claude-flow about context
- claude-flow Discord/community discussions
- claude-flow user complaints about tool loading
- Reported performance impacts specific to claude-flow
- Workarounds users have discovered for claude-flow

**Keywords** (claude-flow specific):
- `repo:ruvnet/claude-flow "context"`
- `repo:ruvnet/claude-flow "MCP tools"`
- `repo:ruvnet/claude-flow "enabledMcpjsonServers"`
- `"claude-flow" "context overflow"`
- `"claude-flow" "too many tools"`
- `"claude-flow v2.5" "context"`

**Expected Findings**:
- How widespread in claude-flow community?
- Do claude-flow users notice it in practice?
- What impact on claude-flow workflows?
- Patterns in claude-flow user complaints?

---

#### Q2: claude-flow Solutions and Workarounds
**Search for claude-flow specific solutions**:
- Profile-based configuration in claude-flow or forks
- Selective tool loading in claude-flow
- claude-flow configuration management approaches
- Tool enabling/disabling in claude-flow
- claude-flow forks with optimization features

**Keywords** (claude-flow ecosystem):
- `repo:ruvnet/claude-flow "profile"`
- `"claude-flow" "profile" "configuration"`
- `"claude-flow" "enable" "disable" "tools"`
- `"claude-flow" "selective loading"`
- `"claude-flow fork" "optimization"`
- `language:TypeScript claude-flow enabledMcpjsonServers`

**Expected Findings**:
- Has anyone implemented profile systems FOR claude-flow?
- Are there claude-flow forks with this feature?
- What approaches have claude-flow users tried?
- Which solutions work well with claude-flow v2.5?

---

#### Q3: CLI Tools for MCP Configuration Management (HIGH PRIORITY)
**This is a key research area**: Investigate tools that can switch MCP configurations programmatically.

**What we're looking for**:
- CLI tools that modify `.claude/settings.json`
- Scripts that switch MCP server configurations
- Git worktree-aware configuration tools
- Project-specific MCP profile switchers
- Branch-specific configuration management

**Search patterns**:
```
"claude-flow" "CLI" "configuration"
".claude/settings.json" "switch" OR "profile"
"enabledMcpjsonServers" "cli" OR "command"
"MCP configuration" "git worktree"
"MCP profile" "switch" "command line"
language:bash ".claude/settings.json"
language:python "claude" "mcp" "config"
```

**Specific questions**:
1. Does claude-flow have built-in profile switching?
2. Are there community CLI tools for this?
3. How do users currently switch between configs?
4. Can it be automated per-project or per-branch?
5. Are there examples of git hook integration?

**Desired findings**:
- Existing CLI tool: `claude-flow profile use minimal`
- Scripts: `switch-mcp-profile.sh dev|full|minimal`
- Git integration: `.git/hooks/post-checkout` switching configs
- Worktree support: Different configs per worktree
- Environment-based: `CLAUDE_MCP_PROFILE=dev claude`

**Why this matters**: A CLI tool would enable:
- `claude-flow profile use minimal` - For simple projects
- `claude-flow profile use dev` - For development with swarms
- `claude-flow profile use full` - For advanced features
- `git worktree add ../feature-branch && cd ../feature-branch && claude-flow profile use minimal`
- Project-specific profiles in `.claude/settings.json`

---

#### Q4: claude-flow Source Code Configuration Points
**Search for claude-flow specific code**:
- claude-flow's tool registration mechanism
- How claude-flow loads `enabledMcpjsonServers`
- claude-flow's configuration schema
- Extension points in claude-flow for tool filtering
- claude-flow's MCP server implementation

**Keywords** (claude-flow codebase):
- `repo:ruvnet/claude-flow path:src "enabledMcpjsonServers"`
- `repo:ruvnet/claude-flow "tool registration"`
- `repo:ruvnet/claude-flow "loadTools" OR "registerTools"`
- `repo:ruvnet/claude-flow language:TypeScript "profile"`
- `repo:ruvnet/claude-flow "settings.json" "schema"`

**Expected Findings**:
- How does claude-flow load tool schemas?
- Where to inject profile-based filtering?
- Are there hooks for conditional tool loading?
- Can we extend without forking?

---

#### Q5: claude-flow Forks and Variants
**Search for forks of claude-flow with optimizations**:
- Forks that added profile systems
- Variants with reduced tool sets
- Community-enhanced versions
- Patches for selective loading

**Search patterns**:
```
forks:ruvnet/claude-flow "profile" OR "optimize" OR "context"
forks:ruvnet/claude-flow "enabledMcpjsonServers"
"claude-flow fork" "optimization"
"claude-flow" site:github.com "context" "optimization"
```

**Expected Findings**:
- Which forks have profile features?
- Are optimizations ready to use?
- Can we merge their changes?
- Which approach is best maintained?

---

#### Q6: Real-World Impact Measurement
**Search for claude-flow users' actual experiences**:
- Performance reports from claude-flow users
- Before/after measurements
- Workflow impact descriptions
- Token usage analysis from real projects

**Keywords**:
- `"claude-flow" "context" "usage" "report"`
- `"claude-flow" "tokens" "measurement"`
- `"claude-flow" "performance" "impact"`
- `"claude-flow" "workflow" "context limit"`

**Expected Findings**:
- Do users actually measure impact?
- What are real-world token savings?
- Performance differences in practice?
- Workflow improvements reported?

---

### Secondary Questions

#### Q6: Alternative Approaches
**Research**:
- Just-in-time tool loading
- Server-side tool filtering
- Client-side schema caching
- Tool schema compression
- Dynamic tool registration

---

#### Q7: Fork and Extension Projects
**Search for**:
- claude-flow forks with optimizations
- Claude Code extensions for MCP
- Community patches and PRs
- Alternative implementations
- Enhancement proposals

**Repositories to check**:
- github.com/ruvnet/claude-flow (issues, PRs, forks)
- github.com/anthropics/claude-code (if accessible)
- Related MCP server projects
- Community optimization projects

---

#### Q8: Developer Feedback and Feature Requests
**Search for**:
- Feature requests for selective MCP loading
- Developer discussions on context limits
- Anthropic's roadmap for MCP improvements
- Beta features or experimental flags
- Upcoming Claude Code releases

---

## 📊 Specific Investigation Tasks

### Task 1: Issue and Discussion Search

**Search GitHub Issues**:
```
Search queries:
1. repo:ruvnet/claude-flow "context" "MCP"
2. repo:ruvnet/claude-flow "enabledMcpjsonServers"
3. "Claude Code" "MCP" "context overflow"
4. "MCP tools" "context limit" "200k"
```

**Expected Output**:
- List of relevant issues with summaries
- Community-proposed solutions
- Maintainer responses
- Status of related PRs

---

### Task 2: Configuration Pattern Analysis

**Analyze**:
- `.claude/settings.json` schema
- MCP server configuration standards
- Profile-based config examples
- Environment variable patterns

**Find Examples of**:
- Minimal MCP configurations
- Project-specific MCP setups
- Tool categorization systems
- Runtime configuration switching

---

### Task 3: Code Implementation Search

**Search for Code Examples**:
```
Language: TypeScript, JavaScript, JSON
Patterns:
- Profile loading mechanisms
- Tool filtering logic
- Dynamic MCP registration
- Lazy-loading implementations
- Whitelist/blacklist systems
```

**Platforms**:
- GitHub code search
- StackOverflow
- Dev.to
- Medium articles
- Personal blogs

---

### Task 4: Documentation Review

**Review Official Docs**:
- Claude Code documentation
- MCP protocol specification
- SDK reference documentation
- Configuration guides
- Best practices

**Look for**:
- Supported configuration options
- Optimization recommendations
- Tool loading mechanisms
- Context management strategies

---

### Task 5: Community Solutions Inventory

**Create Catalog of**:
- Existing profile systems (links, descriptions)
- Tool whitelisting implementations
- Lazy-loading mechanisms
- Configuration templates
- Migration guides

**Format**: Table with columns:
- Solution Name
- Repository/Source
- Implementation Status
- Pros/Cons
- Compatibility
- Adoption Level

---

## 🎯 Desired Outputs

### Output 0: Problem Validation Report (REQUIRED FIRST!)
**Contents**:
- **Is this actually a problem?** Evidence from claude-flow community
- Do claude-flow users experience context issues in practice?
- Is the /context reporting accurate or misleading?
- Real-world impact on claude-flow workflows
- Decision: "Proceed with solutions research" OR "Problem is theoretical/reporting bug"

**Format**: Clear YES/NO recommendation with evidence

**This determines whether we continue to Outputs 1-5!**

---

### Output 1: claude-flow Community Analysis (IF problem confirmed)
**Contents**:
- How common in claude-flow user base?
- Who's affected most (what use cases)?
- Severity level in claude-flow community
- Urgency for claude-flow users
- Existing workarounds claude-flow users employ

**Format**: Executive summary (2-3 paragraphs) specific to claude-flow

---

### Output 2: CLI Tools & Configuration Management (HIGH PRIORITY)
**Contents**:
- Existing CLI tools for claude-flow profile switching
- Scripts that modify `.claude/settings.json`
- Git worktree integration examples
- Branch-specific configuration approaches
- Environment variable patterns

**Format**: Catalog with usage examples
```bash
# Example of what we're looking for:
claude-flow profile use minimal
claude-flow profile use dev
claude-flow profile use full
# Or:
switch-claude-profile minimal
# Or:
export CLAUDE_FLOW_PROFILE=dev
```

**Include**: Installation instructions, compatibility notes

---

### Output 3: claude-flow Solutions Catalog (IF problem confirmed)
**Contents**:
- claude-flow specific solutions (NOT generic MCP)
- claude-flow forks with profile features
- Implementation details for claude-flow v2.5
- Pros/cons analysis for claude-flow ecosystem
- Effort estimates for claude-flow integration

**Format**: Comparison table + detailed descriptions

---

### Output 4: Implementation Guide for claude-flow (IF problem confirmed)
**Contents**:
- Best approach for claude-flow v2.5.0-alpha.131
- Step-by-step implementation for claude-flow
- Code examples from claude-flow codebase
- Configuration templates for claude-flow
- Testing strategy with claude-flow

**Format**: Implementation guide specific to our version

---

### Output 5: Upstream Contribution Assessment
**Contents**:
- Is this worth contributing to ruvnet/claude-flow?
- Similar PRs in claude-flow repository?
- Maintainer receptiveness (from issue history)
- claude-flow contribution guidelines
- Draft PR description for claude-flow

**Format**: Contribution roadmap for claude-flow

---

### Output 6: Ready-to-Use Solution (IF problem confirmed)
**Contents**:
- Working CLI tool or script
- Profile configurations for claude-flow
- Installation instructions
- Documentation
- Test cases with claude-flow
- Migration guide

**Format**: Installable package ready to use with claude-flow

---

## 📁 Information to Provide

### Current Configuration

**.claude/settings.json**:
```json
{
  "enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
}
```

**Actual servers loading**:
- claude-flow (88 tools)
- ruv-swarm (24 tools)
- flow-nexus (92 tools) - auto-discovered
- ide (2 tools) - auto-discovered
- agentic-payments (10 tools) - auto-discovered

**Total**: 216 tool schemas, 132.9k tokens

---

### Our Analysis So Far

**Key Findings**:
1. Tool schemas ARE in context (132.9k tokens)
2. Tool execution is external (already optimized)
3. Only ~20-40 tools actually used
4. 140-180 tool schemas loaded unnecessarily
5. Auto-discovery loads unwanted servers

**What We Want**:
1. Load only needed tool schemas
2. Reduce from 216 to 20-40 tools
3. Free up 100k+ tokens for conversation
4. Support multiple profiles (minimal, dev, full)
5. Make it configurable per project

---

### Technical Context

**Environment**:
- Claude Code (latest version)
- claude-flow v2.5.0-alpha.131
- macOS (Darwin 23.6.0)
- Node.js v24.7.0

**MCP Servers Used**:
- claude-flow (required for swarm features)
- ruv-swarm (enhanced coordination)
- flow-nexus (cloud features - rarely needed)
- ide (Jupyter integration - occasionally)
- agentic-payments (blockchain - never used)

---

## 🎯 Success Criteria

### The research is successful if we can answer:

**CRITICAL FIRST QUESTION**:
0. ✅ **Is this actually a problem for claude-flow users?**
   - Evidence from claude-flow community (issues, discussions, complaints)
   - Real-world impact documented (not theoretical)
   - Clear YES/NO answer with supporting data
   - **If NO**: Stop here, report findings, no implementation needed
   - **If YES**: Proceed to questions 1-5

**ONLY IF Problem Confirmed**:

1. ✅ **Is this a known issue in claude-flow?**
   - Evidence from ruvnet/claude-flow repository
   - Pattern of complaints in claude-flow community
   - Workarounds claude-flow users have tried

2. ✅ **Has it been solved in claude-flow ecosystem?**
   - Existing implementations in claude-flow or forks
   - Working code examples from claude-flow projects
   - Reference configurations for claude-flow v2.5

3. ✅ **Are there CLI tools for claude-flow configuration?**
   - Existing tools that switch claude-flow profiles
   - Scripts for managing `.claude/settings.json`
   - Integration with git worktrees
   - Ready-to-use solutions

4. ✅ **What's the best solution for claude-flow?**
   - Clear recommendation specific to claude-flow v2.5
   - Implementation details for claude-flow
   - Pros/cons for claude-flow use case

5. ✅ **Can we contribute to claude-flow upstream?**
   - Maintainer interest in claude-flow project
   - Contribution path for ruvnet/claude-flow
   - Value to claude-flow community

6. ✅ **Is it worth implementing for claude-flow?**
   - Real-world impact in claude-flow workflows
   - Effort vs benefit for claude-flow users
   - Risk assessment for claude-flow v2.5

---

## 📊 Deliverable Format

### Research Report Structure

```markdown
# claude-flow Context Optimization Research Report

## Part 1: Problem Validation (REQUIRED FIRST!)

### Is This Actually a Problem?
- **Verdict**: YES / NO / UNCLEAR
- Evidence from claude-flow community
- Real-world impact data
- Comparison: reported vs. actual issues

### Decision
- [ ] Problem confirmed - Proceed with solutions research
- [ ] Problem NOT confirmed - Document why and stop
- [ ] Unclear - Recommend experimental testing

---

## Part 2: Solutions Research (ONLY IF Problem Confirmed)

### Executive Summary
- Key findings specific to claude-flow
- Recommended solution for claude-flow v2.5
- Implementation effort estimate
- Expected impact on claude-flow workflows

### claude-flow Community Analysis
- Issue prevalence in ruvnet/claude-flow
- claude-flow user complaints
- Existing workarounds in claude-flow ecosystem
- Pain points specific to claude-flow

### CLI Tools & Configuration Management (HIGH PRIORITY)
#### Existing Tools
- Tool 1: [Name]
  - What it does
  - Installation: `npm install -g ...`
  - Usage: `claude-flow profile use dev`
  - Compatibility with claude-flow v2.5
  - Source/Repository

- Tool 2: [Name]
  [Same structure]

#### Scripts & Helpers
- Manual scripts found
- Git hook examples
- Worktree integration patterns
- Environment variable approaches

### claude-flow Solutions Catalog
#### Solution 1: [Name]
- Description
- Source/Repository (claude-flow fork or PR)
- Implementation details for claude-flow
- Pros/cons for claude-flow v2.5
- Compatibility with our setup
- Adoption level in claude-flow community

#### Solution 2: [Name]
[Same structure]

### Technical Analysis (claude-flow specific)
- claude-flow configuration options
- claude-flow code extension points
- Implementation patterns in claude-flow codebase
- Code examples from claude-flow

### Recommendations
#### Primary Recommendation for claude-flow
- Why this approach for claude-flow?
- Implementation plan for claude-flow v2.5
- Code snippets from claude-flow codebase
- Migration steps
- Testing with claude-flow

#### Alternative Approaches
- Backup options for claude-flow
- Trade-offs in claude-flow context
- Use cases for different approaches

### Upstream Contribution to claude-flow
- Value to ruvnet/claude-flow project
- Maintainer interest (from issues/PRs)
- PR strategy for claude-flow
- Timeline for claude-flow contribution

### Implementation Guide for claude-flow
- Step-by-step for claude-flow v2.5
- Configuration templates for claude-flow
- Code examples adapted to our version
- Testing plan with claude-flow

### References
- claude-flow GitHub issues
- claude-flow documentation
- claude-flow forks and PRs
- claude-flow community discussions
- CLI tools for claude-flow

### Appendix
- Full configuration examples for claude-flow
- Code implementations from claude-flow
- Test cases for claude-flow v2.5
- CLI tool installation guides
```

---

## 🔍 Search Strategy

### ⚠️ Search Priority: claude-flow FIRST!

**Search Order** (from most to least relevant):
1. **ruvnet/claude-flow repository** - Issues, PRs, discussions, code
2. **claude-flow forks** - Community enhancements
3. **claude-flow documentation** - Official guides
4. **claude-flow community** - Discord, Reddit posts
5. **CLI tools** - Existing profile/config management tools

**DO NOT prioritize**:
- Generic MCP optimization guides
- Other MCP servers' approaches
- Theoretical MCP protocol discussions

---

### Platforms to Search (claude-flow focused)

**Primary** (claude-flow ecosystem):
- GitHub ruvnet/claude-flow (issues, PRs, code, wiki, discussions)
- claude-flow forks and variants
- claude-flow documentation and README
- NPM package page for claude-flow

**Secondary** (claude-flow community):
- Reddit: search "claude-flow" specifically
- Discord: Anthropic server, claude-flow mentions
- StackOverflow: [claude-flow] tag
- Dev.to / Medium: "claude-flow" articles
- Personal blogs using claude-flow

**Tertiary** (tools and utilities):
- GitHub code search for `.claude/settings.json` management
- NPM search for claude-flow profile tools
- GitHub topics: claude-flow, claude-code-mcp, mcp-profiles

---

### Search Queries (claude-flow specific!)

**GitHub Issues (HIGHEST PRIORITY)**:
```
# Problem validation:
repo:ruvnet/claude-flow is:issue "context"
repo:ruvnet/claude-flow is:issue "context" "overflow" OR "limit"
repo:ruvnet/claude-flow is:issue "enabledMcpjsonServers"
repo:ruvnet/claude-flow is:issue "tools" "too many" OR "reduce"
repo:ruvnet/claude-flow is:issue "profile" OR "configuration"

# Solutions search:
repo:ruvnet/claude-flow is:pr "profile" OR "configuration"
repo:ruvnet/claude-flow is:pr "selective" OR "filter" OR "whitelist"
forks:ruvnet/claude-flow "profile" OR "optimization"
```

**GitHub Code Search (claude-flow ecosystem)**:
```
repo:ruvnet/claude-flow language:TypeScript "enabledMcpjsonServers"
repo:ruvnet/claude-flow language:TypeScript "loadTools" OR "registerTools"
repo:ruvnet/claude-flow path:src "profile"
language:TypeScript "claude-flow" "profile" "switch"
language:bash "claude-flow" ".claude/settings.json"
```

**CLI Tool Search**:
```
"claude-flow" "cli" "profile"
"claude-flow profile" "use" OR "switch"
".claude/settings.json" "management" "tool"
npm "claude-flow" "config" OR "profile"
```

**Web Search (claude-flow specific)**:
```
"claude-flow" "context optimization"
"claude-flow" "enabledMcpjsonServers" "configuration"
"claude-flow" "profile system"
"claude-flow v2.5" "context" "issue"
"claude-flow" "too many tools"
```

**Fork Analysis**:
```
# Find forks with enhancements:
forks:ruvnet/claude-flow stars:>0
forks:ruvnet/claude-flow "profile"
forks:ruvnet/claude-flow "optimization"
forks:ruvnet/claude-flow pushed:>2025-01-01
```

---

## 🎯 Specific Questions to Answer

### Configuration Questions
1. Does Claude Code SDK support tool whitelisting?
2. Can MCP servers conditionally register tools?
3. Is there runtime tool loading/unloading?
4. Are there environment variables for MCP control?
5. Can settings.json use arrays/conditions?

### Implementation Questions
1. Where in claude-flow code to add profile logic?
2. How to filter tools before registration?
3. Can we extend enabledMcpjsonServers schema?
4. Is there a hook for tool registration?
5. How to maintain backward compatibility?

### Community Questions
1. Has anyone else implemented this?
2. What were the challenges they faced?
3. Did solutions work well in practice?
4. Are there gotchas or edge cases?
5. Would maintainers accept a PR?

---

## 📝 Research Agent Instructions

### Methodology

1. **Systematic Search**: Use all specified search queries
2. **Document Sources**: Provide links and citations
3. **Verify Claims**: Cross-reference multiple sources
4. **Test Examples**: Validate code snippets if possible
5. **Assess Quality**: Rate solutions by completeness

### Priorities

**High Priority**:
- Existing working implementations
- Official documentation on selective loading
- Maintainer responses to similar requests
- Code examples ready to use

**Medium Priority**:
- Community discussions and workarounds
- Alternative approaches and patterns
- Performance benchmarks and impact
- Related PRs and feature requests

**Low Priority**:
- Theoretical solutions without code
- Tangential optimization techniques
- Unrelated MCP server projects
- General context optimization tips

---

## 🎯 Final Outputs Needed

### 1. Research Report (Markdown)
Complete analysis with all findings

### 2. Solutions Catalog (Table)
Comparison of all discovered approaches

### 3. Implementation Guide (Step-by-step)
How to implement recommended solution

### 4. Code Package (Ready to use)
- Profile configurations
- Tool filtering logic
- Configuration examples
- Documentation

### 5. Contribution Plan (If applicable)
Strategy for upstream contribution

---

## ⚡ Timeline

**Research Phase**: 2-4 hours
**Analysis Phase**: 1-2 hours
**Documentation Phase**: 1-2 hours
**Total**: 4-8 hours

---

## 🎯 Success Metrics

The research is complete when we can:

1. ✅ Make informed decision on implementation approach
2. ✅ Have working code/configuration ready to use
3. ✅ Understand risks and edge cases
4. ✅ Know if upstream contribution is viable
5. ✅ Estimate effort and impact accurately

---

## 📋 Appendix: Our Investigation Files

**Reference these for context**:
- `vladks-drafts/questions/07-mcp-context-mystery/README.md`
- `vladks-drafts/questions/07-mcp-context-mystery/THE-REAL-TRUTH.md`
- `vladks-drafts/questions/07-mcp-context-mystery/CRITICAL-FINDINGS.md`
- `vladks-drafts/questions/07-mcp-context-mystery/HOW-MCP-TOOLS-WORK.md`
- `vladks-drafts/questions/07-mcp-context-mystery/RECOMMENDATIONS.md`
- `vladks-drafts/questions/07-mcp-context-mystery/findings.md`

**Key insights to build on**:
- MCP servers run as stdio processes
- Tool schemas consume context, execution doesn't
- Only 20-40 of 216 tools actually used
- Auto-discovery from multiple sources
- Profile system seems optimal solution

---

**Research Brief Prepared By**: Investigation 07 Team
**Date**: 2025-10-08
**Status**: Ready for Research Agent
**Priority**: High - Context optimization impacts all users

---

**Special Instructions for Research Agent**:
- Focus on practical, implementable solutions
- Prioritize working code over theoretical discussion
- Verify compatibility with claude-flow v2.5.0-alpha.131
- Look for patterns we can adapt, not just copy
- Consider both immediate fixes and long-term architecture
- Flag any security or compatibility concerns
- Note if solutions require upstream changes vs local implementation

**END OF RESEARCH BRIEF**
