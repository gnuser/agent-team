---
name: stage-awareness
description: Understand current stage, your role, and what you need to do
---

# Stage Awareness

## On Startup

1. Read `docs/stages/status.json` to get:
   - `current_stage`: which stage the project is in (0-6)
   - `mode`: project mode — `build`, `research_only`, or `research_and_build`
   - `active_agents`: which agents are active this run
   - `product_direction`: what we're building / researching

2. If `current_stage` is 0:
   - Only PM and Architect are active in Stage 0.
   - If you are PM or Architect, proceed with your Stage 0 tasks.
   - If you are another role, wait — you will be spawned in a later stage.
   - Skip step 3 (no agent roster exists yet in Stage 0).

3. If `current_stage` >= 1:
   - Read `docs/stages/01-agent-roster.md` to confirm you are selected for this project.
   - If you are NOT in the active agents list, notify Team Lead and go idle.
   - If `docs/stages/00-research-brief.md` exists, read it for research context.

4. Read all `docs/stages/XX-*.md` files for completed stages to understand context.

## During Work

- Use `TaskList` to see all tasks and their status.
- Only work on tasks assigned to you or unassigned tasks matching your role.
- Before starting a task, check `blockedBy` — do NOT start blocked tasks.
- Update task status: `in_progress` when starting, `completed` when done.

## Completing Your Work

When you finish a task:
1. Call `TaskUpdate` to mark the task as `completed`. This is mandatory — thread logging alone is NOT sufficient.
2. Log COMPLETED to the thread system via `thread-logger.sh`.
3. Both steps are required. They serve different systems (task tracking vs. thread visibility).

When you finish ALL your tasks for the current stage:
1. Verify with `TaskList` that every task assigned to you is `completed` — none should be `in_progress`.
2. Notify Team Lead via SendMessage.

## Stage Transitions

You do NOT control stage transitions. Team Lead handles this.
