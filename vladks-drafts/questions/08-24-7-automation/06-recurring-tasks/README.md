# Recurring Tasks Investigation

**Part of**: Investigation 08 - 24/7 Automation
**Status**: 🔴 Not Started
**Priority**: Medium

---

## 🎯 Objective

Design a flexible recurring task system that:
- Schedules tasks using cron expressions
- Supports task templates for reusability
- Handles common automation scenarios
- Manages task dependencies
- Integrates with main task queue

**Why Important**: Enables powerful automation patterns like social media bots, research assistants, and maintenance tasks.

---

## 🔍 Key Questions

1. **Scheduling**:
   - How to parse and execute cron expressions?
   - How to handle timezone differences?
   - What happens if previous task still running?
   - How to handle missed schedules (system down)?

2. **Task Templates**:
   - How to define reusable task templates?
   - How to pass variables to templates?
   - How to compose templates?
   - How to version templates?

3. **Common Use Cases**:
   - Social media automation (daily posts)
   - Research monitoring (hourly news)
   - Code maintenance (weekly cleanup)
   - Report generation (monthly summaries)
   - What other patterns exist?

4. **Integration**:
   - How do recurring tasks enter main queue?
   - How to prioritize recurring vs one-off tasks?
   - Can recurring tasks have dependencies?
   - How to disable/enable recurring tasks?

---

## 📋 Research Tasks

- [ ] Research cron libraries (node-cron, cron-parser)
- [ ] Design task template system
- [ ] Design variable substitution
- [ ] Identify common automation patterns
- [ ] Design recurring task scheduler
- [ ] Design missed schedule handling
- [ ] Create example recurring tasks
- [ ] Document integration with queue

---

## 📄 Deliverables

1. **recurring-architecture.md** - Complete system design
2. **cron-integration.md** - Cron expression support
3. **template-system.md** - Task template design
4. **use-cases.md** - Common automation scenarios
5. **examples/** - Example recurring tasks

---

## 📅 Recurring Task Examples

### Social Media Bot (LinkedIn Posts)
```json
{
  "id": "linkedin-daily-post",
  "name": "Daily LinkedIn Tech Post",
  "schedule": "0 9 * * 1-5",
  "timezone": "America/New_York",
  "template": "linkedin-post-template",
  "variables": {
    "topic": "AI and Machine Learning",
    "tone": "professional",
    "length": "medium",
    "sources": "daily-tech-news.results"
  },
  "dependencies": ["daily-tech-news"],
  "enabled": true
}
```

### Research Assistant (Tech News)
```json
{
  "id": "tech-news-monitor",
  "name": "Hourly Tech News Monitoring",
  "schedule": "0 * * * *",
  "template": "research-template",
  "variables": {
    "topic": "AI, ML, and LLMs",
    "sources": [
      "HackerNews",
      "ArXiv",
      "GitHub Trending",
      "Reddit r/MachineLearning"
    ],
    "summarize": true,
    "saveResults": true
  },
  "enabled": true
}
```

### Code Maintenance (Weekly Cleanup)
```json
{
  "id": "weekly-code-cleanup",
  "name": "Weekly Code Maintenance",
  "schedule": "0 2 * * 0",
  "template": "code-maintenance-template",
  "variables": {
    "tasks": [
      "update dependencies",
      "run linter",
      "fix security issues",
      "optimize imports",
      "remove dead code"
    ],
    "createPR": true,
    "assignTo": "@maintainer"
  },
  "enabled": true
}
```

### Report Generator (Monthly Summary)
```json
{
  "id": "monthly-report",
  "name": "Monthly Activity Report",
  "schedule": "0 0 1 * *",
  "template": "report-template",
  "variables": {
    "period": "last-month",
    "metrics": [
      "tasks-completed",
      "quota-usage",
      "success-rate",
      "cost-analysis"
    ],
    "format": "markdown",
    "notify": ["email", "slack"]
  },
  "enabled": true
}
```

---

## 🎨 Task Template System

### Template Definition
```typescript
interface TaskTemplate {
  id: string;
  name: string;
  description: string;
  version: string;

  // Base task definition
  type: 'swarm' | 'hive';
  objective: string;                   // Can use {{variables}}
  maxAgents: number;
  timeout: number;

  // Variables with defaults
  variables: {
    [key: string]: {
      type: 'string' | 'number' | 'boolean' | 'array';
      default?: any;
      required: boolean;
      description: string;
    };
  };

  // Pre/post processing
  preProcess?: string;                 // Script to run before
  postProcess?: string;                // Script to run after

  // Dependencies on other templates
  dependencies?: string[];
}
```

### Example Template
```json
{
  "id": "linkedin-post-template",
  "name": "LinkedIn Post Generator",
  "description": "Generates a professional LinkedIn post",
  "version": "1.0.0",

  "type": "hive",
  "objective": "Create a {{tone}} LinkedIn post about {{topic}}. Post should be {{length}} length. Use information from {{sources}}.",
  "maxAgents": 4,
  "timeout": 15,

  "variables": {
    "topic": {
      "type": "string",
      "required": true,
      "description": "Topic for the post"
    },
    "tone": {
      "type": "string",
      "default": "professional",
      "description": "professional, casual, or technical"
    },
    "length": {
      "type": "string",
      "default": "medium",
      "description": "short, medium, or long"
    },
    "sources": {
      "type": "string",
      "description": "Data source or previous task result"
    }
  },

  "postProcess": "./scripts/post-to-linkedin.sh"
}
```

---

## ⚙️ Scheduler Design

### Core Loop
```typescript
class RecurringScheduler {
  async start() {
    // Parse all cron expressions
    const jobs = this.config.recurring.tasks.map(task => ({
      task,
      cron: cron.schedule(task.schedule, () => this.executeTask(task))
    }));

    // Handle missed schedules on startup
    await this.handleMissedSchedules();
  }

  async executeTask(recurringTask: RecurringTaskDefinition) {
    // 1. Check if previous instance still running
    if (this.isRunning(recurringTask.id)) {
      if (recurringTask.skipIfRunning) {
        return; // Skip this execution
      } else {
        await this.waitForCompletion(recurringTask.id);
      }
    }

    // 2. Resolve template and variables
    const task = await this.resolveTemplate(recurringTask);

    // 3. Add to main queue
    await this.orchestrator.addTask(task);
  }

  async handleMissedSchedules() {
    // Check for schedules that should have run while system was down
    // Decide whether to execute immediately or skip
  }
}
```

---

## 🔗 Dependencies

**Depends On**:
- 05-configuration (recurring config schema)
- 01-understanding (task queue mechanics)

**Enables**:
- 08-architecture (scheduler integration)
- 09-implementation-plan (Phase 6 implementation)

---

## ✅ Success Criteria

- [ ] Cron expression parsing works correctly
- [ ] Task template system is flexible
- [ ] Variable substitution works
- [ ] Example use cases cover common patterns
- [ ] Integration with queue is seamless
- [ ] Missed schedule handling is clear

---

## 📊 Progress

**Started**: Not started
**Target Completion**: Week 4 (by 2025-11-05)
**Status**: Pending configuration system

---

## 📝 Notes

- Make templates reusable across projects
- Support template marketplace (share templates)
- Consider conditional execution (if/then logic)
- Template versioning enables safe updates
- Integration with external data sources (APIs, databases)
