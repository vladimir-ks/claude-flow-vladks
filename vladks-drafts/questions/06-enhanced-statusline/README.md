# Investigation 06: Enhanced Statusline for Claude Code

**Status**: 🟢 In Progress
**Priority**: Medium (Enhancement)
**Created**: 2025-10-08
**Last Updated**: 2025-10-08

---

## Goal

Create a universal enhanced statusline for Claude Code that combines:
- Existing rich features (context tracking, cost, usage, prompt history)
- Claude Flow swarm orchestration metrics (when available)
- Make it distributable to the broader Claude Code community

---

## Problem Statement

Current situation:
- User has sophisticated statusline with context/cost/usage tracking
- Claude Flow provides swarm-specific statusline with topology/agent metrics
- Both statuslines have valuable but different information
- Need to combine best of both worlds

---

## Objectives

### Phase 1: Integration (Current)
- [x] Analyze both statuslines
- [x] Design integration approach
- [ ] Integrate Claude Flow metrics into current statusline
- [ ] Test with multiple projects
- [ ] Verify performance and graceful degradation

### Phase 2: Universal Design
- [ ] Design configuration system (which metrics to show)
- [ ] Create installation script
- [ ] Write comprehensive documentation
- [ ] Test compatibility across different setups
- [ ] Handle edge cases (missing files, permissions, etc.)

### Phase 3: Distribution
- [ ] Package for vladks/features/enhanced-statusline/
- [ ] Create demo video/screenshots
- [ ] Write blog post/tutorial
- [ ] Submit to Claude Code community
- [ ] Gather feedback and iterate

---

## Current Statusline Analysis

**Location**: `/Users/vmks/.claude/statusline.sh` (357 lines)

### Features

**Line 1: Core Info**
- 📁 Directory (abbreviated with ~)
- 🌿 Git branch (if in git repo)
- 🤖 Model name
- 🏷️ Model version
- 📟 Claude Code version
- 🎨 Output style

**Line 2: Context & Session**
- 🧠 Context remaining (%) with progress bar [==========]
- ⌛ Time until reset (Xh Xm) with progress bar
- Color-coded by remaining capacity

**Line 3: Cost & Usage**
- 💰 Cost ($X.XX) with burn rate ($X.XX/h)
- 📊 Total tokens with tokens per minute

**Line 4: Last Prompt**
- 💬 Last user message (150 chars)
- Time ago (Xs/Xm/Xh ago)
- Color-coded by recency
- Handles local commands gracefully

**Strengths**:
- ✅ Critical context window tracking (prevents surprise autocompact)
- ✅ Cost awareness (helps manage API budget)
- ✅ Session awareness (time tracking)
- ✅ Conversation continuity (last prompt)
- ✅ Sophisticated jq parsing and error handling
- ✅ ccusage integration for accurate metrics

---

## Claude Flow Statusline Analysis

**Location**: `/opt/homebrew/lib/node_modules/claude-flow/src/cli/simple-commands/init/templates/statusline-command.sh` (176 lines)

### Features

**Single Line Display**:
- 📁 Directory
- 🌿 Git branch
- 🤖 Model
- ⚡ Swarm topology (mesh/hier/ring)
- 🤖 Agent count (N configured)
- 💾 Memory usage (X%)
- ⚙ CPU load (X%)
- 🎯 Success rate (X%)
- ⏱️ Average task time
- 🔥 Success streak
- 📋 Active task count
- 🔗 Hooks active indicator

**Strengths**:
- ✅ Real-time swarm coordination visibility
- ✅ System resource monitoring (memory, CPU)
- ✅ Task success metrics
- ✅ Performance tracking (avg time, streak)
- ✅ Compact single-line display

**Weaknesses**:
- ❌ No context window tracking
- ❌ No cost/burn rate tracking
- ❌ No last prompt visibility

---

## Integration Design

### Approach: Hybrid Multi-Line Statusline

**Line 1**: Core Info (existing)
- Keep all current features

**Line 2**: Context & Session (existing)
- Keep all current features

**Line 3**: Cost & Usage (existing)
- Keep all current features

**Line 4**: Claude Flow Metrics (NEW) ⭐
- Only appears when `.claude-flow/` directory exists
- Shows swarm orchestration status
- Format: `⚡ {topology} 🤖 {agents} 💾 {mem}% ⚙ {cpu}% 🎯 {success}% 📋 {tasks} 🔥 {streak} 🔗`

**Line 5**: Last Prompt (existing, moved down)
- Keep all current features

**Conditional Logic**:
```bash
# After line3 generation, before printing
line4=""
if [ -d "$CWD/.claude-flow" ]; then
  # Parse swarm-config.json for topology and agent count
  # Parse system-metrics.json for memory/CPU
  # Parse task-metrics.json for success rate/streak/count
  # Format with color coding
  line4="⚡ mesh 🤖 6 💾 45% ⚙ 23% 🎯 92% 📋 3 🔥 8 🔗"
fi
```

---

## File Paths to Parse

When `.claude-flow/` exists:

1. **Swarm Config**: `$CWD/.claude-flow/swarm-config.json`
   - `defaultStrategy` → topology icon
   - `agentProfiles | length` → agent count

2. **System Metrics**: `$CWD/.claude-flow/metrics/system-metrics.json`
   - `[-1].memoryUsagePercent` → memory %
   - `[-1].cpuLoad * 100` → CPU %

3. **Task Metrics**: `$CWD/.claude-flow/metrics/task-metrics.json`
   - Calculate success rate, streak, total count
   - Average duration

4. **Session State**: `$CWD/.claude-flow/session-state.json`
   - `active` → show session indicator

5. **Hooks State**: `$CWD/.claude-flow/hooks-state.json`
   - `enabled` → show hooks indicator

---

## Color Coding Standards

Match existing style:

**Memory** (existing pattern from Claude Flow):
- Green: < 60%
- Yellow: 60-80%
- Red: > 80%

**CPU** (existing pattern from Claude Flow):
- Green: < 50%
- Yellow: 50-75%
- Red: > 75%

**Success Rate** (new):
- Green: > 80%
- Yellow: 60-80%
- Red: < 60%

**Topology Icons** (from Claude Flow):
- `balanced` → ⚡mesh
- `conservative` → ⚡hier
- `aggressive` → ⚡ring
- Default → ⚡{strategy}

---

## Performance Considerations

**File Reading**:
- Check file existence before parsing (lightweight)
- Use `jq` for JSON parsing (fast)
- Limit reads to most recent entries (`[-1]`, `tail -1`)
- No network calls, only local file reads

**Graceful Degradation**:
- If `.claude-flow/` doesn't exist → skip line4 entirely
- If individual files missing → show partial data
- If jq not available → skip JSON parsing
- Always fail silently (don't break statusline)

**Caching** (future optimization):
- Could cache parsed results for 1-2 seconds
- Reduce file reads on rapid statusline updates
- Not critical for initial implementation

---

## Testing Matrix

| Project | Has Claude Flow | Expected Behavior |
|---------|----------------|-------------------|
| md_frontmatter_manager | ✅ Yes | 5-line statusline with swarm metrics |
| claude-flow-vladks | ✅ Yes | 5-line statusline with swarm metrics |
| Other projects | ❌ No | 4-line statusline (current) |
| Missing metrics files | ⚠️ Partial | Show available metrics only |

---

## Next Steps

### Immediate
1. ✅ Create investigation folder
2. Implement Line 4 integration in statusline.sh
3. Test in claude-flow projects
4. Verify graceful degradation

### Short-term
1. Document installation process
2. Create configuration options
3. Write universal version for distribution
4. Move to vladks/features/ when ready

### Long-term
1. Submit to Claude Code community
2. Create tutorial/blog post
3. Gather feedback
4. Iterate based on community needs

---

## Success Criteria

**Phase 1 (Integration)**:
- ✅ Statusline shows Claude Flow metrics when available
- ✅ Original features preserved
- ✅ No performance degradation
- ✅ Graceful handling of missing files
- ✅ Works across multiple projects

**Phase 2 (Universal)**:
- Configurable metrics display
- Easy installation script
- Comprehensive documentation
- Cross-platform compatibility

**Phase 3 (Distribution)**:
- Published to vladks/features/
- Community feedback positive
- Adopted by other users
- Maintained and updated

---

## Resources

- Current statusline: `/Users/vmks/.claude/statusline.sh`
- Claude Flow template: `/opt/homebrew/lib/node_modules/claude-flow/src/cli/simple-commands/init/templates/statusline-command.sh`
- Investigation files: `vladks-drafts/questions/06-enhanced-statusline/`
- Target location: `vladks/features/enhanced-statusline/` (when ready)

---

## Notes

- This enhancement is valuable beyond just claude-flow
- Other tools could adopt similar `.tool-name/` directory patterns
- The conditional display approach is extensible
- Could inspire a "statusline plugin system" for Claude Code

---

**End Goal**: `vladks/features/enhanced-statusline/` with universal distribution package
