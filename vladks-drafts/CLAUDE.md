# vladks-drafts/ - Research & Development Workspace

## Purpose
This directory is your **EXPERIMENTATION and RESEARCH workspace**. All work-in-progress, investigations, and draft implementations go here.

## 🔒 Important: Local Git Only
Files in `vladks-drafts/` are:
- ✅ Tracked by git locally (you can commit, branch, diff)
- ✅ Version controlled on your machine
- ❌ **NOT synced to GitHub** (excluded via .git/info/exclude)
- ❌ **NOT pushed to your fork** (stays private)

This gives you full version control locally without polluting your public fork with WIP.

---

## Rules for Working Here

### 1. Freedom to Experiment
- ✅ Try anything - it's safe to break things
- ✅ Incomplete code is fine
- ✅ Draft documentation is encouraged
- ✅ Questions without answers are welcome
- ❌ No pressure for production quality

### 2. Directory Structure
```
vladks-drafts/
├── questions/       # Investigations & open questions
├── research/        # Investigation findings & documentation
├── experiments/     # Test implementations & prototypes
├── ideas/           # Enhancement proposals & brainstorming
├── CLAUDE.md        # This file
└── README.md        # WIP index
```

### 3. Workflow Pattern

#### Step 1: Question
Create investigation directory:
```bash
vladks-drafts/questions/01-topic-name/
├── README.md        # What you're investigating
├── notes.md         # Findings and thoughts
└── test-results.md  # Testing outcomes
```

#### Step 2: Research
Document findings:
```bash
vladks-drafts/research/
├── topic-analysis.md
└── how-it-works.md
```

#### Step 3: Experiment
Build prototypes:
```bash
vladks-drafts/experiments/
├── prototype-agent.md
├── test-feature/
└── proof-of-concept.js
```

#### Step 4: Finalize
When ready, move to `vladks/`:
```bash
# Testing complete? Documentation finished?
mv vladks-drafts/experiments/my-agent.md vladks/agents/
git add vladks/agents/my-agent.md
git commit -m "feat: add my-agent to production"
```

### 4. Organization Guidelines

#### questions/
- Number sequentially: `01-topic/`, `02-topic/`
- Each question gets its own directory
- Include README.md explaining the investigation
- Document progress and findings
- Link to related research/experiments

#### research/
- Investigation results
- Documentation from code analysis
- System understanding documents
- Architecture diagrams
- Reference materials

#### experiments/
- Prototype implementations
- Test code
- Proof-of-concepts
- Draft agents
- Feature mockups

#### ideas/
- Enhancement proposals
- Feature suggestions
- Architecture improvements
- Workflow optimizations

### 5. File Naming
- Questions: `NN-descriptive-name/` (e.g., `01-local-build-installation/`)
- Research: `descriptive-title.md` (e.g., `hooks-system-explained.md`)
- Experiments: `prototype-name/` or `test-name.md`
- Ideas: `proposal-name.md`

### 6. Git Workflow (Local Only)
```bash
# Commit locally for version control
git add vladks-drafts/
git commit -m "wip: investigating local builds"

# Create branches for different investigations
git checkout -b investigation/local-builds
# Work in vladks-drafts/
git commit -m "wip: findings on npm link"

# Merge back when done
git checkout main
git merge investigation/local-builds

# Push to GitHub - vladks-drafts/ is excluded!
git push origin main  # Only vladks/ syncs, drafts stay local
```

### 7. When to Move to vladks/
Move files from `vladks-drafts/` → `vladks/` when:
- ✅ Investigation complete
- ✅ Implementation tested and working
- ✅ Documentation finished
- ✅ Ready for daily use
- ✅ Verified compatibility with upstream

### 8. Referencing Upstream Code
When investigating upstream code:
- Read from `.claude/agents/`, `src/`, etc.
- Document findings in `research/`
- **Never modify upstream files**
- Note which version you're analyzing

---

## Integration with Root CLAUDE.md
This file is referenced by root `/CLAUDE.md` via:
```markdown
@vladks-drafts/README.md
```

See `vladks-drafts/README.md` for complete index of current work.

---

## Current Investigations

See `vladks-drafts/README.md` for:
- Active questions being investigated
- Research in progress
- Experiments running
- Ideas being evaluated

---

## Tips for Success

### Starting New Investigation
```bash
# 1. Create question directory
mkdir -p vladks-drafts/questions/01-my-question

# 2. Create README explaining what you're investigating
cat > vladks-drafts/questions/01-my-question/README.md <<EOF
# Investigation: My Question

## Goal
What I'm trying to understand or achieve.

## Status
🟡 In Progress

## Progress
- [ ] Read relevant upstream code
- [ ] Document findings
- [ ] Test approach
- [ ] Create prototype
EOF

# 3. Commit to track progress
git add vladks-drafts/
git commit -m "wip: start investigating my question"
```

### Documenting Findings
- Write as you learn (don't wait)
- Include code snippets from upstream (for reference)
- Document dead ends (saves time later)
- Link related questions/research

### Safe Experimentation
```bash
# Try things in experiments/ - it's safe!
cd vladks-drafts/experiments/

# Break things, that's the point
# Commit working states so you can rollback

# When something works, document it in research/
```

---

## Common Patterns

### Pattern 1: Understanding Upstream Feature
```
1. questions/NN-understand-feature/
   └── README.md (what I want to understand)

2. research/feature-explained.md
   └── Document how it works

3. experiments/test-feature/
   └── Try using it

4. → Move to vladks/docs/ when done
```

### Pattern 2: Building New Feature
```
1. ideas/new-feature-proposal.md
   └── Describe what I want

2. questions/NN-how-to-implement/
   └── Research implementation approach

3. experiments/prototype-feature/
   └── Build it

4. research/feature-design.md
   └── Document final design

5. → Move to vladks/features/ when done
```

### Pattern 3: Creating Custom Agent
```
1. questions/NN-agent-requirements/
   └── What should agent do?

2. experiments/draft-agent.md
   └── Write draft version

3. Test it with: npx claude-flow@alpha swarm "test my agent"

4. → Move to vladks/agents/ when working
```

---

## Questions or Stuck?
That's what this directory is for! Create a question directory and document:
- What you're trying to do
- What you've tried
- Where you're stuck
- What you've learned

The act of documenting often helps find solutions.

---

**Remember**: This directory is PRIVATE and LOCAL. Experiment freely!
