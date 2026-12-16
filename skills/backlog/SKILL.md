---
name: backlog
description: "Track features and bugs in the project's docs/BACKLOG.md, grouped into stages: add an item, update its status as the pipeline advances, link its spec, plan and PR, triage the Inbox, close a stage, and plan stages with the user. Use whenever a task starts, changes phase or finishes, when the user asks what's next, what's in progress or where a stage stands, or asks to add something to the backlog or plan stages. Українською: беклог, додай задачу, що далі, що в роботі, статус задачі, стейдж, етап, фаза, спланувати етапи, трекінг завдань."
---

# Backlog

The backlog is one Markdown file in the project: `docs/BACKLOG.md` (or the path the project's `AGENTS.md` / `CLAUDE.md` names). One item is one **thin vertical slice** (a feature slice or a bug), a whole grill → spec → plan → PR unit that fits one agent session; see [Item size](#item-size). Plan steps are not items: their progress lives in the plan's checklist.

Items are grouped into **stages**: ordered slices of the product, each with a goal the user can feel. A stage section lists its items; each item carries its **status** as a tag.

## Format

```markdown
# Backlog

Next ID: 8 · Current stage: 1

## Stage 1: Core replies

Goal: I paste a chat screenshot and get three reply options.
Exit: works on my iPhone; deployed.
Done when: every screen works from 390 px wide.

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
- **Stage section**: `## Stage <N>: <name>`, then **Goal** (what the user can do once the stage is closed), **Exit** (the checkable condition that closes it) and, optionally, **Done when** (the stage's Definition of Done: requirements every item in the stage meets, such as a mobile layout or a no-AI mode). Items below, most urgent first.
- **Item line**: `**#<id>** <type>: <title> · \`<status>\` · <links>`. Type is `feat`, `bug` or `chore`. Title is what the user gets, in a few words; details belong in the spec. Links are added as they appear: spec, plan, branch, PR, relative to `docs/`. An item without a spec may carry one indented line of notes.
- **Inbox**: items not yet assigned to a stage.
- **Done**: finished items move here, newest on top, keeping their stage name and PR.
- A **closed stage** keeps its heading with `✅` and the date, and its Goal/Exit lines, with no items left under it: `## Stage 1: Core replies ✅ 2027-01-20`.
- Create the file lazily, with the header, an Inbox and a Done section, when the first item or stage is added.

## Item size

An item is ready for `/rh:start` when it passes every rule below. If one fails, split it before it starts.

1. **Vertical slice.** It goes through every layer it needs (UI → backend → storage or AI) and ends with something the user can do. The title reads as "now I can …". Layer items ("mobile layout", "editor component", "modules") don't exist on their own.
2. **One behaviour.** The title has no "and", comma or colon with a list. Each new variation (another rule, another data source, another mode) is its own item.
3. **Checked by hand in 2 minutes.** It has 1–3 acceptance criteria the user can check by hand.
4. **Fits one agent session.** Rough limits: a plan of up to 5 behaviour steps, up to ~12 tests, a PR the user reviews in one sitting (up to ~400 changed lines and ~15 files, generated code excluded). The project's `AGENTS.md` / `CLAUDE.md` may set its own limits; theirs win.
5. **INVEST.** Independent (doable without an unfinished neighbour, apart from explicit dependencies), negotiable, valuable, estimable, small, testable.
6. **First slice of a stage is a tracer bullet.** The thinnest end-to-end path; every later item enriches it.
7. **Not smaller than its meaning.** Don't split below what the user can see work. Exception: a `chore` for infrastructure other items can't start without (CI, app skeleton).

A requirement shared by the whole stage goes in the stage's **Done when** line, not in an item of its own, so every item is built with it from the start.

**Split flags**: "and" or a comma in the title; grill ends with more than 3 acceptance criteria or several independent rules; the plan needs more than 5 behaviour steps or ~12 tests; the item touches more than one module without need.

**When to check**: whenever an item is proposed (by the user, at the end of a grill, after review) and when stages are planned. An oversized item is proposed already split, with the [splitting patterns](splitting.md) applied: list the slices with type, title and stage, the first slice first, and add them only with the user's yes. The user can also ask to split an existing item ("split item 7"): replace it with its slices, the first keeping its ID, and take new IDs for the rest.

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

When the user asks to plan or re-plan the stages, run the `grill` skill with the product docs (PRD, existing backlog) as input. Questions to settle: how many stages (3–5 is usual), each stage's Goal, Exit and Done when, which items belong where, and what is deliberately left for later. Check every item against [Item size](#item-size) and propose splits in the same round. Write the stage sections only after the user confirms the whole split.
