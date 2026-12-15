---
name: start
description: "Start work on a backlog item by its ID: read it, create its branch, and enter the agent-orchestration pipeline at the right phase. Run as /rh:start <id>."
argument-hint: "<backlog id, e.g. 12>"
disable-model-invocation: true
---

# Start a backlog item

Start backlog item **#$ARGUMENTS**.

1. Read the project's backlog (see the `backlog` skill) and find the item. If it doesn't exist, show the top of each section and ask which item the user meant.
2. If another item is **In progress**, say so and ask whether to pause it or finish it first.
3. Create the branch from the up-to-date default branch: `<type>/<id>-<kebab-title>`, for example `feat/12-contact-notes`. If the item already lists a branch, switch to it instead. Add the branch to the item's line.
4. Enter the `agent-orchestration` pipeline at the item's status:
   - **Backlog**, `feat` or `chore` → step 1, Grill, starting from the item's title and notes.
   - **Backlog**, `bug` → the bug path: reproducing test first.
   - **Grilled** → step 2, Plan, from the linked spec.
   - **Planned** → step 4, Build, with `executing-plans` on the linked plan.
   - **In progress** → resume `executing-plans` at the first unticked step.
   - **Review** → step 5, Review.
5. Keep the item's status and links current with the `backlog` skill as the pipeline moves.
