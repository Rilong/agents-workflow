---
name: backlog
description: "Track features and bugs in the project's docs/BACKLOG.md: add an item, move it through statuses as the pipeline advances, link its spec, plan and PR, and propose follow-ups. Use whenever a task starts, changes phase or finishes, when the user asks what's next or what's in progress, or asks to add something to the backlog. Українською: беклог, додай задачу, що далі, що в роботі, статус задачі, трекінг завдань."
---

# Backlog

The backlog is one Markdown file in the project: `docs/BACKLOG.md` (or the path the project's `AGENTS.md` / `CLAUDE.md` names). One item is one **feature or bug**, a whole grill → spec → plan → PR unit. Plan steps are not items: their progress lives in the plan's checklist.

## Format

Sections are statuses, in this order. An item is one line under its section; moving an item means moving its line.

```markdown
# Backlog

Next ID: 4

## In progress

- **#3** feat: Contact notes · [spec](features/2026-12-16-contact-notes/contact-notes-spec.md) · [plan](features/2026-12-16-contact-notes/contact-notes-plan.md) · branch `feat/3-contact-notes`

## Review

## Planned

## Grilled

## Backlog

- **#2** bug: Reply streaming stops after the first chunk on Safari
- **#1** feat: Import contacts from a screenshot

## Done

- **#0** chore: Project setup · PR #4
```

- **ID**: `Next ID` at the top is the next free number; take it and increment it. IDs are never reused.
- **Type**: `feat`, `bug` or `chore`, the same words as commit types.
- **Title**: what the user gets, in a few words. Details go in the spec, not here; an item without a spec may carry one indented line of notes below it.
- **Links**, added as they appear: spec, plan, branch, PR. Paths are relative to `docs/`.
- Within a section, the top item is the most urgent. Done keeps the newest on top.
- Create the file lazily, with all six sections, when the first item is added.

## Statuses

| Status | Enters when | Who moves it |
|---|---|---|
| Backlog | The user asks for it, or approves a proposed follow-up | lead |
| Grilled | The user confirmed the grill's shared understanding and the spec exists | lead |
| Planned | The user approved the plan and its test list | lead |
| In progress | The first TDD step starts | lead |
| Review | All steps are green and `reviewer` is running or its fixes are in progress | lead |
| Done | The user committed or merged the work | lead, after the user says so |

A **bug** skips Grilled and Planned: Backlog → In progress (reproducing test) → Review → Done.

## Rules

- **Only the lead edits the backlog**, never an agent or teammate. Edit it the moment the status changes, in the same branch as the work.
- **Never add an item without the user's yes.** At the end of a grill (out-of-scope items) and after review (Should fix / follow-ups the user doesn't want now), list the candidates with a proposed type and title, and add only the ones the user approves.
- **What's next?** Answer from the file: what's in progress or in review first, then the top of Planned, Grilled, Backlog.
