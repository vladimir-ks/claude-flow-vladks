# Event System Investigation

**Part of**: Investigation 08 - 24/7 Automation
**Status**: 🟡 In Progress
**Priority**: Critical (Foundation)

---

## 🎯 Objective

Understand and document ALL events, hooks, and triggers in claude-flow that we can use to detect:
- Task start/completion
- Quota exceeded / rate limits
- Errors and failure states
- Progress updates
- System state changes

**Why Critical**: This is the foundation for the orchestrator knowing what's happening.

---

## 🔍 Key Questions

1. **Hook System**:
   - What hooks are available? (PreToolUse, PostToolUse, SessionStart, etc.)
   - When exactly does each hook fire?
   - What data is available in each hook?
   - How can we add custom hooks?

2. **Quota Detection**:
   - What error messages indicate quota exceeded?
   - How do we extract the "resume at" timestamp?
   - Are there different quota types (rolling 5-hour, daily, monthly)?
   - Can we detect quota warnings before hitting the limit?

3. **Completion Signals**:
   - How do we know a swarm/hive task completed?
   - What exit codes or output patterns indicate success?
   - What indicates partial completion vs full completion?

4. **Error Classification**:
   - What types of errors can occur?
   - Which errors are retryable vs fatal?
   - How do we distinguish transient vs permanent errors?

---

## 📋 Research Tasks

- [ ] Read `src/hooks/index.ts` - Hook implementation
- [ ] Read `src/hooks/hook-matchers.ts` - Hook matching logic
- [ ] Read `.claude/settings.json` - Current hook configurations
- [ ] Search codebase for all error messages
- [ ] Create regex patterns for each detectable event
- [ ] Build test scripts to capture real events
- [ ] Run test swarms and analyze captured events
- [ ] Document all findings

---

## 📄 Deliverables

1. **hook-event-catalog.md** - Complete catalog of all hooks
2. **quota-error-patterns.md** - All quota/rate limit patterns with regex
3. **completion-signals.md** - How to detect task completion
4. **error-classification.md** - Taxonomy of all error types
5. **test-scripts/** - 4 executable scripts for event capture

---

## 🧪 Test Scripts

### 1. event-logger.sh
Universal hook that logs ALL events to JSONL file for analysis.

**Usage**: Add to `.claude/settings.json` as PostToolUse hook

**Output**: `~/.orchestrator-events.jsonl`

### 2. quota-detector-test.sh
Test quota detection patterns against sample error messages.

**Usage**: `./quota-detector-test.sh < sample-errors.txt`

**Validates**: Regex patterns correctly detect quota errors

### 3. completion-detector-test.sh
Test task completion detection logic.

**Usage**: Run alongside real swarm, detect when it completes

**Validates**: We can reliably detect task end

### 4. error-interceptor.sh
Capture and classify errors during swarm execution.

**Usage**: Add as PostToolUse hook for error capturing

**Output**: `~/.orchestrator-errors.jsonl` with classifications

---

## 🔗 Dependencies

**Depends On**:
- 01-understanding (existing knowledge of swarm/hive mechanics)

**Enables**:
- 03-webhook-integration (what events to send)
- 04-status-scanning (what to scan for)
- 08-architecture (how to integrate hooks)

---

## ✅ Success Criteria

- [ ] All hooks documented with examples
- [ ] 100% of quota error patterns captured
- [ ] Reliable task completion detection
- [ ] Error taxonomy covers all observed errors
- [ ] Test scripts work with real swarms
- [ ] Can capture events in production scenarios

---

## 📊 Progress

**Started**: 2025-10-08
**Target Completion**: Week 1 (by 2025-10-15)
**Status**: Creating test scripts and researching hooks

---

## 📝 Notes

- Focus on observable events (what we can detect externally)
- Don't modify upstream code, only understand it
- Test scripts should be production-ready (we'll use them)
- Document edge cases and limitations
