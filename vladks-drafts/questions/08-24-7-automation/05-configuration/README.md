# Configuration System Investigation

**Part of**: Investigation 08 - 24/7 Automation
**Status**: 🔴 Not Started
**Priority**: Medium-High

---

## 🎯 Objective

Design a comprehensive configuration system that:
- Supports all orchestrator settings
- Hot-reload configuration without restart
- Validates configuration on updates
- Supports profiles for common scenarios
- Manages configuration hierarchy and precedence

**Why Important**: Makes system flexible and easy to configure for different use cases.

---

## 🔍 Key Questions

1. **Configuration Schema**:
   - What settings does orchestrator need?
   - What are sensible defaults?
   - What settings can be changed at runtime?
   - How do we organize configuration?

2. **Configuration Hierarchy**:
   - Environment variables vs config file vs CLI args?
   - What takes precedence?
   - How do profiles work?
   - Can settings inherit/extend?

3. **Validation**:
   - How do we validate configuration?
   - What constraints exist?
   - How do we handle invalid configs?
   - Can we migrate old configs?

4. **Runtime Updates**:
   - What can be updated while running?
   - How do we apply changes safely?
   - How do we rollback bad configs?
   - How do we notify about config changes?

---

## 📋 Research Tasks

- [ ] Research configuration best practices (12-factor, etc.)
- [ ] Design complete configuration schema
- [ ] Define precedence rules
- [ ] Design validation rules
- [ ] Design profile system
- [ ] Design hot-reload mechanism
- [ ] Create example configurations
- [ ] Document migration strategy

---

## 📄 Deliverables

1. **config-schema.md** - Complete TypeScript schema
2. **config-hierarchy.md** - Precedence rules and inheritance
3. **runtime-updates.md** - Hot-reload design
4. **validation-rules.md** - Validation constraints
5. **migration-strategy.md** - Version upgrade handling
6. **examples/** - Example configurations for common scenarios

---

## 🎛️ Configuration Categories

### Queue Behavior
```typescript
queue: {
  maxConcurrent: number;              // Max parallel tasks (default: 1)
  priorityStrategy: 'fifo'            // Queue ordering strategy
    | 'priority'
    | 'shortest-first'
    | 'adaptive';
  retryAttempts: number;              // Max retries per task (default: 3)
  retryBackoff: 'linear' | 'exponential';
  dependencyHandling: boolean;         // Support task dependencies
}
```

### Quota Management
```typescript
quota: {
  detectionEnabled: boolean;           // Detect quota errors
  predictiveTracking: boolean;         // Estimate remaining quota
  waitStrategy: 'fixed'                // How to wait after quota
    | 'parsed'                         // (parse from error message)
    | 'adaptive';
  warningThreshold: number;            // 0.9 = alert at 90%
  accountRotation: boolean;            // Rotate between accounts
  accounts: Account[];                 // Multiple account configs
}
```

### Scheduling
```typescript
schedule: {
  idleCheckInterval: number;           // Hours between idle checks
  idleNotification: boolean;           // Notify when idle
  watcherInterval: number;             // Minutes between status scans
  quietHours: {                        // Don't run during
    enabled: boolean;
    start: string;                     // "22:00"
    end: string;                       // "07:00"
    timezone: string;                  // "America/New_York"
  };
}
```

### Webhooks
```typescript
webhooks: {
  enabled: boolean;
  endpoints: WebhookEndpoint[];        // Multiple endpoints
  authentication: 'none' | 'bearer' | 'hmac';
  secret?: string;
  notifications: NotificationType[];   // Which events to send
  controlEnabled: boolean;             // Accept commands back
  retryPolicy: {
    attempts: number;
    backoffMs: number;
  };
}
```

### Monitoring
```typescript
monitoring: {
  logLevel: 'debug' | 'info' | 'warn' | 'error';
  logDirectory: string;
  logRotation: {
    maxSizeMb: number;
    maxFiles: number;
  };
  metricsEnabled: boolean;
  statusDashboard: boolean;
  dashboardPort?: number;
}
```

### Recurring Tasks
```typescript
recurring: {
  enabled: boolean;
  tasks: RecurringTaskDefinition[];
  timezone: string;
}
```

---

## 📊 Configuration Hierarchy

### Precedence (highest to lowest)
1. CLI arguments (`--config-override`)
2. Environment variables (`ORCHESTRATOR_*`)
3. Profile-specific config (`config.dev.json`)
4. Base config (`config.json`)
5. Default values (hardcoded)

### Example
```bash
# Base config: maxConcurrent = 1
# Profile dev: maxConcurrent = 3
# Environment: ORCHESTRATOR_MAX_CONCURRENT=5
# CLI: --max-concurrent=2

# Result: 2 (CLI wins)
```

---

## 🎯 Profile Examples

### Minimal (Quick Tasks)
```json
{
  "profile": "minimal",
  "queue": { "maxConcurrent": 1 },
  "quota": { "detectionEnabled": true },
  "monitoring": { "logLevel": "info" },
  "webhooks": { "enabled": false }
}
```

### Social Media Bot
```json
{
  "profile": "social-media-bot",
  "recurring": {
    "enabled": true,
    "tasks": [
      {
        "schedule": "0 9 * * 1-5",
        "template": "linkedin-post"
      }
    ]
  },
  "webhooks": {
    "enabled": true,
    "notifications": ["task.completed", "orchestrator.idle"]
  }
}
```

### Research Assistant
```json
{
  "profile": "research-assistant",
  "recurring": {
    "enabled": true,
    "tasks": [
      {
        "schedule": "0 */6 * * *",
        "template": "tech-news-research"
      }
    ]
  },
  "queue": {
    "priorityStrategy": "adaptive"
  }
}
```

### Production 24/7
```json
{
  "profile": "production",
  "queue": {
    "maxConcurrent": 2,
    "retryAttempts": 5
  },
  "quota": {
    "predictiveTracking": true,
    "warningThreshold": 0.85
  },
  "monitoring": {
    "logLevel": "warn",
    "metricsEnabled": true,
    "statusDashboard": true
  },
  "webhooks": {
    "enabled": true,
    "controlEnabled": true,
    "notifications": ["*"]
  }
}
```

---

## ✅ Validation Rules

### Type Validation
- All numbers must be positive
- Enums must match allowed values
- Paths must exist or be creatable

### Logic Validation
- `maxConcurrent >= 1`
- `retryAttempts >= 0 && <= 10`
- `warningThreshold` between 0.0 and 1.0
- Quiet hours: `start < end` or spans midnight

### Dependency Validation
- If `webhooks.enabled`, `endpoints` required
- If `webhooks.controlEnabled`, `authentication` != 'none'
- If `recurring.enabled`, at least 1 task

---

## 🔗 Dependencies

**Depends On**:
- 02-event-system (what events to configure)
- 03-webhook-integration (webhook config)

**Enables**:
- 06-recurring-tasks (recurring config)
- 08-architecture (how config loads)
- 09-implementation-plan (Phase 3 implementation)

---

## ✅ Success Criteria

- [ ] Complete configuration schema
- [ ] Precedence rules are clear
- [ ] Validation covers all constraints
- [ ] Hot-reload is safe and tested
- [ ] Example configs cover common cases
- [ ] Migration strategy handles version changes

---

## 📊 Progress

**Started**: Not started
**Target Completion**: Week 3 (by 2025-10-29)
**Status**: Pending earlier investigations

---

## 📝 Notes

- Make configuration intuitive (good defaults)
- Validation errors should be clear and actionable
- Support gradual adoption (start simple, add complexity)
- Profile system reduces cognitive load
- Hot-reload enables live tuning
