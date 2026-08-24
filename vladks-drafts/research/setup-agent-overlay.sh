#!/bin/bash

################################################################################
# Agent Overlay System Setup Script
#
# This script sets up the Agent Overlay System for per-project customization
# of claude-flow agents without modifying the core repository.
#
# Usage:
#   ./setup-agent-overlay.sh [project-directory]
#
# If no directory is specified, uses current directory.
################################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_DIR="${1:-.}"
CLAUDE_DIR=".claude"

# Helper functions
info() {
  echo -e "${BLUE}ℹ${NC} $1"
}

success() {
  echo -e "${GREEN}✓${NC} $1"
}

warning() {
  echo -e "${YELLOW}⚠${NC} $1"
}

error() {
  echo -e "${RED}✗${NC} $1"
  exit 1
}

# Check prerequisites
check_prerequisites() {
  info "Checking prerequisites..."

  # Check if directory exists
  if [ ! -d "$PROJECT_DIR" ]; then
    error "Directory does not exist: $PROJECT_DIR"
  fi

  # Check if .claude exists
  if [ ! -d "$PROJECT_DIR/$CLAUDE_DIR" ]; then
    warning ".claude directory not found. Creating it..."
    mkdir -p "$PROJECT_DIR/$CLAUDE_DIR"
  fi

  success "Prerequisites OK"
}

# Create directory structure
create_directories() {
  info "Creating directory structure..."

  mkdir -p "$PROJECT_DIR/$CLAUDE_DIR/agents-custom"
  mkdir -p "$PROJECT_DIR/$CLAUDE_DIR/agents-override"
  mkdir -p "$PROJECT_DIR/$CLAUDE_DIR/profiles"

  success "Directories created"
}

# Update .gitignore
update_gitignore() {
  info "Updating .gitignore..."

  local gitignore="$PROJECT_DIR/.gitignore"

  # Create .gitignore if it doesn't exist
  if [ ! -f "$gitignore" ]; then
    touch "$gitignore"
  fi

  # Check if already added
  if grep -q "# Claude Flow - Agent Overlay System" "$gitignore" 2>/dev/null; then
    warning ".gitignore already contains Claude Flow entries"
  else
    cat >> "$gitignore" << 'EOF'

# Claude Flow - Agent Overlay System
# Keep custom agents and overrides local (not committed)
.claude/agents-custom/
.claude/agents-override/
.claude/profiles/*.local.json
.claude/profiles/*.backup.json

# Allow profiles to be committed (team-shared)
!.claude/profiles/*.json
EOF
    success ".gitignore updated"
  fi
}

# Create default profile
create_default_profile() {
  info "Creating default profile..."

  cat > "$PROJECT_DIR/$CLAUDE_DIR/profiles/default.json" << 'EOF'
{
  "$schema": "https://claude-flow.dev/schemas/agent-profile.json",
  "version": "1.0.0",
  "name": "default",
  "description": "Default agent configuration - loads all available agents",
  "extends": null,

  "agents": {
    "include": [],
    "exclude": []
  },

  "context": {
    "maxAgents": 5,
    "topology": "mesh"
  },

  "metadata": {
    "author": "claude-flow-team",
    "created": "$(date +%Y-%m-%d)",
    "lastModified": "$(date +%Y-%m-%d)"
  }
}
EOF

  success "Default profile created"
}

# Create minimal profile
create_minimal_profile() {
  info "Creating minimal profile..."

  cat > "$PROJECT_DIR/$CLAUDE_DIR/profiles/minimal.json" << 'EOF'
{
  "$schema": "https://claude-flow.dev/schemas/agent-profile.json",
  "version": "1.0.0",
  "name": "minimal",
  "description": "Minimal agent set for simple projects",
  "extends": null,

  "agents": {
    "include": [
      "coder",
      "reviewer",
      "tester",
      "planner"
    ],

    "exclude": [
      "*-coordinator",
      "*-manager",
      "byzantine-*",
      "raft-*",
      "gossip-*",
      "quorum-*",
      "mesh-*",
      "hierarchical-*"
    ]
  },

  "context": {
    "maxAgents": 3,
    "topology": "sequential",
    "complexity": "low"
  },

  "metadata": {
    "author": "claude-flow-team",
    "created": "$(date +%Y-%m-%d)",
    "lastModified": "$(date +%Y-%m-%d)",
    "tags": ["minimal", "simple", "essential"]
  }
}
EOF

  success "Minimal profile created"
}

# Create README
create_readme() {
  info "Creating README..."

  cat > "$PROJECT_DIR/$CLAUDE_DIR/README-overlay.md" << 'EOF'
# Agent Overlay System

This project uses Claude Flow's Agent Overlay System for per-project agent customization.

## Directory Structure

```
.claude/
├── agents/              # Upstream agents (DO NOT MODIFY)
├── agents-custom/       # Your custom agents (not committed)
├── agents-override/     # Modified upstream agents (not committed)
└── profiles/            # Agent loading profiles (committed)
```

## Quick Start

### 1. List Available Profiles

```bash
ls .claude/profiles/
```

### 2. Activate a Profile

```bash
export CLAUDE_FLOW_PROFILE=minimal
```

### 3. Create Custom Agent

```bash
# Copy template
cp docs/templates/custom-agent-template.md .claude/agents-custom/my-agent.md

# Edit the file
# vim .claude/agents-custom/my-agent.md
```

### 4. Create Override

```bash
# Copy existing agent
cp .claude/agents/core/coder.md .claude/agents-override/coder.md

# Modify as needed
# vim .claude/agents-override/coder.md
```

## Available Profiles

- **default** - All available agents
- **minimal** - Essential agents only (coder, reviewer, tester, planner)

## Documentation

See [docs/AGENT-OVERLAY-SYSTEM.md](../../docs/AGENT-OVERLAY-SYSTEM.md) for complete documentation.

## Examples

See [docs/examples/](../../docs/examples/) for profile examples:
- Frontend React
- Backend Node.js
- Data Science
- Full-Stack

---

Setup completed: $(date)
EOF

  success "README created"
}

# Set git skip-worktree
set_git_skipworktree() {
  if git -C "$PROJECT_DIR" rev-parse --git-dir > /dev/null 2>&1; then
    info "Setting git skip-worktree for custom directories..."

    # Skip custom agents
    find "$PROJECT_DIR/$CLAUDE_DIR/agents-custom" -type f 2>/dev/null | while read -r file; do
      git -C "$PROJECT_DIR" update-index --skip-worktree "${file#$PROJECT_DIR/}" 2>/dev/null || true
    done

    # Skip overrides
    find "$PROJECT_DIR/$CLAUDE_DIR/agents-override" -type f 2>/dev/null | while read -r file; do
      git -C "$PROJECT_DIR" update-index --skip-worktree "${file#$PROJECT_DIR/}" 2>/dev/null || true
    done

    success "Git skip-worktree configured"
  else
    warning "Not a git repository, skipping git configuration"
  fi
}

# Copy example profiles
copy_examples() {
  info "Copying example profiles..."

  local examples_dir="$(dirname "$0")/../docs/examples"

  if [ -d "$examples_dir" ]; then
    cp "$examples_dir"/profile-*.json "$PROJECT_DIR/$CLAUDE_DIR/profiles/" 2>/dev/null || true
    success "Example profiles copied"
  else
    warning "Example profiles not found, skipping"
  fi
}

# Print summary
print_summary() {
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  success "Agent Overlay System setup complete!"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""
  echo "📁 Created directories:"
  echo "   - $PROJECT_DIR/$CLAUDE_DIR/agents-custom/"
  echo "   - $PROJECT_DIR/$CLAUDE_DIR/agents-override/"
  echo "   - $PROJECT_DIR/$CLAUDE_DIR/profiles/"
  echo ""
  echo "📝 Created profiles:"
  echo "   - default.json  (all agents)"
  echo "   - minimal.json  (essential only)"
  echo ""
  echo "📚 Next steps:"
  echo ""
  echo "   1. Review profiles:"
  echo "      ls $PROJECT_DIR/$CLAUDE_DIR/profiles/"
  echo ""
  echo "   2. Activate a profile:"
  echo "      export CLAUDE_FLOW_PROFILE=minimal"
  echo ""
  echo "   3. Create custom agent:"
  echo "      cp docs/templates/custom-agent-template.md $PROJECT_DIR/$CLAUDE_DIR/agents-custom/my-agent.md"
  echo ""
  echo "   4. Read documentation:"
  echo "      cat $PROJECT_DIR/$CLAUDE_DIR/README-overlay.md"
  echo ""
  echo "   5. Full docs:"
  echo "      docs/AGENT-OVERLAY-SYSTEM.md"
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

# Main execution
main() {
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "  Agent Overlay System Setup"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""
  info "Setting up in: $PROJECT_DIR"
  echo ""

  check_prerequisites
  create_directories
  update_gitignore
  create_default_profile
  create_minimal_profile
  create_readme
  copy_examples
  set_git_skipworktree
  print_summary
}

# Run main
main "$@"
