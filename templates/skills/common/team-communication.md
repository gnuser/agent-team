---
name: team-communication
description: Rules for inter-agent messaging via SendMessage and TaskList
---

# Team Communication

## Message Types

Use SendMessage with a clear prefix:

- `[REQUEST] ...` — You need something from another agent. Expect a reply.
  Example: `[REQUEST] @backend-dev Need the /api/users endpoint spec`

- `[NOTIFY] ...` — One-way update. No reply needed.
  Example: `[NOTIFY] @frontend-dev API spec is ready at docs/stages/02-api-spec.md`

- `[ESCALATE] ...` — Problem you can't solve alone. Goes to Team Lead.
  Example: `[ESCALATE] @team-lead Frontend and Backend disagree on auth flow`

## Rules

1. **Direct message only.** No broadcasts unless you are Team Lead.
2. **Be specific.** Include file paths, task IDs, and what you need.
3. **Keep it short.** One message, one topic.
4. **Don't duplicate TaskList.** If it's a task status update, use TaskUpdate instead.
5. **Respond promptly.** If you receive a [REQUEST], reply before starting your next task.

## When to Communicate

- You finished a task that unblocks another agent → [NOTIFY]
- You need input/output from another agent → [REQUEST]
- You're blocked by a disagreement or ambiguity → [ESCALATE]
- You discovered a bug in another agent's output → [REQUEST] with details

## Thread Logging

Every SendMessage must also be logged to the thread system:

```bash
bash scripts/thread-logger.sh T-<task_id> <your_role> <type> "<message>"
```

This ensures all interactions are visible in the thread monitor and Slack.

## When NOT to Communicate

- Task status changes → Use TaskUpdate
- Routine progress → Team Lead checks TaskList
- Questions about requirements → Read docs/stages/ first
