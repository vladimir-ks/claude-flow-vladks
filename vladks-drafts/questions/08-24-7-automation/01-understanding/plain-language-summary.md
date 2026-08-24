# Plain Language Summary: How Swarm & Hive Work

This document explains claude-flow's swarm and hive systems in simple, non-technical terms.

---

## 🤔 What is a "Swarm"?

Think of a swarm like a **team of workers** where each worker has a specialized job:

- **Researcher**: Finds information and best practices
- **Coder**: Writes the actual code
- **Tester**: Makes sure everything works correctly
- **Reviewer**: Checks code quality

Instead of one person (or one AI) doing everything, the swarm **coordinates multiple AI assistants** to work together on different parts of your task.

---

## 🏛️ What is a "Hive"?

A hive is like a swarm with a **boss** (called the Queen):

```
Queen Genesis (The Boss)
  │
  ├── Architect Team (Designers)
  ├── Worker Team (Builders)
  ├── Scout Team (Researchers)
  └── Guardian Team (Quality Control)
```

The Queen:
- Analyzes your goal
- Breaks it into smaller tasks
- Assigns tasks to specialized workers
- Makes sure everyone works together

---

## 💡 Simple Example

**You ask**: "Build a REST API"

**Without Swarm** (Traditional):
1. One AI does everything sequentially
2. Takes longer
3. No specialization

**With Swarm**:
1. **Researcher** finds API best practices (parallel)
2. **Architect** designs the structure (parallel)
3. **Backend Coder** builds server code (after design)
4. **Frontend Coder** builds client code (after design)
5. **Tester** writes and runs tests (after code)
6. **Documenter** creates API docs (after testing)

Everything happens **faster** and with **better quality** because each agent specializes!

---

## 🔑 Key Concepts

### 1. What Happens When You Run a Swarm

```
You type: npx claude-flow swarm "build REST API"
           ↓
Step 1: JavaScript code analyzes your request
           ↓
Step 2: Opens Claude Code CLI (like opening a new chat)
           ↓
Step 3: Sends instructions to Claude Code
           ↓
Step 4: Claude Code spawns multiple agents (like starting multiple chats)
           ↓
Step 5: Agents work together, sharing information
           ↓
Step 6: Results are collected and presented to you
```

**Important**: Each agent uses **your Claude Code subscription**, not a separate API!

---

### 2. How Agents Communicate

Agents don't talk directly to each other. Instead, they use **shared memory** (like a bulletin board):

```
Agent 1 (Researcher):
  "I found that Express.js is best for REST APIs"
  → Posts to shared memory

Agent 2 (Coder):
  → Reads from shared memory
  "Oh, I'll use Express.js then!"
  → Writes code
  → Posts code location to shared memory

Agent 3 (Tester):
  → Reads from shared memory
  → Sees code location
  → Writes and runs tests
```

---

### 3. The Queen's Role (Hive Only)

The Queen is **not an AI** - it's a JavaScript program that makes decisions using rules:

**Queen's Analysis** (Pattern Matching):
```javascript
If objective contains "API" → Need Backend Coder
If objective contains "UI" → Need Frontend Coder
If objective contains "database" → Need Database Architect
If objective contains "security" → Need Security Expert
```

**Queen's Strategy Selection**:
```javascript
If > 3 components → Use "Divide and Conquer"
If keyword "parallel" → Use "Parallel Execution"
If keyword "iterative" → Use "Sequential Refinement"
```

The Queen **doesn't think** - it follows smart rules written by programmers!

---

## 🎯 What You're Actually Paying For

### ✅ Uses Your Claude Code CLI Subscription

1. **Each agent conversation** - Every agent is a Claude Code session
2. **Agent intelligence** - Agents thinking and creating
3. **File operations** - Agents reading/writing files
4. **Coordination messages** - Agents communicating via Claude Code

### ❌ Doesn't Use Additional API Costs

1. **Swarm coordinator** - Pure JavaScript logic
2. **Queen analysis** - Pattern matching rules
3. **Memory storage** - SQLite database on your computer
4. **MCP tools** - Just metadata tracking
5. **Task decomposition** - JavaScript algorithms

---

## 📊 Real Example Walkthrough

### Command
```bash
npx claude-flow swarm "Create a user authentication system"
```

### What Happens

**Step 1: Analysis** (JavaScript - FREE)
```
✓ Detected components: backend, database, security
✓ Complexity: High
✓ Strategy: Divide and Conquer
✓ Agents needed: 5
```

**Step 2: Spawn Claude Code** (Uses CLI)
```
✓ Opening Claude Code CLI session...
✓ Sending comprehensive instructions...
```

**Step 3: Agents Start Working** (Each uses CLI)
```
🔍 Researcher: Analyzing auth best practices...
    └─ Reading: OAuth 2.0 specs, JWT standards
    └─ Posting: "Recommend JWT + bcrypt"

🏗️ Architect: Designing system...
    └─ Reading: Researcher findings
    └─ Creating: Database schema, API design
    └─ Posting: Design documents

💻 Backend Coder: Building server...
    └─ Reading: Architecture design
    └─ Creating: user.model.js, auth.controller.js
    └─ Posting: Code locations

🧪 Tester: Writing tests...
    └─ Reading: Backend code
    └─ Creating: auth.test.js
    └─ Running: npm test
    └─ Posting: Test results
```

**Step 4: Completion** (JavaScript - FREE)
```
✓ Aggregating results...
✓ Generating summary report...
✓ Done! 4 agents completed in 8 minutes
```

### Cost Breakdown
- **Swarm orchestration**: $0 (JavaScript)
- **Agent 1 (Researcher)**: Uses CLI subscription
- **Agent 2 (Architect)**: Uses CLI subscription
- **Agent 3 (Coder)**: Uses CLI subscription
- **Agent 4 (Tester)**: Uses CLI subscription
- **Memory & coordination**: $0 (Local storage)

**Total**: Just your normal Claude Code CLI usage!

---

## 🤷 Common Misconceptions

### ❌ "Swarm makes API calls"
**Reality**: Swarm spawns Claude Code CLI sessions. It's like opening multiple Claude Code windows yourself, but automated.

### ❌ "I need an Anthropic API key"
**Reality**: You only need Claude Code CLI installed. Your subscription covers everything.

### ❌ "MCP server is calling Claude API"
**Reality**: MCP server is just a database + coordination layer. No AI calls.

### ❌ "Queen is an AI agent"
**Reality**: Queen is JavaScript code using if/else statements and pattern matching.

### ❌ "This will cost extra"
**Reality**: Costs the same as using Claude Code yourself, just automated and parallel.

---

## 🎓 Mental Model

**Think of it like this**:

**Without Swarm**:
```
You: "Build an API"
  ↓
Claude Code: Does everything step by step
  ↓
Result: One person's work, sequential
```

**With Swarm**:
```
You: "Build an API"
  ↓
Swarm Coordinator: Opens 5 Claude Code sessions
  ↓
Session 1 (Researcher): Finds best practices
Session 2 (Architect): Designs structure
Session 3 (Coder): Writes code
Session 4 (Tester): Tests everything
Session 5 (Documenter): Creates docs
  ↓
Result: Team effort, parallel work, better quality
```

**The magic**: Swarm **automates** what you would do manually by opening multiple Claude Code chats and coordinating their work yourself.

---

## 🚦 When to Use What

### Use Regular Claude Code When:
- Simple, quick tasks
- Single-file changes
- Straightforward questions
- Learning and experimenting

### Use Swarm When:
- Building complete features
- Multiple files need coordination
- Want parallel execution
- Need specialized expertise (research + code + tests)

### Use Hive When:
- Complex, multi-phase projects
- Strategic planning needed
- Many agents required (8+)
- Consensus-based decisions important

---

## 💭 FAQ

**Q: Do I need to understand programming to use swarm?**
A: No! Just describe what you want in plain English. The swarm figures out the technical details.

**Q: How many agents can I spawn?**
A: Default is 5-8, but you can configure up to your system limits. More agents = more parallel work but more resource usage.

**Q: Can agents make mistakes?**
A: Yes, just like human team members. That's why swarms include reviewer and tester agents to catch issues.

**Q: What if an agent gets stuck?**
A: The coordinator monitors progress and can reassign tasks or spawn replacement agents.

**Q: Is my code sent to external servers?**
A: Claude Code operates normally - follows its usual privacy and security model. Coordination happens locally.

**Q: Can I watch agents work in real-time?**
A: Yes! Use `--monitor` flag to see live progress updates.

---

## 🎯 The Bottom Line

**Swarm/Hive = Automated Team Coordination Using Your Claude Code Subscription**

It's like having a project manager (the coordinator/queen) who:
- Breaks your goal into tasks
- Assigns tasks to specialists
- Makes them work together efficiently
- Collects and presents results

All using the Claude Code CLI you already pay for!

---

**Next**: For technical details, see [architecture-overview.md](./architecture-overview.md)
