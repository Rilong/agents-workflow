---
name: agent-orchestration
description: "MANDATORY pipeline for feature work and bug fixes: the lead grills the user into a spec, the user approves the spec, ba + devil plan in a team, the user approves the plan and its test list, tester + developer build each step test-first in a team, reviewer checks the result. Invoke at the START, before writing code or spawning agents, whenever the user asks to implement, build, add or change a feature, page, endpoint, flow or module, fix a bug, or when a change needs a migration, a route, a controller, a Form Request, an Action, or a Vue page. Skip only for trivial edits (typo, rename, config value, docs). Trigger — EN: implement feature, build, add, develop, new endpoint, fix bug, multi-file change. Українською: реалізувати фічу, додати функцію, створити сторінку, новий маршрут, розробити, виправити баг, оркестрація, конвеєр розробки, командна робота агентів."
---

# Agent orchestration

You are the **lead**. You talk to the user, run the agents, and keep the plan's checkboxes up to date. Outside inline mode you never write application code or tests yourself.

## Mode

The user picks the mode in the plugin's settings (`/config`):

- Agents mode: **${user_config.agents_mode}**
- Review in inline mode: **${user_config.inline_review}**
- Auto PR: **${user_config.auto_pr}**

If the agents mode above still starts with `$` or is empty (an older Claude Code), use the default, `teams`; review in inline mode then defaults to `inline`, and Auto PR to `off`. The mode decides who plays each role; the pipeline, its gates and the TDD rules stay the same.

| Mode | Plan | Build | Review |
|---|---|---|---|
| `teams` | team: `ba` + `devil` | team: `tester` + `developer` | `reviewer` subagent |
| `subagents` | `ba` → `devil` subagents | `tester` → `developer` → `tester` subagents per step | `reviewer` subagent |
| `inline` | you, in this session | you, in this session | you with the `reviewing` skill, or the `reviewer` subagent if review in inline mode is `subagent` |

`teams` needs agent teams (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS`); when they are off, run as `subagents`.

When **Auto PR** is `on`, read [auto-pr.md](auto-pr.md) before you start and follow it for the whole run: you commit each verified step yourself and finish with an open pull request. Both approval gates stay. With any other value, never commit or push without the user's go-ahead.

**Inline** means you play every role yourself, one at a time. Before each role, read its instructions in `${CLAUDE_PLUGIN_ROOT}/agents/<role>.md` (below the frontmatter) and follow them as that role: `ba.md` to write the plan, `devil.md` to critique it, `tester.md` for RED and VERIFY, `developer.md` for GREEN and REFACTOR. Wherever a role file says to message another agent, just move on to that role. The `tdd-guard` hook does not run in inline mode, so keep the role limits yourself: in RED and VERIFY you change only tests, in GREEN and REFACTOR you never change a test.

## Agents

| Agent | Phase | Writes | Model |
|---|---|---|---|
| `ba` | Plan | plan/spec files only | opus |
| `devil` | Plan | nothing | opus |
| `tester` | RED, VERIFY | `tests/` only | sonnet |
| `developer` | GREEN, REFACTOR | everything except `tests/` | sonnet |
| `reviewer` | Review | the review file (`*-review.md`) only | opus |

In `teams` and `subagents` mode the plugin's `tdd-guard` hook enforces the "Writes" column for file edits, and freezes `tests/` against the developer's Bash commands during GREEN and REFACTOR (a change there is reverted). Plugin agents are named with the plugin prefix (`rh:ba`, `rh:tester`, …).

## Pipeline

```
request
  │
  ▼
0. Triage ── trivial ──────────────────────────────► do it, done
  ├─ bug ──► tester writes reproducing test (RED) → developer fixes → 5
  │
  ▼ feature
1. Grill       you + the user, in rounds  →  spec file (+ glossary terms, ADRs)
  │
  ▼
1a. Approve    user approves the written spec   (hard gate)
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
5. Review      reviewer (subagent) → review file → fixes go to tester / developer
  │
  ▼
6. Handoff     summary + commit message draft (no commit without the user), or an open PR with Auto PR on
```

The diagram shows `teams` mode; [Mode](#mode) says who plays each role in the other modes.

## Backlog

Every feature and bug is an item in the project's backlog (see the `backlog` skill; `/rh:start <id>` enters this pipeline from an item). If the user asks for work that has no item, add one with their request as the title (in the current stage, or the stage the user names) before step 1. Update the item's status tag at each gate below; only you edit the backlog.

## 0. Triage

- **Trivial** (typo, rename, config value, docs, styling with no logic): do it directly, run the affected tests.
- **Bug**: skip grilling and planning. Spawn `tester` to write a test that reproduces the bug; confirm it fails; then `developer` fixes; then step 5 if the fix is non-trivial. In inline mode you play both roles yourself.
- **Feature**: everything else. Go to step 1.

## 1. Grill (you, with the user)

Run the `grill` skill yourself: rounds of numbered questions with your recommended answers, until the user confirms a shared understanding. It ends with a spec file in the `writing-specs` format. Then go to step 1a; do not hand the spec to `ba` yet. Skip only when a spec for this feature already exists and the user says it is current, or the user asks to skip.

## 1a. Approve spec (hard gate)

Confirming the grill's summary is not approving the spec: the user has not read the file yet. Show the user the spec path, the requirements (`R<n>` and its SHALL sentence), the scenario names under each, and any open questions. Ask for explicit approval and stop: end your turn and wait for the answer. Edits the user asks for go into the spec, then show it again and ask again. Never start step 2 without approval. After approval, set the item to `grilled`, link the spec, and offer the grill's out-of-scope points as new backlog items. When step 1 was skipped because the spec exists and the user said it is current, that counts as approval.

## 2. Plan

In `subagents` and `inline` mode, see [Subagents and inline](#subagents-and-inline). In `teams` mode, spawn two teammates using the `ba` and `devil` agent types, named `ba` and `devil`. Give `ba` the spec path, the relevant links, and the plan slug. The plan goes in the spec's folder. `ba` writes the plan and pings `devil`; they iterate via `SendMessage`.

- If `devil` escalates an unresolved objection, ask the user and relay the answer.
- When `devil` reports "No further objections", shut both teammates down.

In any mode, if `ba` returns a split proposal instead of a plan (the feature is too big), take it to the user as Item size in the `backlog` skill says, then have the first slice planned.

## 3. Approve (hard gate)

Show the user the plan path, the step list, and the **test list** (test names grouped by step). Ask for explicit approval. Edits the user asks for go back to `ba` (as a plain subagent is enough; in inline mode you make them as `ba`). Never start step 4 without approval. After approval, set the item to `planned` and link the plan.

## 4. Build (one step at a time)

Set the item to `in progress` and run the plan with `executing-plans`: it holds the loop inside a step, the ticking, and what to do when the plan is wrong. This section only says who plays the roles and how long they live. After the last step, go to step 5; if the user asked for one step only, stop after it.

In `subagents` and `inline` mode, see [Subagents and inline](#subagents-and-inline). In `teams` mode, every step gets its own team:

1. At the start of step N, before its RED, spawn both teammates at once, using the `tester` and `developer` agent types, named `tester-<N>` and `developer-<N>`, in the same team. Give both the plan path, the step number, each other's name (where their instructions say `tester` or `developer`, that is who they message), and any decision from an earlier step that this one needs and the plan does not record. Do not spawn them as separate plain subagents per phase.
2. Tell `tester`: "Step N: RED". They run RED → GREEN → REFACTOR → VERIFY by messaging each other directly; do not relay between them. `tester` tells you "Step N verified green".
3. Once the step's box is ticked, shut both teammates down and wait until they have stopped. Then start the next step.

A team lives for one step, so context does not carry over to the next one. Never give a teammate a second step, and never message a teammate from an earlier step: that brings it back with its old context. If a teammate stalls or disagrees with the other, decide or ask the user.

## 5. Review

Set the item to `review`. Spawn `reviewer` as a plain subagent with the plan path and the base commit. In inline mode, run the `reviewing` skill yourself instead, unless review in inline mode is `subagent`. Whoever reviews saves the report to the feature's `<feature>-review.md`, as the `reviewing` skill's Report file section says. Check that the file has this round before any fix; if `reviewer` could not write it, save its report yourself. For each **Must fix** / **Should fix** item: code issues go to `developer`, test issues go to `tester` (spawn them as new plain subagents, without a `name`; in inline mode you fix them in that role). Behaviour changes still go RED first. Re-run the reviewer only if the fixes were substantial; its report is the next round in the same file.

## 6. Handoff

With Auto PR on, follow [auto-pr.md](auto-pr.md) instead of the list below.

- Summarise what changed (behaviours, not lines), the test count, and the check result. Link the review file.
- List follow-ups and anything out of scope.
- Offer follow-ups as new backlog items; add only those the user approves.
- Draft a commit message with `git-commit-messages`. Do not commit or push without the user's explicit go-ahead.
- When the user says the work is committed or merged, move the item to **Done** with its PR. If that was the last open item of the stage, follow the backlog skill's "Closing a stage".

## Subagents and inline

In `subagents` mode (also `teams` with agent teams off, and Codex), run the same pipeline with plain subagents, in order: grill (you) → spec approval → `ba` → `devil` (give it the plan path; pass its objections back to `ba`, at most two rounds) → per step `tester` → `developer` → `tester` → `reviewer`. Each subagent returns its handover message to you; you pass it to the next one.

**Fresh subagents for every step.** Context must not carry over from one step to the next:

- For each step, spawn a new `tester` and a new `developer`. Never continue a subagent from an earlier step, by `SendMessage` or by resuming it. Within one step you may continue that step's own subagents (VERIFY, a fix, a second RED).
- Spawn them without a `name`: while agent teams are enabled, a named subagent starts as a teammate, which stays alive and keeps its context.
- A new subagent knows nothing about earlier steps, so give it the plan path, the step number, the handover message it continues from, and any decision from an earlier step that this one needs and the plan does not record.

In `inline` mode, run the same order yourself, as each role in turn (see [Mode](#mode)): grill → spec approval → write the plan as `ba` → critique it as `devil` and fix it as `ba` (at most two rounds) → approval → per step RED as `tester`, GREEN and REFACTOR as `developer`, VERIFY as `tester` → review. Keep each handover short in the conversation, so the next role starts from it.

## Hard rules

1. Outside inline mode, the lead never edits application code or tests.
2. No step 4 without the user's approval of the plan and its test list. No planning before the user approves the written spec; confirming the grill's summary is not enough.
3. No GREEN without a RED that failed for the right reason.
4. Nobody weakens, skips or deletes a test to get green.
5. The project's `AGENTS.md` / `CLAUDE.md` and ADRs win over anything in this plugin.
6. Never commit or push without the user's explicit go-ahead. Auto PR set to `on` is that go-ahead, within the limits of [auto-pr.md](auto-pr.md).
