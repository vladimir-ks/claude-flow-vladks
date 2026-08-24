#!/usr/bin/env bash
#
# completion-detector-test.sh - Test Task Completion Detection
#
# Purpose: Detect when a claude-flow swarm/hive task completes
# Usage: ./completion-detector-test.sh <command> [args...]
# Example: ./completion-detector-test.sh npx claude-flow swarm "test task"
#
# Detection methods:
# 1. Exit code (0 = success, non-zero = failure)
# 2. Output patterns ("completed", "success", "finished")
# 3. Error patterns ("failed", "error", "aborted")
# 4. Process termination
#
# Output: JSON result with completion status and metadata

set -euo pipefail

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Completion patterns
SUCCESS_PATTERNS=(
  "completed successfully"
  "task completed"
  "swarm completed"
  "✓"
  "✅"
  "success"
)

FAILURE_PATTERNS=(
  "failed"
  "error"
  "aborted"
  "timeout"
  "✗"
  "❌"
)

# Capture output and exit code
STDOUT_FILE=$(mktemp)
STDERR_FILE=$(mktemp)
START_TIME=$(date +%s)

# Cleanup on exit
trap "rm -f $STDOUT_FILE $STDERR_FILE" EXIT

echo "Task Completion Detector"
echo "========================"
echo ""
echo "Command: $*"
echo "Started: $(date -u +"%Y-%m-%dT%H:%M:%SZ")"
echo ""

# Run command and capture output
set +e
"$@" > "$STDOUT_FILE" 2> "$STDERR_FILE"
EXIT_CODE=$?
set -e

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

# Read outputs
STDOUT=$(cat "$STDOUT_FILE")
STDERR=$(cat "$STDERR_FILE")

# Detect completion status
COMPLETION_STATUS="unknown"
COMPLETION_REASON=""

if [ $EXIT_CODE -eq 0 ]; then
  COMPLETION_STATUS="success"
  COMPLETION_REASON="exit_code_0"
elif [ $EXIT_CODE -gt 128 ]; then
  COMPLETION_STATUS="killed"
  SIGNAL=$((EXIT_CODE - 128))
  COMPLETION_REASON="signal_$SIGNAL"
else
  COMPLETION_STATUS="failed"
  COMPLETION_REASON="exit_code_$EXIT_CODE"
fi

# Check output patterns
for pattern in "${SUCCESS_PATTERNS[@]}"; do
  if echo "$STDOUT" | grep -qi "$pattern"; then
    if [ "$COMPLETION_STATUS" = "unknown" ] || [ "$COMPLETION_STATUS" = "failed" ]; then
      COMPLETION_STATUS="success"
      COMPLETION_REASON="pattern_match:$pattern"
    fi
    break
  fi
done

for pattern in "${FAILURE_PATTERNS[@]}"; do
  if echo "$STDOUT$STDERR" | grep -qi "$pattern"; then
    COMPLETION_STATUS="failed"
    COMPLETION_REASON="pattern_match:$pattern"
    break
  fi
done

# Display results
echo ""
echo "Results"
echo "======="
echo ""

if [ "$COMPLETION_STATUS" = "success" ]; then
  echo -e "Status: ${GREEN}SUCCESS${NC}"
elif [ "$COMPLETION_STATUS" = "failed" ]; then
  echo -e "Status: ${RED}FAILED${NC}"
else
  echo -e "Status: ${YELLOW}UNKNOWN${NC}"
fi

echo "Exit Code: $EXIT_CODE"
echo "Duration: ${DURATION}s"
echo "Reason: $COMPLETION_REASON"
echo ""

# Create JSON result
RESULT=$(jq -n \
  --arg status "$COMPLETION_STATUS" \
  --arg reason "$COMPLETION_REASON" \
  --arg exit_code "$EXIT_CODE" \
  --arg duration "$DURATION" \
  --arg stdout "$STDOUT" \
  --arg stderr "$STDERR" \
  --arg timestamp "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" \
  '{
    status: $status,
    reason: $reason,
    exit_code: ($exit_code | tonumber),
    duration_seconds: ($duration | tonumber),
    timestamp: $timestamp,
    stdout: $stdout,
    stderr: $stderr
  }')

# Output JSON result
echo "JSON Result:"
echo "============"
echo "$RESULT" | jq '.'

# Save to file if requested
if [ -n "${COMPLETION_LOG_FILE:-}" ]; then
  echo "$RESULT" >> "$COMPLETION_LOG_FILE"
  echo ""
  echo "Saved to: $COMPLETION_LOG_FILE"
fi

# Exit with original exit code
exit $EXIT_CODE
