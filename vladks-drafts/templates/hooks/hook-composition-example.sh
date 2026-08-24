#!/bin/bash
################################################################################
# Hook Composition Example
################################################################################
#
# Demonstrates chaining multiple hooks together for complex workflows
#
# Usage:
#   ./hook-composition-example.sh pre-task "description" "task-id"
#   ./hook-composition-example.sh post-task "task-id" "success"
#
################################################################################

set -euo pipefail

# Configuration
HOOK_DIR="${HOOK_DIR:-.claude-flow/hooks}"
TIMING_DIR=".claude-flow/timing"
LOG_DIR=".claude-flow/logs"

mkdir -p "$TIMING_DIR" "$LOG_DIR"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() {
    echo -e "${GREEN}[COMPOSE]${NC} $*" | tee -a "$LOG_DIR/composition.log"
}

error() {
    echo -e "${RED}[ERROR]${NC} $*" | tee -a "$LOG_DIR/composition.log" >&2
}

################################################################################
# Pre-Task Hook Chain
################################################################################
pre_task_chain() {
    local description="$1"
    local task_id="$2"

    log "Starting pre-task chain for: $task_id"

    # Hook 1: Log to custom system
    if [[ -x "$HOOK_DIR/log-to-system.sh" ]]; then
        log "→ Hook 1: Logging to custom system"
        "$HOOK_DIR/log-to-system.sh" \
            --event "task-start" \
            --description "$description" \
            --task-id "$task_id" || error "Hook 1 failed"
    fi

    # Hook 2: Prepare resources
    if [[ -x "$HOOK_DIR/prepare-resources.sh" ]]; then
        log "→ Hook 2: Preparing resources"
        "$HOOK_DIR/prepare-resources.sh" \
            --task-id "$task_id" || error "Hook 2 failed"
    fi

    # Hook 3: Notify team
    if [[ -x "$HOOK_DIR/notify-team.sh" ]]; then
        log "→ Hook 3: Notifying team"
        "$HOOK_DIR/notify-team.sh" \
            --message "Task started: $description" \
            --task-id "$task_id" || error "Hook 3 failed"
    fi

    # Hook 4: Start timing
    log "→ Hook 4: Starting timer"
    date +%s > "$TIMING_DIR/$task_id.start"

    log "✓ Pre-task chain complete"
}

################################################################################
# Post-Task Hook Chain
################################################################################
post_task_chain() {
    local task_id="$1"
    local status="${2:-success}"

    log "Starting post-task chain for: $task_id"

    # Calculate duration
    if [[ -f "$TIMING_DIR/$task_id.start" ]]; then
        local start_time=$(cat "$TIMING_DIR/$task_id.start")
        local end_time=$(date +%s)
        local duration=$((end_time - start_time))
        log "Duration: ${duration}s"
    else
        local duration=0
        log "No start time found"
    fi

    # Hook 1: Record metrics
    if [[ -x "$HOOK_DIR/record-metrics.sh" ]]; then
        log "→ Hook 1: Recording metrics"
        "$HOOK_DIR/record-metrics.sh" \
            --task-id "$task_id" \
            --duration "$duration" \
            --status "$status" || error "Hook 1 failed"
    fi

    # Hook 2: Generate report
    if [[ -x "$HOOK_DIR/generate-report.sh" ]]; then
        log "→ Hook 2: Generating report"
        "$HOOK_DIR/generate-report.sh" \
            --task-id "$task_id" \
            --duration "$duration" || error "Hook 2 failed"
    fi

    # Hook 3: Cleanup resources
    if [[ -x "$HOOK_DIR/cleanup-resources.sh" ]]; then
        log "→ Hook 3: Cleaning up resources"
        "$HOOK_DIR/cleanup-resources.sh" \
            --task-id "$task_id" || error "Hook 3 failed"
    fi

    # Hook 4: Final notification
    if [[ -x "$HOOK_DIR/notify-team.sh" ]]; then
        log "→ Hook 4: Final notification"
        "$HOOK_DIR/notify-team.sh" \
            --message "Task completed: $task_id (${duration}s)" \
            --status "$status" || error "Hook 4 failed"
    fi

    # Cleanup timing file
    rm -f "$TIMING_DIR/$task_id.start"

    log "✓ Post-task chain complete"
}

################################################################################
# Main
################################################################################
case "${1:-}" in
    pre-task)
        shift
        pre_task_chain "$@"
        ;;
    post-task)
        shift
        post_task_chain "$@"
        ;;
    *)
        echo "Usage: $0 {pre-task|post-task} <args>"
        echo ""
        echo "Examples:"
        echo "  $0 pre-task 'Build feature X' task-123"
        echo "  $0 post-task task-123 success"
        exit 1
        ;;
esac

exit 0
