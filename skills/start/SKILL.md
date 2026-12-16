---
name: start
description: "Start work on a backlog item by its ID: read it, create its branch, and enter the agent-orchestration pipeline at the right phase. Run as /rh:start <id>."
argument-hint: "<backlog id, e.g. 12>"
disable-model-invocation: true
---

# Start a backlog item

Start backlog item **#$ARGUMENTS**.

1. Read the project's backlog (see the `backlog` skill) and find the item. If no ID was given or it doesn't exist, show what's next in the current stage and ask which item the user meant.
2. If another item is `in progress`, say so and ask whether to pause it or finish it first. If the item is not in the current stage (a later stage or the Inbox) while the current stage has open items, say so and wait for the user's yes.
3. If the item is `backlog` and fails Item size in the `backlog` skill ("and" or a list in the title, several behaviours), say so and propose the split before starting. Start the first slice only after the user's yes, or the whole item if they keep it.
4. Create the branch from the up-to-date default branch: `<type>/<id>-<kebab-title>`, for example `feat/12-contact-notes`. If the item already lists a branch, switch to it instead. Add the branch to the item's line.
5. Enter the `agent-orchestration` pipeline at the item's status tag:
   - `backlog`, `feat` or `chore` → step 1, Grill, starting from the item's title and notes.
   - `backlog`, `bug` → the bug path: reproducing test first.
   - `grilled` → step 2, Plan, from the linked spec.
   - `planned` → step 4, Build, with `executing-plans` on the linked plan.
   - `in progress` → resume `executing-plans` at the first unticked step.
   - `review` → step 5, Review.
6. Keep the item's status and links current with the `backlog` skill as the pipeline moves.
