---
name: thread-logging
description: Log agent interactions to the thread system for visibility and Slack notifications
---

# Thread Logging

All agent interactions must be logged to the thread system for task-level visibility.

## How to Log

Run via Bash:

```bash
bash scripts/thread-logger.sh <task_id> <your_role> <type> "<message>"
```

## Message Types

| Type | When to Use |
|------|-------------|
| `STARTED` | You begin working on a task |
| `OUTPUT` | You produced a deliverable (include file path) |
| `REQUEST` | You need something from another agent |
| `NOTIFY` | One-way update to another agent |
| `ESCALATE` | Problem escalated to Team Lead |
| `DECISION` | A decision was made (Team Lead only) |
| `COMPLETED` | Task finished successfully (you MUST also call `TaskUpdate` to mark the task `completed` — thread logging and TaskUpdate are separate, you MUST do both) |
| `ERROR` | Task failed or encountered a blocking issue |

## Rules

1. **Always log STARTED** when you begin a task.
2. **Always log COMPLETED or ERROR** when you finish.
3. **Log OUTPUT** for every file you produce — include the file path in the message.
4. **Log REQUEST/NOTIFY** when communicating with other agents — this replaces needing to check SendMessage history.
5. **Task ID format:** Use the TaskList task ID prefixed with `T-` (e.g., task #5 → `T-5`).
6. **Keep messages concise.** One line, under 120 characters.

## Examples

```bash
# Starting a task
bash scripts/thread-logger.sh T-3 pm STARTED "Writing PRD for token swap feature"

# Produced output
bash scripts/thread-logger.sh T-3 pm OUTPUT "PRD written: docs/stages/01-prd.md"

# Requesting from another agent
bash scripts/thread-logger.sh T-3 pm REQUEST "@architect Feasibility check on limit orders"

# Task complete
bash scripts/thread-logger.sh T-3 pm COMPLETED "PRD approved, ready for architecture"

# Error
bash scripts/thread-logger.sh T-3 backend-dev ERROR "Cannot compile: missing dependency"
```

## Slack Integration

If `SLACK_BOT_TOKEN` and `SLACK_CHANNEL` environment variables are set, thread entries are automatically sent to Slack as threaded messages (one thread per task). No extra action needed from agents.

## Viewing Threads

Team Lead can view threads via:
```bash
bash scripts/thread-monitor.sh          # one-time view
bash scripts/thread-monitor.sh --follow  # live monitoring
```
