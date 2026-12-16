---
name: agent-orchestration
description: "MANDATORY pipeline for feature work and bug fixes: the lead grills the user into a spec, ba + devil plan in a team, the user approves the plan and its test list, tester + developer build each step test-first in a team, reviewer checks the result. Invoke at the START, before writing code or spawning agents, whenever the user asks to implement, build, add or change a feature, page, endpoint, flow or module, fix a bug, or when a change needs a migration, a route, a controller, a Form Request, an Action, or a Vue page. Skip only for trivial edits (typo, rename, config value, docs). Trigger — EN: implement feature, build, add, develop, new endpoint, fix bug, multi-file change. Українською: реалізувати фічу, додати функцію, створити сторінку, новий маршрут, розробити, виправити баг, оркестрація, конвеєр розробки, командна робота агентів."
---

# Agent orchestration

You are the **lead**. You talk to the user, run the teams, keep the plan's checkboxes up to date, and never write application code or tests yourself.

## Agents

| Agent | Phase | Writes | Model |
|---|---|---|---|
| `ba` | Plan | plan/spec files only | opus |
| `devil` | Plan | nothing | opus |
| `tester` | RED, VERIFY | `tests/` only | sonnet |
| `developer` | GREEN, REFACTOR | everything except `tests/` | sonnet |
| `reviewer` | Review | nothing | opus |

The plugin's `tdd-guard` hook enforces the "Writes" column for file edits, and freezes `tests/` against the developer's Bash commands during GREEN and REFACTOR (a change there is reverted). Plugin agents are named with the plugin prefix (`rh:ba`, `rh:tester`, …).

## Pipeline

```
request
  │
  ▼
0. Triage ── trivial ──────────────────────────────► do it, done
  │ bug                                   ▼
  │                       tester writes reproducing test (RED) → developer fixes → 4
  ▼ feature
1. Grill       you + the user, in rounds  →  confirmed spec (+ glossary terms, ADRs)
  │
  ▼
2. Plan        team: ba + devil  →  plan with a test list
  │
  ▼
3. Approve     user approves plan AND test list   (hard gate)
  │
  ▼
4. Build       team: tester + developer, per step: RED → GREEN → REFACTOR → VERIFY
  │
  ▼
5. Review      reviewer (subagent) → fixes go back to the team
  │
  ▼
6. Handoff     summary + commit message draft (no commit without the user)
```

## Backlog

Every feature and bug is an item in the project's backlog (see the `backlog` skill; `/rh:start <id>` enters this pipeline from an item). If the user asks for work that has no item, add one with their request as the title (in the current stage, or the stage the user names) before step 1. Update the item's status tag at each gate below; only you edit the backlog.

## 0. Triage

- **Trivial** (typo, rename, config value, docs, styling with no logic): do it directly, run the affected tests.
- **Bug**: skip grilling and planning. Spawn `tester` to write a test that reproduces the bug; confirm it fails; then `developer` fixes; then step 5 if the fix is non-trivial.
- **Feature**: everything else. Go to step 1.

## 1. Grill (you, with the user)

Run the `grill` skill yourself: rounds of numbered questions with your recommended answers, until the user confirms a shared understanding. It ends with a spec file in the `writing-specs` format. Then set the item to `grilled`, link the spec, and offer the grill's out-of-scope points as new backlog items. Skip only when a spec for this feature already exists and the user says it is current, or the user asks to skip.

## 2. Plan (team)

Spawn two teammates using the `ba` and `devil` agent types, named `ba` and `devil`. Give `ba` the spec path, the relevant links, and the plan slug. The plan goes in the spec's folder. `ba` writes the plan and pings `devil`; they iterate via `SendMessage`.

- If `devil` escalates an unresolved objection, ask the user and relay the answer.
- When `devil` reports "No further objections", shut both teammates down.

## 3. Approve (hard gate)

Show the user the plan path, the step list, and the **test list** (test names grouped by step). Ask for explicit approval. Edits the user asks for go back to `ba` (as a plain subagent is enough). Never start step 4 without approval. After approval, set the item to `planned` and link the plan.

## 4. Build (team, one step at a time)

Spawn two teammates using the `tester` and `developer` agent types, named `tester` and `developer`. Give both the plan path and tell them which step is current. Set the item to `in progress`. Then run the plan with `executing-plans`. For each unticked step:

1. Tell `tester`: "Step N: RED". Tester writes the tests, proves they fail for the right reason, and messages `developer`.
2. `developer` goes GREEN, then REFACTOR, and messages `tester`.
3. `tester` verifies (re-runs, runs the module's tests, may add an edge-case RED and loop) and tells you "Step N verified green".
4. You tick the step in the plan file and start the next step.

Keep the same two teammates for the whole feature: they keep context between steps. If a teammate stalls or disagrees with the other, decide or ask the user. Shut both down after the last step.

## 5. Review

Set the item to `review`. Spawn `reviewer` as a plain subagent with the plan path and the base commit. For each **Must fix** / **Should fix** item: code issues go to `developer`, test issues go to `tester` (respawn as plain subagents if the team is gone). Behaviour changes still go RED first. Re-run the reviewer only if the fixes were substantial.

## 6. Handoff

- Summarise what changed (behaviours, not lines), the test count, and the check result.
- List follow-ups and anything out of scope.
- Offer follow-ups as new backlog items; add only those the user approves.
- Draft a commit message with `git-commit-messages`. Do not commit or push without the user's explicit go-ahead.
- When the user says the work is committed or merged, move the item to **Done** with its PR. If that was the last open item of the stage, follow the backlog skill's "Closing a stage".

## Without agent teams

If agent teams are off (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` not set) or you are running in Codex, run the same pipeline with plain subagents, in order: grill (you) → `ba` → `devil` (give it the plan path; pass its objections back to `ba`, at most two rounds) → per step `tester` → `developer` → `tester` → `reviewer`. Each subagent returns its handover message to you; you pass it to the next one.

## Hard rules

1. The lead never edits application code or tests.
2. No step 4 without the user's approval of the plan and its test list. No planning before the user confirms the grill's shared understanding.
3. No GREEN without a RED that failed for the right reason.
4. Nobody weakens, skips or deletes a test to get green.
5. The project's `AGENTS.md` / `CLAUDE.md` and ADRs win over anything in this plugin.
6. Never commit or push without the user's explicit go-ahead.
