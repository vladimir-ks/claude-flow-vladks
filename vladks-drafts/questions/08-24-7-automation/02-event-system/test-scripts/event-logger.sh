#!/usr/bin/env bash
#
# event-logger.sh - Universal Hook Event Logger
#
# Purpose: Log ALL hook events to JSONL file for analysis
# Usage: Add to .claude/settings.json as PostToolUse hook
# Output: ~/.orchestrator-events.jsonl
#
# Example hook configuration:
# {
#   "matcher": "*",
#   "hooks": [{
#     "type": "command",
#     "command": "~/vladks-drafts/questions/08-24-7-automation/02-event-system/test-scripts/event-logger.sh"
#   }]
# }

set -euo pipefail

# Configuration
LOG_FILE="${ORCHESTRATOR_LOG_FILE:-$HOME/.orchestrator-events.jsonl}"
WEBHOOK_URL="${ORCHESTRATOR_WEBHOOK:-}"

# Ensure log directory exists
mkdir -p "$(dirname "$LOG_FILE")"

# Read stdin (hook input from Claude Code)
INPUT=$(cat)

# Extract key information
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%S.%3NZ")
TOOL=$(echo "$INPUT" | jq -r '.tool_name // "unknown"')
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // .tool_input.command // "n/a"')
STATUS=$(echo "$INPUT" | jq -r '.status // "unknown"')

# Create event record
EVENT=$(jq -n \
  --arg timestamp "$TIMESTAMP" \
  --arg tool "$TOOL" \
  --arg file "$FILE_PATH" \
  --arg status "$STATUS" \
  --argjson input "$INPUT" \
  '{
    timestamp: $timestamp,
    tool: $tool,
    file: $file,
    status: $status,
    input: $input
  }')

# Append to log file (JSONL format)
echo "$EVENT" >> "$LOG_FILE"

# Optional: Send to webhook if configured
if [ -n "$WEBHOOK_URL" ]; then
  curl -s -X POST "$WEBHOOK_URL/events" \
    -H "Content-Type: application/json" \
    -d "$EVENT" \
    2>/dev/null || true  # Don't fail if webhook is down
fi

# Output summary for debugging (goes to Claude Code logs)
echo "[event-logger] Logged $TOOL event for $FILE_PATH at $TIMESTAMP" >&2

exit 0
