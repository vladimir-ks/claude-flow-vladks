#!/usr/bin/env bash
#
# error-interceptor.sh - Capture and Classify Errors
#
# Purpose: Intercept errors during swarm execution and classify them
# Usage: Add to .claude/settings.json as PostToolUse hook
# Output: ~/.orchestrator-errors.jsonl
#
# Error classifications:
# - transient: Temporary errors (retry)
# - quota: Quota/rate limit errors (wait)
# - configuration: Config/setup errors (fix config)
# - system: System-level errors (restart)
# - fatal: Permanent errors (skip task)
#
# Example hook:
# {
#   "matcher": "Bash",
#   "hooks": [{
#     "type": "command",
#     "command": "~/vladks-drafts/questions/08-24-7-automation/02-event-system/test-scripts/error-interceptor.sh"
#   }]
# }

set -euo pipefail

# Configuration
ERROR_LOG="${ORCHESTRATOR_ERROR_LOG:-$HOME/.orchestrator-errors.jsonl}"
WEBHOOK_URL="${ORCHESTRATOR_WEBHOOK:-}"

# Ensure log directory exists
mkdir -p "$(dirname "$ERROR_LOG")"

# Read hook input
INPUT=$(cat)

# Extract information
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%S.%3NZ")
TOOL=$(echo "$INPUT" | jq -r '.tool_name // "unknown"')
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // "n/a"')
EXIT_CODE=$(echo "$INPUT" | jq -r '.exit_code // "n/a"')
STDERR=$(echo "$INPUT" | jq -r '.stderr // ""')

# Error classification patterns
classify_error() {
  local stderr="$1"
  local classification="unknown"
  local retry_strategy="none"
  local recommended_action=""

  # Quota errors
  if echo "$stderr" | grep -qiE "quota|rate limit|usage limit|429"; then
    classification="quota"
    retry_strategy="wait_and_retry"
    recommended_action="pause_and_resume_after_quota_reset"

  # Network/connection errors (transient)
  elif echo "$stderr" | grep -qiE "connection|network|timeout|ECONNRESET|ETIMEDOUT"; then
    classification="transient"
    retry_strategy="exponential_backoff"
    recommended_action="retry_with_backoff"

  # Permission/auth errors (configuration)
  elif echo "$stderr" | grep -qiE "permission denied|unauthorized|forbidden|authentication"; then
    classification="configuration"
    retry_strategy="none"
    recommended_action="fix_configuration_or_credentials"

  # Module/dependency errors (configuration)
  elif echo "$stderr" | grep -qiE "module not found|cannot find module|ENOENT"; then
    classification="configuration"
    retry_strategy="none"
    recommended_action="install_dependencies_or_fix_paths"

  # Out of memory (system)
  elif echo "$stderr" | grep -qiE "out of memory|OOM|heap out of memory"; then
    classification="system"
    retry_strategy="restart_with_more_resources"
    recommended_action="increase_memory_or_reduce_agents"

  # Disk full (system)
  elif echo "$stderr" | grep -qiE "no space left|disk full|ENOSPC"; then
    classification="system"
    retry_strategy="none"
    recommended_action="free_disk_space"

  # Syntax errors (fatal)
  elif echo "$stderr" | grep -qiE "syntax error|unexpected token|parse error"; then
    classification="fatal"
    retry_strategy="none"
    recommended_action="fix_code_or_specs"

  # Unknown errors with non-zero exit
  elif [ "$EXIT_CODE" != "0" ] && [ "$EXIT_CODE" != "n/a" ]; then
    classification="unknown"
    retry_strategy="conservative_retry"
    recommended_action="investigate_logs"
  fi

  # Return classification as JSON
  jq -n \
    --arg classification "$classification" \
    --arg retry_strategy "$retry_strategy" \
    --arg action "$recommended_action" \
    '{
      classification: $classification,
      retry_strategy: $retry_strategy,
      recommended_action: $action
    }'
}

# Only process if there's an error
if [ "$EXIT_CODE" != "0" ] && [ "$EXIT_CODE" != "n/a" ]; then
  # Classify error
  CLASSIFICATION=$(classify_error "$STDERR")

  # Create error record
  ERROR_RECORD=$(jq -n \
    --arg timestamp "$TIMESTAMP" \
    --arg tool "$TOOL" \
    --arg command "$COMMAND" \
    --arg exit_code "$EXIT_CODE" \
    --arg stderr "$STDERR" \
    --argjson classification "$CLASSIFICATION" \
    --argjson input "$INPUT" \
    '{
      timestamp: $timestamp,
      tool: $tool,
      command: $command,
      exit_code: ($exit_code | tonumber? // $exit_code),
      stderr: $stderr,
      classification: $classification.classification,
      retry_strategy: $classification.retry_strategy,
      recommended_action: $classification.recommended_action,
      raw_input: $input
    }')

  # Append to error log
  echo "$ERROR_RECORD" >> "$ERROR_LOG"

  # Send to webhook if configured
  if [ -n "$WEBHOOK_URL" ]; then
    curl -s -X POST "$WEBHOOK_URL/errors" \
      -H "Content-Type: application/json" \
      -d "$ERROR_RECORD" \
      2>/dev/null || true
  fi

  # Extract classification for output
  CLASS=$(echo "$CLASSIFICATION" | jq -r '.classification')
  ACTION=$(echo "$CLASSIFICATION" | jq -r '.recommended_action')

  # Output summary
  echo "[error-interceptor] Error classified as: $CLASS" >&2
  echo "[error-interceptor] Recommended action: $ACTION" >&2
  echo "[error-interceptor] Logged to: $ERROR_LOG" >&2

  # If quota error, output special marker for orchestrator
  if [ "$CLASS" = "quota" ]; then
    echo "QUOTA_EXCEEDED" >&2
  fi
fi

exit 0
