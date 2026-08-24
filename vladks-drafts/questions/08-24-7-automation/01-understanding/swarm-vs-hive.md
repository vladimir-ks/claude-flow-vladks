# Swarm vs Hive: Key Differences

This document explains the core differences between swarm and hive modes, when to use each, and how they handle specs differently.

---

## 🎯 Quick Comparison

| Aspect | Swarm | Hive |
|--------|-------|------|
| **Coordination** | Flat/distributed | Hierarchical with Queen |
| **Decision Making** | Agent autonomy | Queen-led consensus |
| **Complexity** | Simple to moderate | Complex, multi-phase |
| **Agent Count** | 3-5 agents | 5-12+ agents |
| **Strategy** | Fixed or auto-selected | Queen analyzes and adapts |
| **Best For** | Direct implementation | Strategic planning + execution |
| **Specs Handling** | Read and execute | Analyze, plan, then execute |
| **Overhead** | Low | Higher (Queen analysis) |

---

## 📊 Architectural Differences

### Swarm Architecture (Flat)

```mermaid
graph TB
    User[👤 User Command] -->|objective| Coord[🎯 Swarm Coordinator]

    Coord -->|spawns| CC[💚 Claude Code CLI]

    CC -->|Task tool| A1[🤖 Agent 1: Researcher]
    CC -->|Task tool| A2[🤖 Agent 2: Coder]
    CC -->|Task tool| A3[🤖 Agent 3: Tester]
    CC -->|Task tool| A4[🤖 Agent 4: Reviewer]

    A1 -.->|coordinate| Mem[(💾 Shared Memory)]
    A2 -.->|coordinate| Mem
    A3 -.->|coordinate| Mem
    A4 -.->|coordinate| Mem

    Mem -->|aggregates| Coord
    Coord -->|results| User

    style Coord fill:#FFE4B5,stroke:#DAA520
    style CC fill:#90EE90,stroke:#228B22,stroke-width:3px
    style A1 fill:#87CEEB,stroke:#4682B4
    style A2 fill:#87CEEB,stroke:#4682B4
    style A3 fill:#87CEEB,stroke:#4682B4
    style A4 fill:#87CEEB,stroke:#4682B4
    style Mem fill:#FFD700,stroke:#FFA500
```

**Characteristics**:
- ✅ **Peer-to-peer**: All agents are equal
- ✅ **Direct execution**: Read specs → implement immediately
- ✅ **Simpler coordination**: Shared memory only
- ✅ **Faster startup**: No planning phase
- ⚠️ **Less strategic**: No high-level planning

### Hive Architecture (Hierarchical)

```mermaid
graph TB
    User[👤 User Command] -->|objective| Queen[👑 Queen Genesis]

    Queen -->|analyzes| Analysis[📊 Objective Analysis]
    Analysis -->|complexity<br/>components<br/>strategy| Plan[📋 Execution Plan]

    Plan -->|spawns| CC[💚 Claude Code CLI]

    Queen -->|coordinates| CC

    CC -->|Task tool| Coord[🎯 Coordinator Agent]

    Coord -->|delegates| Team1[🏗️ Architect Team]
    Coord -->|delegates| Team2[🐝 Worker Team]
    Coord -->|delegates| Team3[🔍 Scout Team]
    Coord -->|delegates| Team4[🛡️ Guardian Team]

    Team1 -.->|design decisions| HiveMem[(🧠 Hive Memory)]
    Team2 -.->|implementation| HiveMem
    Team3 -.->|research findings| HiveMem
    Team4 -.->|quality reports| HiveMem

    Queen -.->|monitors| HiveMem
    Queen -->|strategic decisions| Coord

    HiveMem -->|aggregates| Queen
    Queen -->|results| User

    style Queen fill:#FFD700,stroke:#FF8C00,stroke-width:3px
    style Analysis fill:#FFE4B5,stroke:#DAA520
    style Plan fill:#FFE4B5,stroke:#DAA520
    style CC fill:#90EE90,stroke:#228B22,stroke-width:3px
    style Coord fill:#87CEEB,stroke:#4682B4,stroke-width:2px
    style Team1 fill:#B0C4DE,stroke:#4682B4
    style Team2 fill:#B0C4DE,stroke:#4682B4
    style Team3 fill:#B0C4DE,stroke:#4682B4
    style Team4 fill:#B0C4DE,stroke:#4682B4
    style HiveMem fill:#FFD700,stroke:#FFA500,stroke-width:2px
```

**Characteristics**:
- ✅ **Strategic planning**: Queen analyzes before execution
- ✅ **Team structure**: Organized by specialization
- ✅ **Adaptive**: Queen adjusts strategy during execution
- ✅ **Consensus-driven**: Teams vote on decisions
- ⚠️ **Higher overhead**: Planning phase + coordination
- ⚠️ **More complex**: More moving parts

---

## 🔄 Execution Flow Comparison

### Swarm Execution Flow

```mermaid
sequenceDiagram
    participant U as User
    participant S as Swarm Coordinator
    participant CC as Claude Code CLI
    participant A as Agents

    U->>S: "Build REST API"

    Note over S: Parse objective (instant)

    S->>CC: Spawn with prompt
    CC->>A: Spawn 5 agents in parallel

    par Agent 1: Research
        A->>A: Find best practices
    and Agent 2: Design
        A->>A: Create architecture
    and Agent 3: Code
        A->>A: Implement features
    and Agent 4: Test
        A->>A: Write tests
    and Agent 5: Document
        A->>A: Create docs
    end

    A->>S: All complete
    S->>U: Results

    Note over U,S: Total: ~15-30 min
```

**Timeline**:
- 0-5s: Parse and spawn
- 5s-20min: Parallel execution
- 20min+: Aggregation
- **Total: ~15-30 minutes** for typical task

### Hive Execution Flow

```mermaid
sequenceDiagram
    participant U as User
    participant Q as Queen Genesis
    participant CC as Claude Code CLI
    participant C as Coordinator
    participant T as Teams

    U->>Q: "Build REST API"

    Note over Q: 📊 Analysis Phase (30-60s)
    Q->>Q: Assess complexity: HIGH
    Q->>Q: Identify components: 6
    Q->>Q: Select strategy: Divide & Conquer
    Q->>Q: Estimate resources: 8 agents

    Note over Q: 📋 Planning Phase (60-120s)
    Q->>Q: Create execution plan
    Q->>Q: Define task hierarchy
    Q->>Q: Assign responsibilities

    Q->>CC: Spawn with strategic plan
    CC->>C: Spawn coordinator

    Note over C: Phase 1: Research (5 min)
    C->>T: Spawn scout team (2 agents)
    T->>T: Research & report
    T-->>C: Findings

    Note over C: Phase 2: Design (5 min)
    C->>T: Spawn architect team (2 agents)
    T->>T: Design based on research
    T-->>C: Architecture

    Note over C: Phase 3: Implementation (10 min)
    C->>T: Spawn worker team (4 agents)
    T->>T: Build in parallel
    T-->>C: Code

    Note over C: Phase 4: Quality (5 min)
    C->>T: Spawn guardian team (2 agents)
    T->>T: Test & validate
    T-->>C: Results

    C->>Q: Report completion
    Q->>Q: Verify quality
    Q->>U: Strategic summary

    Note over U,Q: Total: ~30-45 min
```

**Timeline**:
- 0-60s: **Queen analysis** (swarm skips this)
- 60-120s: **Strategic planning** (swarm skips this)
- 2-25min: **Phased execution** (swarm does parallel)
- 25-30min: **Quality verification**
- **Total: ~30-45 minutes** for same task

---

## 📝 How Each Handles Specs

### Swarm with Specs

```mermaid
flowchart TD
    Start([User provides specs]) --> Read[Agents read specs file]
    Read --> Parse[Parse requirements]
    Parse --> Parallel{Spawn agents}

    Parallel --> A1[Agent 1: Backend]
    Parallel --> A2[Agent 2: Frontend]
    Parallel --> A3[Agent 3: Database]
    Parallel --> A4[Agent 4: Tests]

    A1 --> Impl1[Implement from specs]
    A2 --> Impl2[Implement from specs]
    A3 --> Impl3[Implement from specs]
    A4 --> Impl4[Create tests from specs]

    Impl1 --> Done[All done]
    Impl2 --> Done
    Impl3 --> Done
    Impl4 --> Done

    Done --> Result([Direct implementation])

    style Start fill:#90EE90,stroke:#228B22
    style Read fill:#87CEEB,stroke:#4682B4
    style Result fill:#90EE90,stroke:#228B22
```

**Behavior**:
- 📖 **Read specs once**: Each agent reads independently
- 🚀 **Immediate implementation**: No planning phase
- ⚡ **Fast execution**: Direct translation to code
- ⚠️ **Less coordination**: May miss cross-cutting concerns

**Example**:
```bash
npx claude-flow swarm "Implement docs/API-SPEC.md"

# Agents immediately:
# - Read the spec
# - Start implementing their parts
# - Coordinate via memory if needed
```

### Hive with Specs

```mermaid
flowchart TD
    Start([User provides specs]) --> Queen[👑 Queen reads specs]

    Queen --> Analyze[📊 Strategic Analysis]
    Analyze --> Complex{Assess complexity}

    Complex --> Components[Identify components:<br/>Auth, API, DB, Frontend]
    Components --> Dependencies[Map dependencies:<br/>DB → API → Frontend]

    Dependencies --> Strategy[Select strategy:<br/>Sequential with parallelism]
    Strategy --> Plan[📋 Create execution plan]

    Plan --> Phase1[Phase 1: Foundation<br/>DB Schema + Auth]
    Phase1 --> Phase2[Phase 2: Core API<br/>Endpoints in parallel]
    Phase2 --> Phase3[Phase 3: Frontend<br/>UI components]
    Phase3 --> Phase4[Phase 4: Integration<br/>Test & validate]

    Phase4 --> Verify{Queen verifies<br/>against specs}
    Verify -->|Issues| Refine[Refinement phase]
    Refine --> Phase4
    Verify -->|Complete| Result([Strategic implementation])

    style Start fill:#90EE90,stroke:#228B22
    style Queen fill:#FFD700,stroke:#FF8C00,stroke-width:2px
    style Analyze fill:#FFE4B5,stroke:#DAA520
    style Plan fill:#FFE4B5,stroke:#DAA520
    style Verify fill:#FFD700,stroke:#FF8C00
    style Result fill:#90EE90,stroke:#228B22
```

**Behavior**:
- 📊 **Queen analyzes specs first**: Understands full picture
- 🎯 **Strategic breakdown**: Identifies phases and dependencies
- 📋 **Phased execution**: Respects logical order
- 🔄 **Adaptive**: Queen adjusts plan based on progress
- ✅ **Quality verification**: Queen validates against specs

**Example**:
```bash
npx claude-flow hive "Implement docs/API-SPEC.md"

# Queen first:
# 1. Analyzes entire spec (90s)
# 2. Identifies 4 major components
# 3. Maps dependencies
# 4. Creates 4-phase plan
# 5. Spawns teams for each phase
# 6. Monitors and adapts
# 7. Verifies completion
```

---

## 🎯 When to Use Each

### Use Swarm When:

```mermaid
flowchart LR
    Task{Your Task} --> Simple[Simple/Direct?]
    Simple -->|Yes| Swarm[✅ Use Swarm]
    Simple -->|No| Check2{Well-defined?}
    Check2 -->|Yes| Swarm
    Check2 -->|No| Hive[Use Hive]

    Task --> Speed[Need speed?]
    Speed -->|Yes| Swarm
    Speed -->|No| Check3{Complex planning?}
    Check3 -->|Yes| Hive
    Check3 -->|No| Swarm

    style Swarm fill:#90EE90,stroke:#228B22,stroke-width:2px
    style Hive fill:#FFD700,stroke:#FF8C00,stroke-width:2px
```

**✅ Swarm is best for**:

1. **Direct implementation tasks**:
   - "Build REST API from this spec"
   - "Create React component library"
   - "Write tests for existing code"

2. **Well-defined requirements**:
   - Clear, detailed specs
   - No ambiguity
   - Known architecture

3. **Speed priority**:
   - Need results fast
   - No complex dependencies
   - Parallel-friendly work

4. **Smaller scope**:
   - 3-5 components
   - Single domain
   - < 1000 LOC

5. **Fixed strategy**:
   - You know what approach to use
   - Standard patterns apply
   - No strategic decisions needed

**Example scenarios**:
```bash
# ✅ Good for swarm
npx claude-flow swarm "Implement user CRUD API from docs/user-api.md"
npx claude-flow swarm "Add authentication to existing API"
npx claude-flow swarm "Create 20 unit tests for module X"
npx claude-flow swarm "Build landing page from designs"
```

### Use Hive When:

```mermaid
flowchart LR
    Task{Your Task} --> Complex[Complex/Multi-phase?]
    Complex -->|Yes| Hive[✅ Use Hive]
    Complex -->|No| Check2{Needs strategy?}
    Check2 -->|Yes| Hive
    Check2 -->|No| Swarm[Use Swarm]

    Task --> Unclear[Requirements unclear?]
    Unclear -->|Yes| Hive
    Unclear -->|No| Check3{Multiple domains?}
    Check3 -->|Yes| Hive
    Check3 -->|No| Swarm

    style Hive fill:#FFD700,stroke:#FF8C00,stroke-width:2px
    style Swarm fill:#90EE90,stroke:#228B22,stroke-width:2px
```

**✅ Hive is best for**:

1. **Complex, multi-phase projects**:
   - "Build complete e-commerce system"
   - "Migrate monolith to microservices"
   - "Create SaaS platform"

2. **Strategic planning needed**:
   - Unclear best approach
   - Multiple valid strategies
   - Need to explore options

3. **Large scope**:
   - 8+ components
   - Multiple domains
   - > 5000 LOC

4. **Dependencies matter**:
   - Sequential phases required
   - Complex integration points
   - Order is critical

5. **Quality critical**:
   - Need consensus decisions
   - Require multiple reviews
   - High reliability needed

6. **Evolving requirements**:
   - Specs are high-level
   - Details emerge during work
   - Adaptive strategy needed

**Example scenarios**:
```bash
# ✅ Good for hive
npx claude-flow hive "Build entire social media platform"
npx claude-flow hive "Design and implement microservices architecture"
npx claude-flow hive "Create enterprise SaaS with multi-tenancy"
npx claude-flow hive "Migrate legacy system to modern stack"
```

---

## 🔍 Side-by-Side Comparison

### Same Task: "Build User Management API"

#### Swarm Approach

```bash
$ npx claude-flow swarm "Build user management API per docs/spec.md"

Timeline:
  0:00 - Parse objective
  0:05 - Spawn 5 agents
  0:10 - All agents read spec simultaneously

  0:10-15:00 (Parallel):
    • Agent 1: Backend API implementation
    • Agent 2: Database schema & migrations
    • Agent 3: Authentication logic
    • Agent 4: Unit & integration tests
    • Agent 5: API documentation

  15:00-16:00 - Aggregate results

  Total: 16 minutes

Result: Working API, tests, docs
Strengths: Fast, efficient, direct
Weaknesses: Less coordination, potential gaps
```

#### Hive Approach

```bash
$ npx claude-flow hive "Build user management API per docs/spec.md"

Timeline:
  0:00-1:00 - Queen analyzes spec
    • Complexity: Medium-high
    • Components: 5 (auth, users, profiles, admin, audit)
    • Strategy: Phased with parallel where safe
    • Quality threshold: 0.9

  1:00-2:00 - Queen creates plan
    • Phase 1: Foundation (DB + core models)
    • Phase 2: Authentication (security critical)
    • Phase 3: CRUD operations (parallel)
    • Phase 4: Advanced features (parallel)
    • Phase 5: Testing & documentation

  2:00-8:00 - Phase 1: Foundation (6 min)
    • Scout team: Research best practices
    • Architect team: Design schema & models
    • Consensus: Approve design

  8:00-13:00 - Phase 2: Authentication (5 min)
    • Worker team: Implement auth flow
    • Security review by guardians
    • Integration tests

  13:00-23:00 - Phase 3: CRUD (10 min, parallel)
    • Worker-1: User endpoints
    • Worker-2: Profile endpoints
    • Worker-3: Admin endpoints
    • All tested in parallel

  23:00-28:00 - Phase 4: Advanced (5 min)
    • Audit logging
    • Rate limiting
    • Caching

  28:00-33:00 - Phase 5: Quality (5 min)
    • Guardian team: Full test suite
    • Documentation team: API docs + guides
    • Queen: Final verification

  33:00-35:00 - Queen validates against spec

  Total: 35 minutes

Result: Production-ready API with complete docs & tests
Strengths: Strategic, thorough, high quality
Weaknesses: Slower, more overhead
```

---

## 🎓 Decision Matrix

### Quick Decision Guide

| Question | Swarm | Hive |
|----------|-------|------|
| Spec completeness? | Detailed specs | High-level specs |
| Time constraint? | Need it fast | Quality > speed |
| Complexity level? | Simple-medium | Medium-high |
| Team size needed? | 3-5 agents | 6-12 agents |
| Dependencies? | Few/parallel | Many/sequential |
| Strategic planning? | Not needed | Critical |
| Quality threshold? | Good enough | Production-grade |
| Scope understanding? | Clear | Exploratory |

### Visual Decision Tree

```mermaid
flowchart TD
    Start([Need to implement task]) --> Specs{Have detailed specs?}

    Specs -->|Yes, very detailed| Clear{Clear implementation path?}
    Specs -->|No/high-level| Strategic[Need strategic planning]
    Strategic --> Hive[👑 Use Hive]

    Clear -->|Yes, straightforward| Simple{Simple scope?}
    Clear -->|No, many options| Hive

    Simple -->|< 5 components| Fast{Speed priority?}
    Simple -->|> 5 components| Complex{Complex dependencies?}

    Complex -->|Yes| Hive
    Complex -->|No| Swarm[🐝 Use Swarm]

    Fast -->|Yes| Swarm
    Fast -->|No| Quality{Max quality needed?}

    Quality -->|Yes| Hive
    Quality -->|No| Swarm

    style Swarm fill:#90EE90,stroke:#228B22,stroke-width:3px
    style Hive fill:#FFD700,stroke:#FF8C00,stroke-width:3px
```

---

## 💡 Pro Tips

### Combining Both

**Strategy: Use hive for planning, swarm for execution**

```bash
# Step 1: Hive creates strategic plan
$ npx claude-flow hive "Analyze and plan implementation of docs/high-level-spec.md"
# Output: docs/detailed-plan.md with breakdown

# Step 2: Swarm executes each phase
$ npx claude-flow swarm "Implement Phase 1 from docs/detailed-plan.md"
$ npx claude-flow swarm "Implement Phase 2 from docs/detailed-plan.md"
$ npx claude-flow swarm "Implement Phase 3 from docs/detailed-plan.md"
```

### Spec Quality Impact

**Low-detail specs**:
- Hive advantage: +40% (can plan and explore)
- Swarm disadvantage: -30% (may miss requirements)

**High-detail specs**:
- Hive advantage: +10% (unnecessary planning)
- Swarm advantage: +50% (fast direct implementation)

### Resource Usage

**Swarm**: 5 agents × 15 min = **75 agent-minutes**
**Hive**: 8 agents × 35 min = **280 agent-minutes**

For same quality output on complex task:
- Hive uses ~3.7x more resources
- But produces better architecture
- And handles complexity better

---

## 📋 Command Reference

### Swarm Commands

```bash
# Basic swarm
npx claude-flow swarm "objective"

# With strategy
npx claude-flow swarm "task" --strategy development

# With mode
npx claude-flow swarm "task" --mode centralized

# Limit agents
npx claude-flow swarm "task" --max-agents 3
```

### Hive Commands

```bash
# Basic hive
npx claude-flow hive "objective"

# With topology
npx claude-flow hive "task" --topology hierarchical

# With consensus
npx claude-flow hive "task" --consensus quorum

# More agents
npx claude-flow hive "task" --max-agents 10
```

---

## 🎯 Summary

**Choose Swarm for**:
- ⚡ Speed and efficiency
- 📋 Clear, detailed specs
- 🎯 Direct implementation
- 💰 Lower resource usage

**Choose Hive for**:
- 🎓 Strategic planning
- 📊 Complex projects
- 🏗️ Multi-phase execution
- ✅ Maximum quality

**Rule of thumb**:
- **Swarm**: "Build this specific thing"
- **Hive**: "Figure out how to build this complex system, then build it"

Both use your Claude Code CLI subscription - just different coordination strategies!
