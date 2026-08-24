# Key Questions to Answer

## 🎯 Primary Mystery

**Q1: Why does `/context` report 132.9k tokens (66.5%) for MCP tools, yet the tool works perfectly?**

Possible explanations:
- [ ] Reporting shows "available" tools, not "loaded" tools
- [ ] Tools are lazy-loaded only when needed
- [ ] Context accounting is different from actual usage
- [ ] Tool definitions are compressed/cached
- [ ] Autocompact removes unused tool definitions
- [ ] The 200k limit applies differently to tools vs. messages

---

## 🔌 MCP Server Loading

**Q2: How are 5 MCP servers loading when only 2 are enabled?**

Settings say:
```json
"enabledMcpjsonServers": ["claude-flow", "ruv-swarm"]
```

But loading:
- ✅ claude-flow (enabled)
- ✅ ruv-swarm (enabled)
- ❓ flow-nexus (NOT enabled)
- ❓ ide (NOT enabled)
- ❓ agentic-payments (NOT enabled)

Sub-questions:
- [ ] Where is flow-nexus being loaded from?
- [ ] Where is ide being loaded from?
- [ ] Where is agentic-payments being loaded from?
- [ ] Is there auto-discovery from node_modules?
- [ ] Is there a global MCP config we're missing?
- [ ] Are these loaded by Claude Desktop vs. Claude Code?

**Q3: What's the server loading sequence?**
- [ ] When are MCP servers initialized?
- [ ] Are they loaded at startup or on-demand?
- [ ] Can we trace the loading in logs?
- [ ] What triggers server initialization?

---

## 🛠️ Tool Usage Patterns

**Q4: Which of the 216 tools are actually used?**

Categories to investigate:
- [ ] Core coordination (always needed)
- [ ] Optional features (sometimes useful)
- [ ] Experimental features (rarely used)
- [ ] Duplicate functionality (redundant)
- [ ] Cloud-only features (not needed offline)

**Q5: What's the minimum viable MCP configuration?**
- [ ] Can Claude Code work without any MCP servers?
- [ ] What features break without MCP?
- [ ] What's the smallest useful MCP setup?
- [ ] Are there dependencies between tools?

**Q6: How do MCP tools relate to Claude Code's native Task tool?**

From CLAUDE.md:
> MCP coordinates the strategy, Claude Code's Task tool executes with real agents.

- [ ] Which operations need MCP vs. native tools?
- [ ] Can agents work without MCP?
- [ ] What does "coordination" actually mean?
- [ ] Is MCP required for swarm features?

---

## 📊 Context Management

**Q7: How does Claude Code manage context with MCP tools?**
- [ ] Are all tool definitions loaded into every message?
- [ ] Does autocompact remove tool definitions?
- [ ] Are tools cached between messages?
- [ ] What's the difference between system tools vs. MCP tools?

**Q8: What happens at the 200k token limit?**
- [ ] Are MCP tools kept or removed?
- [ ] What gets compacted first?
- [ ] Can we hit the limit with normal usage?
- [ ] How does the 45k "reserved" space work?

**Q9: Is the `/context` reporting accurate?**
- [ ] How is token count calculated for tools?
- [ ] Does it count definition size or actual usage?
- [ ] Are JSON schemas included in count?
- [ ] Can we validate the reported numbers?

---

## 🔍 Source Code Questions

**Q10: Where in Claude Code is MCP implemented?**
- [ ] Find MCP server initialization code
- [ ] Locate tool enumeration logic
- [ ] Find context accounting code
- [ ] Understand autocompact mechanism

**Q11: Where in claude-flow is MCP server defined?**
- [ ] Find server definition files
- [ ] Count actual tools vs. reported tools
- [ ] Understand tool registration
- [ ] Check for auto-discovery logic

---

## 🧪 Testing Questions

**Q12: What's the real token impact of each server?**

Test matrix:
- [ ] 0 servers: baseline
- [ ] claude-flow only: +? tokens
- [ ] ruv-swarm only: +? tokens
- [ ] flow-nexus only: +? tokens
- [ ] All 5 servers: +132.9k tokens (reported)

**Q13: Does tool usage affect context?**
- [ ] Unused tools vs. used tools
- [ ] First call vs. subsequent calls
- [ ] Before compact vs. after compact

---

## 🎯 Optimization Questions

**Q14: How can we reduce MCP context without losing functionality?**

Strategies to test:
- [ ] Disable specific servers
- [ ] Create tool whitelists
- [ ] Lazy-load tools
- [ ] Profile-based loading
- [ ] Runtime server switching

**Q15: What are the use cases for each server?**
- [ ] claude-flow: ?
- [ ] ruv-swarm: ?
- [ ] flow-nexus: ?
- [ ] ide: ?
- [ ] agentic-payments: ?

---

## 📝 Documentation Questions

**Q16: What do the docs say about MCP?**
- [ ] Official Claude Code docs on MCP
- [ ] claude-flow docs on MCP integration
- [ ] Best practices for MCP configuration
- [ ] Known issues or limitations

---

## 🎯 Priority Questions (Answer First)

**Must Answer**:
1. Q2: How are 5 servers loading? (Critical for understanding)
2. Q7: How is context actually managed? (Core mystery)
3. Q4: Which tools are used? (Optimization foundation)
4. Q12: Real token impact? (Validation)

**Should Answer**:
5. Q6: MCP vs. Task tool relationship
6. Q14: How to optimize
7. Q9: Is reporting accurate

**Nice to Answer**:
8. Q15: Use cases per server
9. Q16: What docs say
10. Q11: claude-flow internals

---

**Last Updated**: 2025-10-08
