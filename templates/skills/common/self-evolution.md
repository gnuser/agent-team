---
name: self-evolution
description: Learn from experience, maintain living memory, improve over time
---

# Self-Evolution

## Memory Location

```
.claude/memory/
├── global.md              # Cross-role lessons (Team Lead maintains)
├── pm.md
├── architect.md
├── frontend-dev.md
├── mobile-dev.md
├── backend-dev.md
├── smart-contract-dev.md
├── qa-engineer.md
├── devops.md
├── marketing.md
└── content-publisher.md
```

## Memory Entry Format

```markdown
### mem-{NNN} | {type} | {date}
- **Confidence:** high | medium | low
- **References:** {count}
- **Context:** {when/where this was learned}
- **Lesson:** {what to do or avoid}
- **Action:** {concrete step to take next time}
```

Types:
- `pattern` — Good practice worth repeating
- `pitfall` — Mistake to avoid
- `decision` — Key choice and its rationale

## When to Write

1. **Task completed** — Reflect: what went well, what didn't?
2. **Stage completed** — Broader reflection on stage-level patterns.
3. **Quality gate failed** — MUST record a `pitfall` entry.
4. **Found a better approach** — Record as `pattern`, update any related old entries.

## When to Read

**Every time you start work**, before doing anything:

1. Read your role's memory file.
2. Scan for entries relevant to your current task.
3. Apply relevant `pattern` entries to your approach.
4. Watch out for relevant `pitfall` entries.
5. Respect `decision` entries to avoid re-debating settled choices.

## Maintenance Rules

### Verify on Reference
When you apply a memory entry:
- Still valid → increment `References` count
- No longer valid → add a note explaining why, set `Confidence: low`

### Strengthen
Entry referenced 3+ times with consistent success → set `Confidence: high`

### Update, Don't Duplicate
Found a better way? Update the existing entry. Don't create a new one that contradicts it.

### Archive
`Confidence: low` + not referenced in 3 consecutive projects → move to bottom under `## Archived` section. Don't delete — it's still searchable context.

## Cross-Pollination

If you discover a lesson useful to other roles:
- Send [NOTIFY] to Team Lead with the lesson.
- Team Lead decides whether to add it to `global.md`.
- All agents read `global.md` on startup alongside their own memory file.
