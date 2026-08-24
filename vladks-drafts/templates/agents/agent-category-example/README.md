# Agent Category Template

Template for creating a new category of related agents.

## Purpose

Use this template when you want to:
- Group related agents together
- Create domain-specific agent collections
- Organize vladks-specific agents by feature/domain

## Structure

```
agent-category-example/
├── README.md               # This file - category overview
├── category-agent-1.md     # First agent in category
└── category-agent-2.md     # Second agent in category
```

## Example: Data Processing Category

```bash
.claude/agents/data-processing/
├── README.md               # Category: Data Processing Agents
├── data-validator.md       # Validates data schemas
├── data-transformer.md     # Transforms data formats
└── data-analyzer.md        # Analyzes data patterns
```

### Category README Template

```markdown
# Data Processing Agents

Collection of agents specialized in data processing tasks.

## Agents in This Category

### data-validator
Validates data against schemas, ensuring data quality.

### data-transformer
Transforms data between formats (JSON, CSV, XML, etc.).

### data-analyzer
Analyzes data patterns, statistics, and anomalies.

## When to Use

Use these agents when working with data:
- ETL pipelines
- Data validation
- Format conversion
- Statistical analysis

## Coordination

These agents work together:
1. data-validator → validates input
2. data-transformer → transforms to target format
3. data-analyzer → analyzes results
```

## Creating Your Category

### 1. Choose Category Name

Use descriptive, domain-specific names:
- `data-processing/`
- `testing/`
- `documentation/`
- `deployment/`
- `vladks-custom/`

### 2. Create Directory

```bash
mkdir -p .claude/agents/your-category
```

### 3. Create Category README

```bash
cat > .claude/agents/your-category/README.md <<'EOF'
# Your Category Name

Brief description of category purpose.

## Agents
- agent1 - Brief description
- agent2 - Brief description

## Use Cases
- Use case 1
- Use case 2
EOF
```

### 4. Add Agents

Create agent markdown files in category directory (see agent-template.md).

### 5. Test Discovery

```bash
npx claude-flow agent list | grep your-category
```

Category appears in agent listings automatically.

## See Also

- `agent-template.md` - Complete agent structure
- `agent-override-example.md` - Overriding patterns
