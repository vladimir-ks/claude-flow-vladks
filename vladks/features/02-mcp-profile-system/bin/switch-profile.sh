#!/usr/bin/env bash
#
# MCP Profile Switcher for vladks fork
# Switches between different MCP server configurations
#
# Usage: ./switch-profile.sh {minimal|core|enhanced|notebooks|offline}
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
SETTINGS_FILE="$PROJECT_ROOT/.claude/settings.json"
PROFILES_DIR="$SCRIPT_DIR/../profiles"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper functions
error() {
    echo -e "${RED}❌ Error: $1${NC}" >&2
    exit 1
}

success() {
    echo -e "${GREEN}✅ $1${NC}"
}

info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

warn() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# Check if settings.json exists
if [ ! -f "$SETTINGS_FILE" ]; then
    error "Settings file not found: $SETTINGS_FILE"
fi

# Check if jq is installed
if ! command -v jq &> /dev/null; then
    error "jq is required but not installed. Install with: brew install jq (macOS) or apt install jq (Linux)"
fi

# Backup current settings
backup_settings() {
    local backup_file="$SETTINGS_FILE.backup-$(date +%Y%m%d-%H%M%S)"
    cp "$SETTINGS_FILE" "$backup_file"
    info "Backup created: $backup_file"
}

# Show current profile
show_current() {
    info "Current MCP configuration:"
    jq -r '.enabledMcpjsonServers | if . then "  Servers: " + (. | join(", ")) else "  Servers: none" end' "$SETTINGS_FILE"

    if jq -e '.env.CLAUDE_FLOW_TOOL_GROUPS' "$SETTINGS_FILE" > /dev/null 2>&1; then
        local groups=$(jq -r '.env.CLAUDE_FLOW_TOOL_GROUPS // "none"' "$SETTINGS_FILE")
        echo "  Tool groups: $groups"
    fi

    echo ""
}

# Apply profile
apply_profile() {
    local profile=$1
    local profile_file="$PROFILES_DIR/${profile}.json"

    if [ ! -f "$profile_file" ]; then
        error "Profile not found: $profile_file"
    fi

    info "Applying profile: $profile"

    # Backup current settings
    backup_settings

    # Read the profile's server configuration
    local servers=$(jq -c '.enabledMcpjsonServers' "$profile_file")

    # Update settings.json
    jq --argjson servers "$servers" '.enabledMcpjsonServers = $servers' "$SETTINGS_FILE" > "$SETTINGS_FILE.tmp"

    # Check if profile has tool groups config (for future Level 2 implementation)
    if jq -e '.env.CLAUDE_FLOW_TOOL_GROUPS' "$profile_file" > /dev/null 2>&1; then
        local tool_groups=$(jq -r '.env.CLAUDE_FLOW_TOOL_GROUPS' "$profile_file")
        jq --arg groups "$tool_groups" '.env.CLAUDE_FLOW_TOOL_GROUPS = $groups' "$SETTINGS_FILE.tmp" > "$SETTINGS_FILE.tmp2"
        mv "$SETTINGS_FILE.tmp2" "$SETTINGS_FILE.tmp"
    fi

    mv "$SETTINGS_FILE.tmp" "$SETTINGS_FILE"

    success "Profile '$profile' applied successfully"
    echo ""
    show_current
    warn "Restart Claude Code for changes to take effect"
}

# List available profiles
list_profiles() {
    info "Available profiles:"
    echo ""

    for profile in "$PROFILES_DIR"/*.json; do
        if [ -f "$profile" ]; then
            local name=$(basename "$profile" .json)
            local desc=$(jq -r '.description // "No description"' "$profile")
            local servers=$(jq -r '.enabledMcpjsonServers | if . then (. | join(", ")) else "none" end' "$profile")

            printf "  ${GREEN}%-12s${NC} %s\n" "$name" "$desc"
            printf "    ${BLUE}Servers:${NC} %s\n" "$servers"
            echo ""
        fi
    done
}

# Main logic
case "${1:-}" in
    minimal|core|enhanced|notebooks|offline)
        apply_profile "$1"
        ;;
    list)
        show_current
        list_profiles
        ;;
    current)
        show_current
        ;;
    --help|-h|help)
        echo "MCP Profile Switcher for vladks fork"
        echo ""
        echo "Usage: $0 {minimal|core|enhanced|notebooks|offline|list|current}"
        echo ""
        echo "Profiles:"
        echo "  minimal    - No MCP servers (100% context savings)"
        echo "  core       - claude-flow only (60% savings, all core features)"
        echo "  enhanced   - claude-flow + ruv-swarm (49% savings, advanced topologies)"
        echo "  notebooks  - claude-flow + ide (59% savings, Jupyter support)"
        echo "  offline    - API-free configuration (85% savings)"
        echo ""
        echo "Commands:"
        echo "  list       - Show all available profiles"
        echo "  current    - Show current MCP configuration"
        echo ""
        echo "Examples:"
        echo "  $0 core       # Switch to core profile"
        echo "  $0 list       # List all profiles"
        echo "  $0 current    # Show current config"
        ;;
    *)
        error "Invalid profile: ${1:-none}\nUsage: $0 {minimal|core|enhanced|notebooks|offline|list|current}"
        ;;
esac

exit 0
