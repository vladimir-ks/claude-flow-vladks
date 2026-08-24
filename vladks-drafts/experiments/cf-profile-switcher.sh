#!/bin/bash
# cf-profile - MCP Profile Switcher for Claude Code
# Manipulates ~/.claude.json to enable/disable MCP servers
#
# Usage:
#   cf-profile minimal      # Disable all MCP servers
#   cf-profile core         # Enable only claude-flow
#   cf-profile enhanced     # Enable claude-flow + ruv-swarm
#   cf-profile full         # Enable all servers
#   cf-profile list         # Show available profiles
#   cf-profile status       # Show current configuration

set -e  # Exit on error

CLAUDE_JSON="$HOME/.claude.json"
BACKUP_DIR="$HOME/.claude-backups"
PROJECT_PATH="$(pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Ensure backup directory exists
mkdir -p "$BACKUP_DIR"

# Function: Create backup
backup_config() {
    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_file="$BACKUP_DIR/claude.json.$timestamp"

    cp "$CLAUDE_JSON" "$backup_file"
    echo -e "${GREEN}✓${NC} Backup created: $backup_file"

    # Keep only last 10 backups
    ls -t "$BACKUP_DIR"/claude.json.* | tail -n +11 | xargs -r rm
}

# Function: Validate JSON
validate_json() {
    local file=$1
    if ! jq empty "$file" 2>/dev/null; then
        echo -e "${RED}✗${NC} Invalid JSON in $file"
        return 1
    fi
    return 0
}

# Function: Get all registered servers for current project
get_registered_servers() {
    jq -r --arg proj "$PROJECT_PATH" \
        '.projects[$proj].mcpServers // {} | keys[]' \
        "$CLAUDE_JSON" 2>/dev/null || echo ""
}

# Function: Set disabled servers list
set_disabled_servers() {
    local servers_json=$1  # JSON array string like '["server1", "server2"]'
    local temp_file="${CLAUDE_JSON}.tmp"

    # Backup before modification
    backup_config

    # Modify configuration
    jq --arg proj "$PROJECT_PATH" \
       --argjson disabled "$servers_json" \
       '.projects[$proj].disabledMcpServers = $disabled' \
       "$CLAUDE_JSON" > "$temp_file"

    # Validate
    if ! validate_json "$temp_file"; then
        echo -e "${RED}✗${NC} Failed to update configuration (invalid JSON)"
        rm -f "$temp_file"
        return 1
    fi

    # Atomic move
    mv "$temp_file" "$CLAUDE_JSON"
    echo -e "${GREEN}✓${NC} Configuration updated"
}

# Function: Show current status
show_status() {
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}MCP Server Configuration Status${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${YELLOW}Project:${NC} $PROJECT_PATH"
    echo ""

    # Get configuration
    local all_servers=$(get_registered_servers)
    local disabled=$(jq -r --arg proj "$PROJECT_PATH" \
        '.projects[$proj].disabledMcpServers // [] | .[]' \
        "$CLAUDE_JSON" 2>/dev/null)

    if [ -z "$all_servers" ]; then
        echo -e "${YELLOW}⚠${NC} No MCP servers registered for this project"
        echo ""
        echo "Run 'claude mcp add <server>' to register servers"
        return
    fi

    echo -e "${YELLOW}Registered Servers:${NC}"
    for server in $all_servers; do
        if echo "$disabled" | grep -q "^${server}$"; then
            echo -e "  ❌ $server ${RED}(disabled)${NC}"
        else
            echo -e "  ✅ $server ${GREEN}(enabled)${NC}"
        fi
    done

    echo ""
    echo -e "${YELLOW}Disabled Servers:${NC}"
    if [ -z "$disabled" ]; then
        echo "  (none - all servers enabled)"
    else
        echo "$disabled" | sed 's/^/  /'
    fi
}

# Function: Show available profiles
show_profiles() {
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}Available MCP Profiles${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
    echo ""

    echo -e "${GREEN}minimal${NC}  - No MCP servers (0 tools, 100% savings)"
    echo "  └─ Disables: ALL servers"
    echo ""

    echo -e "${GREEN}core${NC}     - Claude-flow only (88 tools, 60% savings)"
    echo "  └─ Enables:  claude-flow"
    echo "  └─ Disables: ruv-swarm, flow-nexus, agentic-payments"
    echo ""

    echo -e "${GREEN}enhanced${NC} - Advanced swarms (112 tools, 49% savings)"
    echo "  └─ Enables:  claude-flow, ruv-swarm"
    echo "  └─ Disables: flow-nexus, agentic-payments"
    echo ""

    echo -e "${GREEN}full${NC}     - All servers (216 tools, 0% savings)"
    echo "  └─ Enables:  ALL servers"
    echo ""
}

# Main command handler
case "$1" in
    minimal)
        echo "Switching to MINIMAL profile (no MCP servers)..."
        # Disable ALL servers
        all_servers=$(get_registered_servers | jq -R . | jq -s .)
        set_disabled_servers "$all_servers"
        echo -e "${BLUE}ℹ${NC} Restart Claude Code to apply changes"
        ;;

    core)
        echo "Switching to CORE profile (claude-flow only)..."
        # Disable all except claude-flow
        disabled=$(get_registered_servers | grep -v "^claude-flow$" | jq -R . | jq -s .)
        set_disabled_servers "$disabled"
        echo -e "${BLUE}ℹ${NC} Restart Claude Code to apply changes"
        ;;

    enhanced)
        echo "Switching to ENHANCED profile (claude-flow + ruv-swarm)..."
        # Disable all except claude-flow and ruv-swarm
        disabled=$(get_registered_servers | grep -Ev "^(claude-flow|ruv-swarm)$" | jq -R . | jq -s .)
        set_disabled_servers "$disabled"
        echo -e "${BLUE}ℹ${NC} Restart Claude Code to apply changes"
        ;;

    full)
        echo "Switching to FULL profile (all servers)..."
        # Enable all (empty disabled list)
        set_disabled_servers '[]'
        echo -e "${BLUE}ℹ${NC} Restart Claude Code to apply changes"
        ;;

    status)
        show_status
        ;;

    list)
        show_profiles
        ;;

    restore)
        # Restore from latest backup
        latest_backup=$(ls -t "$BACKUP_DIR"/claude.json.* 2>/dev/null | head -1)
        if [ -z "$latest_backup" ]; then
            echo -e "${RED}✗${NC} No backups found"
            exit 1
        fi
        echo "Restoring from: $latest_backup"
        cp "$latest_backup" "$CLAUDE_JSON"
        echo -e "${GREEN}✓${NC} Configuration restored"
        echo -e "${BLUE}ℹ${NC} Restart Claude Code to apply changes"
        ;;

    *)
        echo "cf-profile - MCP Server Profile Switcher"
        echo ""
        echo "Usage:"
        echo "  cf-profile minimal      # Disable all MCP servers"
        echo "  cf-profile core         # Enable only claude-flow"
        echo "  cf-profile enhanced     # Enable claude-flow + ruv-swarm"
        echo "  cf-profile full         # Enable all servers"
        echo "  cf-profile status       # Show current configuration"
        echo "  cf-profile list         # Show available profiles"
        echo "  cf-profile restore      # Restore from latest backup"
        echo ""
        echo "Context Savings:"
        echo "  minimal:  100% (0 tools)"
        echo "  core:     60%  (88 tools)"
        echo "  enhanced: 49%  (112 tools)"
        echo "  full:     0%   (216 tools)"
        ;;
esac
