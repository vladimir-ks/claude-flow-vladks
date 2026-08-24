# Investigation 08: 24/7 Automation System for claude-flow

**Status**: 🟢 In Progress - Setup Complete
**Created**: 2025-10-08
**Priority**: Critical (Production System)
**Timeline**: 4 weeks (Oct 8 - Nov 5, 2025)

---

## 🎯 Mission Statement

**Create complete context and specifications for integrating a production-grade 24/7 automation system into claude-flow as a fork extension, with minimal upstream modifications and zero maintenance burden.**

---

## 📋 Quick Navigation

### Core Documents
- **[INVESTIGATION_PLAN.md](./INVESTIGATION_PLAN.md)** - Complete research roadmap (4-week timeline)
- **[01-understanding/](./01-understanding/)** - Foundation knowledge (COMPLETE)
  - [automation-research-results.md](./01-understanding/automation-research-results.md) - Key research findings
  - [requirements-24-7-system.md](./01-understanding/requirements-24-7-system.md) - Complete requirements
  - [overnight-automation.md](./01-understanding/overnight-automation.md) - Prototype implementation

### Active Research (Week 1-4)
- **[02-event-system/](./02-event-system/)** - Hook & event detection (Week 1)
- **[03-webhook-integration/](./03-webhook-integration/)** - Bidirectional webhooks (Week 2)
- **[04-status-scanning/](./04-status-scanning/)** - Monitoring & health (Week 3)
- **[05-configuration/](./05-configuration/)** - Config system (Week 3)
- **[06-recurring-tasks/](./06-recurring-tasks/)** - Recurring scheduler (Week 4)
- **[07-upstream-research/](./07-upstream-research/)** - Competitive analysis (Week 2)
  - [RESEARCH_BRIEF.md](./07-upstream-research/RESEARCH_BRIEF.md) - Brief for research agent

### Final Design (Week 4)
- **[08-architecture/](./08-architecture/)** - Complete system architecture
- **[09-implementation-plan/](./09-implementation-plan/)** - Phased implementation roadmap

---

## 🎯 What We're Building

### The Problem
Claude-flow provides powerful primitives (swarm/hive, hooks, MCP tools) but lacks:
- Persistent task queue for overnight execution
- Automatic quota detection and resumption
- Intelligent scheduling and prioritization
- Status monitoring and health checks
- Webhook integration for external control
- Recurring task automation

### The Solution
Build a **lightweight external orchestration layer** that:
- Uses hooks to detect events (quota, completion, errors)
- Uses MCP tools to control swarms (pause/resume)
- Manages task queue in SQLite
- Runs 24/7 processing queued tasks
- Handles quota intelligently (pause/resume after 5h)
- Provides webhook API for external control
- Supports recurring tasks (cron-like)

### The Approach
**Extend, Don't Fork**:
- ONLY modify `.claude/settings.json` (add 3 hooks)
- Build everything in `vladks/features/24-7-automation/`
- Use hooks + MCP tools for integration
- Zero upstream source modifications
- Can upgrade claude-flow independently

---

## 📊 Investigation Structure

```
08-24-7-automation/
│
├── README.md (this file)                      # Master overview & navigation
├── INVESTIGATION_PLAN.md                      # Complete research roadmap
│
├── 01-understanding/                          # ✅ COMPLETE - Foundation
│   ├── architecture-overview.md               # How swarms work
│   ├── api-vs-cli.md                         # API vs CLI usage
│   ├── operational-guide.md                  # Runtime behavior
│   ├── swarm-vs-hive.md                      # When to use what
│   ├── automation-research-results.md         # Research findings
│   ├── requirements-24-7-system.md           # Complete requirements
│   ├── overnight-automation.md               # Prototype example
│   └── research-brief-automation-tools.md    # Initial research brief
│
├── 02-event-system/                           # 🟡 Week 1 - Event Detection
│   ├── README.md                             # Investigation overview
│   ├── hook-event-catalog.md                 # All hooks documented
│   ├── quota-error-patterns.md               # Quota detection patterns
│   ├── completion-signals.md                 # Task completion detection
│   ├── error-classification.md               # Error taxonomy
│   └── test-scripts/                         # ✅ Created
│       ├── event-logger.sh                   # Universal event logger
│       ├── quota-detector-test.sh            # Test quota patterns
│       ├── completion-detector-test.sh       # Test completion detection
│       └── error-interceptor.sh              # Error classifier
│
├── 03-webhook-integration/                    # 🔴 Week 2 - Webhooks
│   ├── README.md                             # Investigation overview
│   ├── webhook-architecture.md               # System design
│   ├── notification-types.md                 # All notification payloads
│   ├── webhook-api-spec.md                   # OpenAPI specification
│   ├── control-commands.md                   # Commands webhook can send
│   ├── security-model.md                     # Auth & encryption
│   ├── external-ai-integration.md            # External AI patterns
│   └── examples/                             # Example payloads
│
├── 04-status-scanning/                        # 🔴 Week 3 - Monitoring
│   ├── README.md                             # Investigation overview
│   ├── status-sources.md                     # All status info sources
│   ├── scan-agent-design.md                  # Watcher agent spec
│   ├── health-check-design.md                # Health monitoring
│   ├── alert-rules.md                        # Alert vs wait logic
│   └── dashboard-design.md                   # Real-time dashboard
│
├── 05-configuration/                          # 🔴 Week 3 - Config
│   ├── README.md                             # Investigation overview
│   ├── config-schema.md                      # Complete TypeScript schema
│   ├── config-hierarchy.md                   # Precedence rules
│   ├── runtime-updates.md                    # Hot-reload design
│   ├── validation-rules.md                   # Validation constraints
│   ├── migration-strategy.md                 # Version upgrades
│   └── examples/                             # Config examples
│       ├── minimal-config.json
│       ├── development-config.json
│       ├── production-config.json
│       └── profiles/
│
├── 06-recurring-tasks/                        # 🔴 Week 4 - Scheduler
│   ├── README.md                             # Investigation overview
│   ├── recurring-architecture.md             # Scheduler design
│   ├── cron-integration.md                   # Cron support
│   ├── template-system.md                    # Task templates
│   ├── use-cases.md                          # Common patterns
│   └── examples/                             # Recurring examples
│       ├── social-media-bot.json
│       ├── news-researcher.json
│       ├── code-maintenance.json
│       └── report-generator.json
│
├── 07-upstream-research/                      # 🔴 Week 2 - Research
│   ├── README.md                             # Investigation overview
│   ├── RESEARCH_BRIEF.md                     # ✅ For research agent
│   ├── competitive-analysis.md               # Other tools
│   ├── issue-analysis.md                     # GitHub issues
│   ├── feature-requests.md                   # User requests
│   ├── pain-points.md                        # User frustrations
│   └── innovation-opportunities.md           # What we can do better
│
├── 08-architecture/                           # 🔴 Week 4 - Design
│   ├── README.md                             # Investigation overview
│   ├── system-architecture.md                # Complete design
│   ├── component-design.md                   # Individual components
│   ├── integration-points.md                 # Hooks + MCP integration
│   ├── data-architecture.md                  # Database schemas
│   ├── api-design.md                         # CLI + REST API
│   └── deployment-strategy.md                # Installation/upgrade
│
├── 09-implementation-plan/                    # 🔴 Week 4 - Roadmap
│   ├── README.md                             # Investigation overview
│   ├── phase-1-queue.md                      # Task queue
│   ├── phase-2-quota.md                      # Quota management
│   ├── phase-3-orchestration.md              # Main loop
│   ├── phase-4-webhooks.md                   # Webhook integration
│   ├── phase-5-monitoring.md                 # Watcher agent
│   ├── phase-6-recurring.md                  # Recurring tasks
│   ├── testing-strategy.md                   # Testing plan
│   └── rollout-plan.md                       # Deployment
│
└── FINAL_SPECIFICATION.md                     # 🎯 Complete specification
```

---

## 📅 Timeline & Milestones

### Week 1: Foundation (Oct 8-15)
**Focus**: Event detection and test scripts

- [x] Investigation structure created
- [x] Research brief created
- [x] Test scripts created (4 scripts)
- [ ] Hooks system documented
- [ ] MCP tools documented
- [ ] All error patterns identified
- [ ] Test scripts validated with real swarms

**Milestone**: Can detect and capture all critical events

---

### Week 2: Integration Design (Oct 15-22)
**Focus**: Webhooks and competitive research

- [ ] Webhook API specification complete
- [ ] Security model designed
- [ ] External AI integration patterns documented
- [ ] Research agent completes competitive analysis
- [ ] GitHub issues categorized
- [ ] Feature requests prioritized

**Milestone**: Complete webhook API design + competitive analysis

---

### Week 3: Advanced Features (Oct 22-29)
**Focus**: Monitoring and configuration

- [ ] Watcher agent specification complete
- [ ] Health check algorithm designed
- [ ] Dashboard design complete
- [ ] Configuration schema finalized
- [ ] Validation rules complete
- [ ] Example configs created

**Milestone**: Complete monitoring and config system design

---

### Week 4: Synthesis (Oct 29-Nov 5)
**Focus**: Final architecture and implementation plan

- [ ] Recurring task system designed
- [ ] Complete system architecture documented
- [ ] All components specified
- [ ] Integration strategy finalized
- [ ] Implementation roadmap complete
- [ ] Testing strategy defined
- [ ] FINAL_SPECIFICATION.md complete

**Milestone**: Ready for implementation

---

## 🎯 Success Criteria

### Investigation Complete When:
- [ ] All 9 sub-investigations complete
- [ ] All deliverables created
- [ ] Test scripts validated with real swarms
- [ ] Architecture validated against requirements
- [ ] Implementation plan is detailed and actionable
- [ ] FINAL_SPECIFICATION.md synthesizes everything

### Quality Criteria:
- [ ] No gaps in event detection
- [ ] Webhook API is complete and secure
- [ ] Architecture minimizes upstream modifications
- [ ] Configuration system is comprehensive
- [ ] Implementation plan is realistic
- [ ] Documentation is clear and detailed

### Validation Criteria:
- [ ] Addresses all requirements from requirements-24-7-system.md
- [ ] Aligns with upstream philosophy (extend, don't fork)
- [ ] Maintainable (low overhead, clean design)
- [ ] Scalable (handles 50+ tasks overnight)
- [ ] Production-ready (error handling, monitoring, recovery)

---

## 🔑 Key Insights from Research

### From automation-research-results.md

1. **Platform Philosophy**: Claude-flow provides primitives, not solutions
   - Issue #133 rejected built-in auto-resume feature
   - BUT added SDK primitives (pause/resume) for external implementation
   - This validates our "Extend" strategy

2. **SDK Migration**: Platform migrated to Claude Agent SDK
   - Replaced 15,000+ lines of custom code
   - More stable foundation
   - Reliable retries, checkpointing, session persistence
   - Perfect timing for building on top

3. **Integration Points**:
   - Hooks system is primary customization vector
   - MCP tools provide control (pause/resume, status, memory)
   - SQLite memory.db for state persistence
   - Background execution limited (10-min timeout)

4. **Recommended Approach**: Path A - Extend
   - External orchestrator in vladks/
   - Hooks for event detection
   - MCP tools for control
   - Zero upstream modifications (except hooks in settings.json)
   - Low maintenance burden

---

## 🛠️ Implementation Preview

### What Gets Built (in vladks/features/24-7-automation/)

```
vladks/features/24-7-automation/
├── orchestrator/
│   ├── task-queue.ts          # SQLite-based queue
│   ├── quota-manager.ts        # Quota detection/handling
│   ├── state-manager.ts        # Checkpointing
│   ├── scheduler.ts            # Task scheduling
│   └── orchestrator.ts         # Main loop
├── hooks/
│   ├── quota-detector.sh       # PostToolUse hook
│   ├── state-checkpoint.sh     # SessionEnd hook
│   └── task-monitor.sh         # Progress tracking
├── watcher/
│   ├── watcher-agent.ts        # Auto-launching scanner
│   └── health-check.ts         # Health monitoring
├── webhook/
│   ├── webhook-server.ts       # Webhook endpoint
│   └── command-executor.ts     # Execute commands
├── cli/
│   ├── queue-commands.ts       # ccs queue add/list/remove
│   ├── status-commands.ts      # ccs status/logs
│   └── config-commands.ts      # ccs config get/set
├── config/
│   └── schema.json             # Config schema
└── README.md                   # Usage documentation
```

### Upstream Modifications (MINIMAL)

**ONLY**: `.claude/settings.json`

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash(npx claude-flow swarm|hive)",
        "hooks": [{
          "command": "~/vladks/features/24-7-automation/hooks/quota-detector.sh"
        }]
      }
    ],
    "Stop": [
      {
        "hooks": [{
          "command": "~/vladks/features/24-7-automation/hooks/state-checkpoint.sh"
        }]
      }
    ]
  }
}
```

**That's it!** No source code changes.

---

## 📚 Key Documents to Read

### Start Here (Foundation)
1. [automation-research-results.md](./01-understanding/automation-research-results.md) - Why this approach works
2. [requirements-24-7-system.md](./01-understanding/requirements-24-7-system.md) - What we're building
3. [INVESTIGATION_PLAN.md](./INVESTIGATION_PLAN.md) - How we'll research it

### For Developers
1. [overnight-automation.md](./01-understanding/overnight-automation.md) - Prototype example
2. [02-event-system/test-scripts/](./02-event-system/test-scripts/) - Test scripts to validate
3. [RESEARCH_BRIEF.md](./07-upstream-research/RESEARCH_BRIEF.md) - Research methodology

### For Architects
1. [08-architecture/](./08-architecture/) - System design (Week 4)
2. [09-implementation-plan/](./09-implementation-plan/) - Implementation phases (Week 4)
3. [FINAL_SPECIFICATION.md](./FINAL_SPECIFICATION.md) - Complete spec (Week 4)

---

## 🚀 Getting Started

### For Researchers
```bash
# Week 1: Start with event system
cd 02-event-system/
cat README.md

# Test the test scripts
./test-scripts/quota-detector-test.sh

# Week 2: Launch research agent
cd ../07-upstream-research/
cat RESEARCH_BRIEF.md
# Launch research agent with this brief
```

### For Implementers (After Week 4)
```bash
# Read the complete specification
cat FINAL_SPECIFICATION.md

# Follow the implementation plan
cd 09-implementation-plan/
cat phase-1-queue.md

# Start with Phase 1
# (Detailed steps will be in implementation plan)
```

---

## ⚠️ Important Notes

### Design Principles
1. **Extend, Don't Modify**: Minimal changes to upstream
2. **Hooks + MCP**: Primary integration mechanism
3. **External Orchestration**: Built as separate layer
4. **Zero Maintenance**: Upstream updates don't break us
5. **Production-Grade**: Error handling, monitoring, recovery

### Risks & Mitigations
| Risk | Mitigation |
|------|------------|
| Incomplete event detection | Test scripts with real swarms, iterate |
| Upstream changes break hooks | Minimal modifications, document all integration |
| Quota detection unreliable | Extensive testing, multiple patterns |
| Timeline slippage | Prioritize critical path, parallel work |

---

## 📞 Related Investigations

- **Investigation 01**: Local build installation (how to test changes)
- **Investigation 05**: MCP server analysis (MCP tools knowledge)
- **Investigation 06**: Enhanced statusline (integration point)
- **Investigation 07**: MCP context mystery (profile system for optimization)

---

## 📊 Current Status

**Progress**: 15% (Structure complete, Week 1 research started)

**Completed**:
- [x] Investigation structure created
- [x] All sub-investigation READMEs created
- [x] INVESTIGATION_PLAN.md created
- [x] RESEARCH_BRIEF.md created
- [x] Test scripts created (4 scripts)
- [x] Hooks system research started

**In Progress**:
- [ ] Hooks system documentation
- [ ] MCP tools documentation
- [ ] Error pattern identification

**Next Up**:
- [ ] Validate test scripts with real swarms
- [ ] Complete Week 1 deliverables
- [ ] Launch research agent with brief
- [ ] Begin webhook design

---

## 🎯 Final Deliverable Preview

**FINAL_SPECIFICATION.md** will include:

1. **Executive Summary**
   - System overview
   - Key features
   - Benefits

2. **Architecture**
   - System components
   - Component interactions
   - Integration points (hooks + MCP)
   - Data flow

3. **Component Specifications**
   - Task queue manager
   - Quota manager
   - State manager
   - Watcher agent
   - Webhook service
   - CLI interface

4. **Integration Strategy**
   - Hook configurations
   - MCP tool usage
   - Upstream modifications (minimal)

5. **Data Architecture**
   - SQLite schemas
   - File structures
   - State management

6. **API Specifications**
   - CLI commands (ccs queue, ccs status, etc.)
   - Webhook API (OpenAPI spec)
   - Configuration schema

7. **Implementation Roadmap**
   - Phase 1: Task Queue (Week 1)
   - Phase 2: Quota Management (Week 1-2)
   - Phase 3: Orchestration (Week 2)
   - Phase 4: Webhooks (Week 2-3)
   - Phase 5: Monitoring (Week 3)
   - Phase 6: Recurring Tasks (Week 3-4)

8. **Testing Strategy**
   - Unit tests
   - Integration tests
   - End-to-end tests
   - Performance tests

9. **Deployment Strategy**
   - Installation process
   - Configuration setup
   - Migration from manual workflows

10. **Appendices**
    - All research findings
    - Competitive analysis
    - GitHub issues analysis
    - Best practices catalog

---

**This investigation provides complete context for achieving the goal: integrate 24/7 automation into claude-flow as a maintainable fork extension with zero maintenance burden.**

---

**Last Updated**: 2025-10-08
**Next Review**: End of Week 1 (2025-10-15)
