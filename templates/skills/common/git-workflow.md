---
name: git-workflow
description: Git branching, commit, and merge conventions
---

# Git Workflow

## Branch Naming

```
stage/{stage_number}/{role}
```

Examples:
- `stage/2/architect`
- `stage/3/backend-dev`
- `stage/3/frontend-dev`

## Commit Messages

```
[{role}] short description of what changed
```

Examples:
- `[architect] initialize monorepo structure`
- `[backend-dev] implement user authentication API`
- `[smart-contract-dev] add ERC-20 token contract`

## Commit Rules

- Commit after every completed Task.
- Each commit should be atomic: one logical change per commit.
- Never commit broken code. Run lint/test before committing.
- Never commit secrets, keys, or credentials.

## Merge Rules

- Do NOT push to main directly.
- Team Lead merges branches at stage completion.
- If your work depends on another agent's branch, coordinate via SendMessage before merging.

## Conflict Prevention

- Only modify files within your ownership boundary.
- If you need to modify a file outside your boundary, send a request via SendMessage to the file owner first.
