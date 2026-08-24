# Claude Flow Integration Design

**Target File**: `/Users/vmks/.claude/statusline.sh`
**Integration Point**: Add Line 4 between current Line 3 (Cost/Usage) and Line 4 (Last Prompt)

---

## Integration Approach

### Design Philosophy

**Conditional Display**: Only show Claude Flow metrics when `.claude-flow/` directory exists in the project.

**Graceful Degradation**: Each metric is optional. If file is missing or data unavailable, skip that metric.

**Visual Consistency**: Match existing color coding and emoji style.

**Performance**: Minimize file reads, use jq efficiently, fail silently.

---

## Line 4: Claude Flow Metrics (NEW)

### Format

```
⚡ mesh  🤖 6  💾 45%  ⚙ 23%  🎯 92%  📋 3  🔥 8  🔗
```

### Components

| Icon | Metric | Source File | jq Query |
|------|--------|-------------|----------|
| ⚡ | Swarm topology | `swarm-config.json` | `.defaultStrategy` |
| 🤖 | Agent count | `swarm-config.json` | `.agentProfiles \| length` |
| 💾 | Memory % | `metrics/system-metrics.json` | `.[-1].memoryUsagePercent` |
| ⚙ | CPU load % | `metrics/system-metrics.json` | `.[-1].cpuLoad * 100` |
| 🎯 | Success rate | `metrics/task-metrics.json` | calculated |
| 📋 | Active tasks | `tasks/` directory | `find ... \| wc -l` |
| 🔥 | Success streak | `metrics/task-metrics.json` | calculated |
| 🔗 | Hooks active | `hooks-state.json` | `.enabled` |

---

## Implementation Plan

### Step 1: Detect Claude Flow

Insert after Line 3 generation (around line 342):

```bash
# Line 4: Claude Flow metrics (if available)
line4=""
FLOW_DIR="$CWD/.claude-flow"

if [ -d "$FLOW_DIR" ]; then
  # Build line4 with available metrics
fi
```

### Step 2: Parse Topology and Agent Count

```bash
if [ -f "$FLOW_DIR/swarm-config.json" ]; then
  STRATEGY=$(jq -r '.defaultStrategy // empty' "$FLOW_DIR/swarm-config.json" 2>/dev/null)

  if [ -n "$STRATEGY" ]; then
    # Map strategy to topology icon
    case "$STRATEGY" in
      "balanced") TOPO_ICON="mesh" ;;
      "conservative") TOPO_ICON="hier" ;;
      "aggressive") TOPO_ICON="ring" ;;
      *) TOPO_ICON="$STRATEGY" ;;
    esac

    line4="⚡ $(flow_color)${TOPO_ICON}$(rst)"
  fi

  # Agent count
  AGENT_COUNT=$(jq -r '.agentProfiles | length' "$FLOW_DIR/swarm-config.json" 2>/dev/null)
  if [ -n "$AGENT_COUNT" ] && [ "$AGENT_COUNT" != "null" ] && [ "$AGENT_COUNT" -gt 0 ]; then
    line4="${line4}  🤖 $(flow_color)${AGENT_COUNT}$(rst)"
  fi
fi
```

### Step 3: Parse System Metrics

```bash
if [ -f "$FLOW_DIR/metrics/system-metrics.json" ]; then
  LATEST=$(jq -r '.[-1]' "$FLOW_DIR/metrics/system-metrics.json" 2>/dev/null)

  if [ -n "$LATEST" ] && [ "$LATEST" != "null" ]; then
    # Memory usage
    MEM_PERCENT=$(echo "$LATEST" | jq -r '.memoryUsagePercent // 0' | awk '{printf "%.0f", $1}')

    if [ -n "$MEM_PERCENT" ] && [ "$MEM_PERCENT" != "null" ]; then
      # Color-code memory
      if [ "$MEM_PERCENT" -lt 60 ]; then
        MEM_COLOR="\033[38;5;158m"  # Mint green
      elif [ "$MEM_PERCENT" -lt 80 ]; then
        MEM_COLOR="\033[38;5;215m"  # Peach
      else
        MEM_COLOR="\033[38;5;203m"  # Coral red
      fi

      line4="${line4}  💾 ${MEM_COLOR}${MEM_PERCENT}%$(rst)"
    fi

    # CPU load
    CPU_LOAD=$(echo "$LATEST" | jq -r '.cpuLoad // 0' | awk '{printf "%.0f", $1 * 100}')

    if [ -n "$CPU_LOAD" ] && [ "$CPU_LOAD" != "null" ]; then
      # Color-code CPU
      if [ "$CPU_LOAD" -lt 50 ]; then
        CPU_COLOR="\033[38;5;158m"  # Mint green
      elif [ "$CPU_LOAD" -lt 75 ]; then
        CPU_COLOR="\033[38;5;215m"  # Peach
      else
        CPU_COLOR="\033[38;5;203m"  # Coral red
      fi

      line4="${line4}  ⚙ ${CPU_COLOR}${CPU_LOAD}%$(rst)"
    fi
  fi
fi
```

### Step 4: Parse Task Metrics

```bash
if [ -f "$FLOW_DIR/metrics/task-metrics.json" ]; then
  METRICS=$(jq -r '
    (map(select(.success == true)) | length) as $successful |
    (length) as $total |
    (if $total > 0 then ($successful / $total * 100) else 0 end) as $success_rate |
    (reverse | reduce .[] as $task (0; if $task.success == true then . + 1 else 0 end)) as $streak |
    {
      success_rate: $success_rate,
      streak: $streak,
      total: $total
    } | @json
  ' "$FLOW_DIR/metrics/task-metrics.json" 2>/dev/null)

  if [ -n "$METRICS" ] && [ "$METRICS" != "null" ]; then
    SUCCESS_RATE=$(echo "$METRICS" | jq -r '.success_rate // 0' | awk '{printf "%.0f", $1}')
    TOTAL_TASKS=$(echo "$METRICS" | jq -r '.total // 0')

    if [ -n "$SUCCESS_RATE" ] && [ "$TOTAL_TASKS" -gt 0 ]; then
      # Color-code success rate
      if [ "$SUCCESS_RATE" -gt 80 ]; then
        SUCCESS_COLOR="\033[38;5;158m"  # Mint green
      elif [ "$SUCCESS_RATE" -ge 60 ]; then
        SUCCESS_COLOR="\033[38;5;215m"  # Peach
      else
        SUCCESS_COLOR="\033[38;5;203m"  # Coral red
      fi

      line4="${line4}  🎯 ${SUCCESS_COLOR}${SUCCESS_RATE}%$(rst)"
    fi

    # Streak (only if > 0)
    STREAK=$(echo "$METRICS" | jq -r '.streak // 0')
    if [ -n "$STREAK" ] && [ "$STREAK" -gt 0 ]; then
      line4="${line4}  🔥 \033[38;5;220m${STREAK}$(rst)"
    fi
  fi
fi
```

### Step 5: Count Active Tasks

```bash
if [ -d "$FLOW_DIR/tasks" ]; then
  TASK_COUNT=$(find "$FLOW_DIR/tasks" -name "*.json" -type f 2>/dev/null | wc -l | tr -d ' ')
  if [ "$TASK_COUNT" -gt 0 ]; then
    line4="${line4}  📋 \033[38;5;189m${TASK_COUNT}$(rst)"
  fi
fi
```

### Step 6: Check Hooks Status

```bash
if [ -f "$FLOW_DIR/hooks-state.json" ]; then
  HOOKS_ACTIVE=$(jq -r '.enabled // false' "$FLOW_DIR/hooks-state.json" 2>/dev/null)
  if [ "$HOOKS_ACTIVE" = "true" ]; then
    line4="${line4}  🔗"
  fi
fi
```

### Step 7: Update Print Section

Modify the print section (currently around lines 344-357):

```bash
# Print lines
if [ -n "$line2" ]; then
  printf '\n%s' "$line2"
fi
if [ -n "$line3" ]; then
  printf '\n%s' "$line3"
fi
# NEW: Print Claude Flow metrics
if [ -n "$line4" ]; then
  printf '\n%s' "$line4"
fi
if [ -n "$last_prompt" ]; then
  # Add separator line before prompt
  printf '\n───────────────────────────────────────'
  printf '\n%s' "$last_prompt"
fi
# Add separator line at end
printf '\n───────────────────────────────────────\n'
```

---

## Color Definitions

Add to color helpers section (around line 32):

```bash
# Claude Flow colors
flow_color() { if [ "$use_color" -eq 1 ]; then printf '\033[38;5;147m'; fi; }  # Light purple (matches model color)
```

---

## Complete Integration Code

Here's the complete code block to insert after line 342 (after line3 generation):

```bash
# ---- Claude Flow Integration ----
line4=""
FLOW_DIR="$CWD/.claude-flow"

if [ -d "$FLOW_DIR" ]; then
  # Swarm Configuration & Topology
  if [ -f "$FLOW_DIR/swarm-config.json" ]; then
    STRATEGY=$(jq -r '.defaultStrategy // empty' "$FLOW_DIR/swarm-config.json" 2>/dev/null)

    if [ -n "$STRATEGY" ]; then
      case "$STRATEGY" in
        "balanced") TOPO_ICON="mesh" ;;
        "conservative") TOPO_ICON="hier" ;;
        "aggressive") TOPO_ICON="ring" ;;
        *) TOPO_ICON="$STRATEGY" ;;
      esac

      line4="⚡ $(flow_color)${TOPO_ICON}$(rst)"
    fi

    AGENT_COUNT=$(jq -r '.agentProfiles | length' "$FLOW_DIR/swarm-config.json" 2>/dev/null)
    if [ -n "$AGENT_COUNT" ] && [ "$AGENT_COUNT" != "null" ] && [ "$AGENT_COUNT" -gt 0 ]; then
      line4="${line4}  🤖 $(flow_color)${AGENT_COUNT}$(rst)"
    fi
  fi

  # System Metrics
  if [ -f "$FLOW_DIR/metrics/system-metrics.json" ]; then
    LATEST=$(jq -r '.[-1]' "$FLOW_DIR/metrics/system-metrics.json" 2>/dev/null)

    if [ -n "$LATEST" ] && [ "$LATEST" != "null" ]; then
      MEM_PERCENT=$(echo "$LATEST" | jq -r '.memoryUsagePercent // 0' | awk '{printf "%.0f", $1}')
      if [ -n "$MEM_PERCENT" ] && [ "$MEM_PERCENT" != "null" ]; then
        if [ "$MEM_PERCENT" -lt 60 ]; then MEM_COLOR="\033[38;5;158m"
        elif [ "$MEM_PERCENT" -lt 80 ]; then MEM_COLOR="\033[38;5;215m"
        else MEM_COLOR="\033[38;5;203m"; fi
        line4="${line4}  💾 ${MEM_COLOR}${MEM_PERCENT}%$(rst)"
      fi

      CPU_LOAD=$(echo "$LATEST" | jq -r '.cpuLoad // 0' | awk '{printf "%.0f", $1 * 100}')
      if [ -n "$CPU_LOAD" ] && [ "$CPU_LOAD" != "null" ]; then
        if [ "$CPU_LOAD" -lt 50 ]; then CPU_COLOR="\033[38;5;158m"
        elif [ "$CPU_LOAD" -lt 75 ]; then CPU_COLOR="\033[38;5;215m"
        else CPU_COLOR="\033[38;5;203m"; fi
        line4="${line4}  ⚙ ${CPU_COLOR}${CPU_LOAD}%$(rst)"
      fi
    fi
  fi

  # Task Metrics
  if [ -f "$FLOW_DIR/metrics/task-metrics.json" ]; then
    METRICS=$(jq -r '(map(select(.success == true)) | length) as $successful | (length) as $total | (if $total > 0 then ($successful / $total * 100) else 0 end) as $success_rate | (reverse | reduce .[] as $task (0; if $task.success == true then . + 1 else 0 end)) as $streak | {success_rate: $success_rate, streak: $streak, total: $total} | @json' "$FLOW_DIR/metrics/task-metrics.json" 2>/dev/null)

    if [ -n "$METRICS" ] && [ "$METRICS" != "null" ]; then
      SUCCESS_RATE=$(echo "$METRICS" | jq -r '.success_rate // 0' | awk '{printf "%.0f", $1}')
      TOTAL_TASKS=$(echo "$METRICS" | jq -r '.total // 0')

      if [ -n "$SUCCESS_RATE" ] && [ "$TOTAL_TASKS" -gt 0 ]; then
        if [ "$SUCCESS_RATE" -gt 80 ]; then SUCCESS_COLOR="\033[38;5;158m"
        elif [ "$SUCCESS_RATE" -ge 60 ]; then SUCCESS_COLOR="\033[38;5;215m"
        else SUCCESS_COLOR="\033[38;5;203m"; fi
        line4="${line4}  🎯 ${SUCCESS_COLOR}${SUCCESS_RATE}%$(rst)"
      fi

      STREAK=$(echo "$METRICS" | jq -r '.streak // 0')
      if [ -n "$STREAK" ] && [ "$STREAK" -gt 0 ]; then
        line4="${line4}  🔥 \033[38;5;220m${STREAK}$(rst)"
      fi
    fi
  fi

  # Active Tasks
  if [ -d "$FLOW_DIR/tasks" ]; then
    TASK_COUNT=$(find "$FLOW_DIR/tasks" -name "*.json" -type f 2>/dev/null | wc -l | tr -d ' ')
    if [ "$TASK_COUNT" -gt 0 ]; then
      line4="${line4}  📋 \033[38;5;189m${TASK_COUNT}$(rst)"
    fi
  fi

  # Hooks Status
  if [ -f "$FLOW_DIR/hooks-state.json" ]; then
    HOOKS_ACTIVE=$(jq -r '.enabled // false' "$FLOW_DIR/hooks-state.json" 2>/dev/null)
    if [ "$HOOKS_ACTIVE" = "true" ]; then
      line4="${line4}  🔗"
    fi
  fi
fi
```

---

## Testing Checklist

### Unit Tests

- [ ] `.claude-flow/` exists → Line 4 appears
- [ ] `.claude-flow/` missing → Line 4 skipped
- [ ] Each metric file missing → That metric skipped
- [ ] Invalid JSON → Fails gracefully
- [ ] No jq available → Skips parsing

### Integration Tests

- [ ] Test in md_frontmatter_manager (has Claude Flow)
- [ ] Test in claude-flow-vladks (has Claude Flow)
- [ ] Test in project without Claude Flow
- [ ] Test with partial metrics (some files missing)
- [ ] Test with empty metrics files

### Performance Tests

- [ ] Statusline renders in < 100ms
- [ ] No hanging on missing files
- [ ] No errors printed to stderr
- [ ] Memory usage acceptable

---

## Rollback Plan

If issues arise:

1. Remove Line 4 integration code block
2. Remove `flow_color()` definition
3. Revert print section to original
4. Restart Claude Code

Original statusline preserved as backup.

---

## Future Enhancements

### Configuration

Could add `~/.claude/statusline-config.json`:
```json
{
  "claudeFlow": {
    "enabled": true,
    "showTopology": true,
    "showAgents": true,
    "showMemory": true,
    "showCPU": true,
    "showSuccess": true,
    "showTasks": true,
    "showStreak": true,
    "showHooks": true
  }
}
```

### Additional Metrics

- Average task duration
- Last task completion time
- Neural training status
- GitHub integration status

### Other Tool Integration

Same pattern could extend to:
- Docker container status
- Kubernetes cluster info
- Custom project metrics

---

## Conclusion

This integration adds ~50 lines to the statusline, providing comprehensive swarm orchestration visibility while preserving all existing features. The conditional display ensures it only appears when relevant, maintaining clean output for non-Claude Flow projects.
