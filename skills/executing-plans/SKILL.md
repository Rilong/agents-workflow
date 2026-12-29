---
name: executing-plans
description: "Use when asked to execute, implement, or continue an implementation plan written in the writing-plans format, in full or one part at a time. Runs each step test-first: tester (RED), developer (GREEN, REFACTOR), tester (VERIFY). Українською: виконати план, продовжити план, реалізувати крок плану."
---

# Executing plans

The plan's **Steps** checklist is the unit of work: each numbered step is one **part**, and its `## <N>. <Step name>` section holds every file the part touches, in build order. The checkboxes are the progress record, so a run can stop and a later run resumes from them.

You are the **lead**: you run the parts, tick the boxes and report. `tester` and `developer` below are roles. The agents mode in `agent-orchestration` decides who plays them: in `teams` mode they are the two teammates of one team, who message each other directly, a new team for every part, shut down when its box is ticked; in `subagents` mode they are plain subagents you call in turn, new ones for every part, never continued from an earlier part; in both you don't write the step's tests or code yourself; in `inline` mode you play each role in turn, after reading its instructions in `${CLAUDE_PLUGIN_ROOT}/agents/tester.md` or `developer.md`. See `tdd` for the rules.

## Mode

- **Full**: run every unticked part in order, in one go.
- **Partly**: run one part, then stop.

In Full mode, when `TaskCreate` is available, create one task per unticked step at the start; set each to in progress when its part starts and completed when its box is ticked. The checkboxes stay the progress record, since tasks do not outlive the session.

With Auto PR on (see `agent-orchestration`), the mode is Full unless the user names one part. Otherwise, when the user's request does not say which, ask with `AskUserQuestion` (Partly first, as the recommended option). In Partly mode, the part is the first unticked step unless the user names a step number.

## Running one part

A part with a **Tests** group runs the TDD cycle:

1. **RED** — `tester` reads the step section and writes every test case in its Tests group, runs the step's **Run:** command, and confirms each test fails for the expected reason.
2. **GREEN** — `developer` implements every other file, member and row the step lists, in its order, matching the plan's tables, until the **Run:** command passes. The developer never edits the tests.
3. **REFACTOR** — `developer` cleans up with the tests green, then runs the project's formatter on changed PHP files (for example `vendor/bin/pint --dirty --format agent`).
4. **VERIFY** — `tester` re-runs the **Run:** command and the module's test directory. A missed edge case becomes a new RED and the cycle repeats.
5. Tick the step's checkbox in the plan's **Steps** checklist (`1. [ ]` → `1. [x]`).

A part with no Tests group (a schema foundation, Frontend, Docs) goes straight to `developer`, who implements it and runs its **Run:** check (or reports `—`).

A part is done when everything its step section lists exists, its **Run:** command passes, and its box is ticked.

When the plan is wrong (it contradicts the code, the spec, the project's rules or ADRs, or a step cannot work as written), stop at that part, leave it unticked, and report the conflict with a proposed fix. The plan changes only with the user's agreement.

## After the run

- **Partly**: report what the part changed, the tests run and their result, and the next unticked step. Stop for review. The user commits or asks for the next part.
- **Full**: after the last part, run the plan's **Verification** section, review the diff (the `reviewer` subagent, or in inline mode as `agent-orchestration` step 5 says), check that its report is saved as that step says, then report per part as above. Ask the user to run the full suite.

Commit only when the user asks. With Auto PR on (see `agent-orchestration`), the lead commits after each ticked part and runs the full suite, as its `auto-pr.md` says.
