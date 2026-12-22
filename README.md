# agents-workflow

A Claude Code plugin (`rh`) for building Laravel + Inertia + Vue features with subagents, agent teams and TDD. The same agents are generated for Codex.

## The workflow

```
request ─► Grill (you + Claude, in rounds → spec) ─► you approve the spec ─► Plan (team: ba + devil) ─► you approve plan + test list
        ─► Build, per step (team: tester + developer): RED → GREEN → REFACTOR → VERIFY
        ─► Review (reviewer) ─► Handoff (commit message draft; with /rh:auto, an open PR)
```

Work is tracked in the project's `docs/BACKLOG.md`, grouped into **stages** (each with a Goal and an Exit) plus an Inbox; each item carries a status tag (`backlog` → `grilled` → `planned` → `in progress` → `review` → Done). `/rh:start 12` picks item #12 up where it stands.

`/rh:auto 12` does the same and goes all the way to an open pull request. You still approve the spec and the plan; after that the agent commits each verified step, runs the full suite and the review, pushes the branch and opens the PR. It stops and asks when the plan turns out wrong or a step stays red, and it never merges. For fewer permission prompts, run it in Claude Code's auto permission mode.

Bugs skip planning: `tester` writes a reproducing test first, then `developer` fixes it.

### Agents mode

Pick who plays the roles in `/config` (plugin settings, needs Claude Code 2.1.271 or later). The value is per user, for every project.

| `agents_mode` | Plan, Build | Review |
|---|---|---|
| `teams` (default) | agent teams; plain subagents when teams are off | `reviewer` subagent |
| `subagents` | plain subagents, one after another | `reviewer` subagent |
| `inline` | the main session plays every role, reading each role's `agents/*.md` | the main session, or a `reviewer` subagent when `inline_review` is `subagent` (default `inline`) |

In `inline` mode the `tdd-guard` hook does not run, and the agents' own models are not used.

The full rules are in [`skills/agent-orchestration`](skills/agent-orchestration/SKILL.md) and [`skills/tdd`](skills/tdd/SKILL.md).

| Agent | Model | Role | May write |
|---|---|---|---|
| `ba` | opus | Spec + step plan with a test list | `docs/` only |
| `devil` | opus | Read-only critic of the plan and its tests | nothing |
| `tester` | sonnet | RED: failing Pest tests; VERIFY after green | `tests/` only |
| `developer` | sonnet | GREEN + REFACTOR | everything except `tests/` |
| `reviewer` | opus | Read-only review against plan, ADRs, AGENTS.md | nothing |

In `teams` and `subagents` mode, the "May write" column is enforced by the `tdd-guard` hook ([`scripts/tdd-guard.sh`](scripts/tdd-guard.sh), needs `jq`). It blocks file edits outside the role, and for `developer` it also freezes `tests/` against Bash: if a command changes anything there (`sed -i`, a redirect, `tee`, `cp`, `mv`, `rm`, `git checkout`), the hook restores `tests/` and tells the developer. It is a guardrail, not a sandbox.

| Skill | Purpose |
|---|---|
| `agent-orchestration` | The pipeline the lead follows |
| `grill` | Rounds of questions until you and Claude share one understanding; writes the spec, glossary terms and ADRs (adapted from Matt Pocock's skills, MIT) |
| `tdd` | Red → green → refactor rules and what to test |
| `writing-specs` | Spec format: requirements with SHALL, numbered GIVEN/WHEN/THEN scenarios whose names become the test names |
| `writing-plans` | Plan format: steps as vertical slices, each opening with its tests |
| `executing-plans` | Runs a plan part by part through the TDD cycle, ticking its checklist |
| `architecture-designer` | Architecture decisions and ADRs |
| `reviewing` | The review checklist and report format, used by `reviewer` and by the lead in inline mode |
| `review` | `/rh:review`: review the current branch in this session, for example a fresh one; run by you only |
| `git-commit-messages` | Conventional Commits, no commit without your go-ahead |
| `backlog` | Tracks features and bugs in `docs/BACKLOG.md`, grouped into stages; keeps items to one thin vertical slice and splits oversized ones; plans and closes stages with the user |
| `start` | `/rh:start <id>`: branch for a backlog item and enter the pipeline at its phase |
| `auto` | `/rh:auto <id>`: the same, with commits, push and an open PR after you approve the spec and the plan; run by you only |

## What lives where

The plugin holds only the **process**. Everything about a specific project stays in that project:

- Stack skills (`laravel-best-practices`, `inertia-vue-development`, `wayfinder-development`, `tailwindcss-development`, `testing-best-practices`, …) come from **Laravel Boost** in the project.
- Project rules (architecture, conventions, check commands) live in the project's **`AGENTS.md` / `CLAUDE.md`** and **ADRs**. Agents read them first, and they win over the plugin.

## Install (Claude Code)

In the project, merge [`templates/claude-settings.json`](templates/claude-settings.json) into `.claude/settings.json`. It enables agent teams, registers this repo as a marketplace and enables the plugin, so Claude Code offers to install it when the project is opened. Or by hand:

```
/plugin marketplace add Rilong/agents-workflow
/plugin install rh@rilong-agents-workflow
```

Update with `/plugin marketplace update rilong-agents-workflow`. Agents are named `rh:ba`, `rh:tester`, …; skills run as `/rh:tdd`, `/rh:agent-orchestration`, ….

Develop the plugin locally with `claude --plugin-dir /path/to/agents-workflow` and check it with `claude plugin validate .`.

## Install (Codex)

Codex has no agent teams, SendMessage, plugin hooks or plugin settings, so it always runs the same pipeline in `subagents` mode (see "Subagents and inline" in the orchestration skill).

```
scripts/install-codex.sh /path/to/project
```

This copies `.codex/agents/*.toml` and the skills into the project, with the agents mode fixed to `subagents`. The `.toml` files are generated from `agents/*.md`: after editing an agent, run `python3 scripts/build-codex.py`.
