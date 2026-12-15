---
name: backlog
description: "Track features and bugs in the project's docs/BACKLOG.md, grouped into stages: add an item, update its status as the pipeline advances, link its spec, plan and PR, triage the Inbox, close a stage, and plan stages with the user. Use whenever a task starts, changes phase or finishes, when the user asks what's next, what's in progress or where a stage stands, or asks to add something to the backlog or plan stages. Українською: беклог, додай задачу, що далі, що в роботі, статус задачі, стейдж, етап, фаза, спланувати етапи, трекінг завдань."
---

# Backlog

The backlog is one Markdown file in the project: `docs/BACKLOG.md` (or the path the project's `AGENTS.md` / `CLAUDE.md` names). One item is one **feature or bug**, a whole grill → spec → plan → PR unit. Plan steps are not items: their progress lives in the plan's checklist.

Items are grouped into **stages**: ordered slices of the product, each with a goal the user can feel. A stage section lists its items; each item carries its **status** as a tag.

## Format

```markdown
# Backlog

Next ID: 8 · Current stage: 1

## Stage 1: Core replies

Goal: I paste a chat screenshot and get three reply options.
Exit: works on my iPhone; deployed.

- **#3** feat: Screenshot → reply suggestions · `in progress` · [spec](features/2026-12-16-reply-suggestions/reply-suggestions-spec.md) · [plan](features/2026-12-16-reply-suggestions/reply-suggestions-plan.md) · branch `feat/3-reply-suggestions`
- **#4** feat: Contacts list · `planned` · [plan](…)
- **#5** bug: Streaming stops on Safari · `backlog`

## Stage 2: Memory about contacts

Goal: replies use what I told Wingman about this person.
Exit: notes are used in suggestions and visible on the contact.

- **#6** feat: Contact notes · `backlog`

## Inbox

- **#7** feat: Dark mode · `backlog`

## Done

- **#1** chore: Project setup · Stage 1 · PR #4
```

- **Header**: `Next ID` is the next free number (take it, increment it, never reuse an ID). `Current stage` is the lowest stage that isn't closed.
- **Stage section**: `## Stage <N>: <name>`, then **Goal** (what the user can do once the stage is closed) and **Exit** (the checkable condition that closes it). Items below, most urgent first.
- **Item line**: `**#<id>** <type>: <title> · \`<status>\` · <links>`. Type is `feat`, `bug` or `chore`. Title is what the user gets, in a few words; details belong in the spec. Links are added as they appear: spec, plan, branch, PR, relative to `docs/`. An item without a spec may carry one indented line of notes.
- **Inbox**: items not yet assigned to a stage.
- **Done**: finished items move here, newest on top, keeping their stage name and PR.
- A **closed stage** keeps its heading with `✅` and the date, and its Goal/Exit lines, with no items left under it: `## Stage 1: Core replies ✅ 2027-01-20`.
- Create the file lazily, with the header, an Inbox and a Done section, when the first item or stage is added.

## Statuses

| Status | Set when | 
|---|---|
| `backlog` | The item is added (with the user's yes) |
| `grilled` | The user confirmed the grill's shared understanding and the spec exists |
| `planned` | The user approved the plan and its test list |
| `in progress` | The first TDD step starts |
| `review` | All steps are green and `reviewer` is running or its fixes are in progress |
| done | The user says the work is committed or merged: move the line to **Done** |

A **bug** skips `grilled` and `planned`: `backlog` → `in progress` (reproducing test) → `review` → Done.

## Rules

- **Only the lead edits the backlog**, never an agent or teammate. Update it the moment a status changes, in the same branch as the work.
- **Never add an item without the user's yes.** At the end of a grill (out-of-scope points) and after review (follow-ups), list the candidates with a proposed type, title and stage, and add only the ones the user approves. Unsure of the stage → Inbox.
- **Current stage first.** Starting an item from a later stage or the Inbox while the current stage has open items is allowed, but say so first and wait for the user's yes.
- **Closing a stage**: when every item of the current stage is Done, check its Exit with the user. With their confirmation, mark the stage closed, bump `Current stage`, and offer to triage the Inbox into the stages.
- **Inbox triage**: when the Inbox has more than five items, or a stage closes, propose a stage for each item; move only those the user approves.
- **What's next?** Answer from the file: anything `in progress` or `review`, then the current stage's items in order (`planned` → `grilled` → `backlog`), then how many items are left in the stage.

## Planning stages

When the user asks to plan or re-plan the stages, run the `grill` skill with the product docs (PRD, existing backlog) as input. Questions to settle: how many stages (3–5 is usual), each stage's Goal and Exit, which items belong where, and what is deliberately left for later. Write the stage sections only after the user confirms the whole split.
