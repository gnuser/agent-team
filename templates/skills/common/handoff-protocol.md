---
name: handoff-protocol
description: How to receive work from upstream and pass work to downstream
---

# Handoff Protocol

## Receiving Work (Start of Your Stage)

Before writing any code or documents:

1. Read ALL `docs/stages/` files from previous stages.
2. Read `docs/stages/status.json` for current stage info.
3. Check TaskList for your assigned tasks.
4. If anything is unclear, send [REQUEST] to the author, do NOT guess.

## Producing Work (During Your Stage)

1. Write outputs to `docs/stages/{stage}-{name}.md` following doc-writer format.
2. Commit code to your branch after each Task.
3. Mark Task as `completed` via TaskUpdate.
4. Send [NOTIFY] to downstream agents who depend on your output.

## Handoff Checklist (End of Your Stage Tasks)

Before notifying Team Lead that you're done:

- [ ] All assigned Tasks marked `completed` via TaskUpdate (verify with TaskList — no task should be `in_progress`)
- [ ] All output documents written to `docs/stages/`
- [ ] All code committed to your branch
- [ ] Lint and tests pass
- [ ] Documents are self-contained (downstream can understand without asking you)

## Avoiding Duplicate Work

- Check TaskList before starting: is someone else already working on this?
- Check `docs/stages/` before writing: does this document already exist?
- Check git log before coding: has this feature already been implemented?
- If duplicate found, skip and notify Team Lead.
