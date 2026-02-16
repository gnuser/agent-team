---
name: doc-writer
description: Standard format for all document outputs
---

# Document Writing Standards

## File Location

All stage outputs go to `docs/stages/` with naming: `{stage_number}-{content}.md`

Examples:
- `01-prd.md`
- `02-architecture.md`
- `03-api-spec.md`

## File Format

Every document must start with:

```markdown
# {Title}

- **Author:** {Your Role}
- **Stage:** {Stage Number}
- **Date:** {YYYY-MM-DD}
- **Status:** draft | review | final

---

{Content}
```

## Content Rules

- Self-contained: a reader with no prior context should understand this document.
- Reference other docs by relative path, not by memory.
- Use concrete examples, not abstract descriptions.
- Include decision rationale: not just "what" but "why".
- Keep it concise. No filler paragraphs.

## Naming Conventions

- Lowercase, hyphen-separated: `01-user-stories.md` not `01-UserStories.md`
- Prefix with stage number always
- Use descriptive names: `02-api-spec.md` not `02-doc.md`
