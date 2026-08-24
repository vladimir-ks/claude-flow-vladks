# vladks/ - Production Enhancements

## Purpose
This directory contains **FINISHED, TESTED, and DOCUMENTED** enhancements to claude-flow for vladks fork.

## Rules for Working Here

### 1. Quality Standards
- ✅ All code must be tested and working
- ✅ All features must be documented
- ✅ All changes must follow upstream compatibility guidelines
- ✅ No experimental or draft code

### 2. Directory Structure
```
vladks/
├── agents/          # Custom agent definitions (ready for use)
├── features/        # Implemented enhancements (production-ready)
├── docs/            # Final documentation (complete)
├── CLAUDE.md        # This file
└── README.md        # Index of all enhancements
```

### 3. When to Add Files Here
Move files from `vladks-drafts/` to `vladks/` ONLY when:
- Testing is complete and passing
- Documentation is finished
- Feature is ready for daily use
- You've verified it works with current upstream version

### 4. File Organization

#### agents/
- One agent per file: `agent-name.md`
- Follow upstream agent format (see `.claude/agents/` for examples)
- Include description, tools, and examples
- Document integration points with upstream

#### features/
- Group related files in subdirectories
- Include README.md explaining the feature
- Document dependencies on upstream code
- Provide examples of usage

#### docs/
- User-facing documentation
- Integration guides
- API documentation
- Troubleshooting guides

### 5. Upstream Compatibility
- **NEVER modify upstream files directly** (src/, .claude/agents/, etc.)
- Design features to work alongside upstream, not replace it
- Document which upstream version you're compatible with
- Test with upstream updates before merging

### 6. Git Workflow
Files in `vladks/` are **synced to GitHub** as part of your fork:
- Commit finished work here
- Push to vladimir-ks/claude-flow-vladks
- This becomes your public fork enhancements

### 7. Naming Conventions
- Agents: `vladks-[purpose].md` (e.g., `vladks-installer.md`)
- Features: `[feature-name]/` subdirectory
- Docs: `[topic].md` (e.g., `local-installation.md`)

## Integration with Root CLAUDE.md
This file is referenced by root `/CLAUDE.md` via:
```markdown
@vladks/README.md
```

See `vladks/README.md` for complete index of all enhancements.

## Moving from Draft to Production
When moving from `vladks-drafts/` to `vladks/`:

1. **Verify completeness**:
   - Run tests
   - Check documentation
   - Test integration
   - Verify examples work

2. **Move files**:
   ```bash
   # Example: Moving finished agent
   mv vladks-drafts/experiments/my-agent.md vladks/agents/vladks-my-agent.md
   ```

3. **Update READMEs**:
   - Remove from `vladks-drafts/README.md`
   - Add to `vladks/README.md`

4. **Commit**:
   ```bash
   git add vladks/
   git commit -m "feat: add [feature-name] to production"
   git push origin main
   ```

## Questions or Issues?
Document in `vladks-drafts/questions/` first, implement in `vladks-drafts/`, then move here when ready.
