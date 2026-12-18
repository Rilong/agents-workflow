---
name: writing-specs
description: "Use when writing or reformatting a feature spec (`docs/features/*/*-spec.md`): requirements stated with SHALL, each proven by numbered GIVEN/WHEN/THEN scenarios whose names become the Pest test names. Called at the end of `grill`; read by `ba`, `tester` and `reviewer` to trace scenario IDs to tests. Українською: написати специфікацію, спек, вимоги, сценарії, переформатувати спек."
---

# Writing specs

A spec says **what** the feature does and **why**, never how. It is read three times: by the user confirming it, by `ba` turning it into a plan, and by `tester` and `reviewer` tracing each scenario to a test. Every scenario has a stable ID and a name that becomes the Pest test name verbatim, so nothing is retold between spec, plan and tests.

## Modes

- **Write**: the `grill` skill has reached a shared understanding the user confirmed. Write it down in the format below.
- **Reformat**: the user gives an existing spec path. Rewrite it into the format below in place. Carry every fact over: each behaviour, decision, out-of-scope point and term. A behaviour the old spec states without a precondition or an outcome gets an open question instead of a guess.

## Location

Use the location the project's instructions name, if any. Otherwise `docs/features/<YYYY-MM-DD>-<feature>/<feature>-spec.md`: `<feature>` is a kebab-case slug, the date is the day the folder is created. The plan (`writing-plans`) goes in the same folder later.

## Format

Copy [`skeleton.md`](skeleton.md) and fill it, in English. Sections, in this order, all required (write `—` under a section that has nothing):

1. **Title**: `# <Feature>: spec`.
2. **Goal**: 2–3 sentences on what the user gets and why.
3. **Requirements**: one `### R<n>. <Name>` per requirement, then its scenarios.
4. **Out of scope**: bullets.
5. **Decisions**: each with its reason, linking any ADR.
6. **Open questions**: `- [ ]` items the user still has to confirm. The spec is final only when this list is empty or every item is ticked with its answer.
7. **Terms**: links to the glossary (`CONTEXT.md`) entries the spec relies on.

## Requirements

- **One requirement = one capability**, stated in one sentence with SHALL: `The system SHALL <behaviour>.` If the sentence needs "and" to join two behaviours, split it.
- **Number requirements** `R1`, `R2`, … in reading order. IDs are permanent: a removed requirement leaves a gap, never a renumbering, because plans and tests point at them.
- **Keep requirements flat.** A feature that needs groups of requirements is two features: tell the user and suggest splitting it.

## Scenarios

- **Every requirement has at least two scenarios**: the happy path and at least one failure (validation, authorization, a boundary, an external call that fails or is slow).
- **Heading**: `#### R<n>.<m> <scenario name>`. The name is a sentence that reads as a Pest test name and will be used verbatim: `it('<scenario name>')`. Start it with a verb, present tense, no "should": `hides another user's notes`, `rejects a note longer than 2000 characters`.
- **Body**: three bullets, in this order, each on its own line:
  - `GIVEN` the state before: data that exists, who is signed in, flags, time. Several facts join with `AND`.
  - `WHEN` one action: a request, a command, a job run.
  - `THEN` the observable outcome: what the user sees, the response, the database state, the job or event dispatched. Several outcomes join with `AND`.
- **Observable only.** THEN names outcomes a test can assert through the public surface, never classes, methods or tables the user can't see.
- **Concrete values** where they matter to the outcome (`2000 characters`, `another user's note`), not "valid" or "too long".
- **English only.** The whole spec is written in English, whatever language you speak with the user, so scenario names stay valid Pest test names and the spec reads the same as the code.

## How the spec is used

- **`ba`** turns each requirement (or a few that share a slice) into a plan step and each scenario into a row of that step's Tests table, with the scenario ID in its **Spec** column and the scenario name as the test name. Open questions go back to the lead before planning.
- **`tester`** writes `it('<scenario name>')` for each row: GIVEN → arrange, WHEN → act, THEN → assert.
- **`reviewer`** checks both directions: every scenario ID in the spec has a test, and every new test traces to a scenario ID.

## Done

The spec is done when every requirement has a SHALL sentence and at least two scenarios, every scenario has GIVEN, WHEN and THEN, every scenario name reads as a test name, Open questions is empty or fully answered, and the user has approved the written file.

## Approval

After writing or reformatting the spec, stop. Show the user its path, the requirements with their scenario names, and any open questions, ask for explicit approval, and end your turn. Do not hand the spec to `ba` or start a plan until the user says yes, even if the skill that called you says to hand it on: the user agreed to a summary, not to this file. Edits go into the spec and come back for approval again.
