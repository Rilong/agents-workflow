---
name: writing-plans
description: "Use when writing an implementation plan (plan mode or `docs/features/*/*-plan.md`), or when asked to reformat an existing plan file into the house plan format. Plans are test-first: every step lists its tests before its code. Українською: написати план, план реалізації, переформатувати план."
---

# Writing plans

A plan is read twice: by the user reviewing it, and by the agents implementing it test-first (`tester` writes each step's tests, `developer` makes them pass; see the `tdd` skill). The plan's body follows **execution order**: it is a sequence of steps, and each step holds the files it touches, grouped by type in build order. The implementing agent reads one step top to bottom and has everything that step needs. Facts go in **tables**. Prose is reserved for logic a table cannot carry, such as an algorithm or an ordering rule.

## Modes

- **Write**: you are producing a new plan. Gather the facts first (read the spec, the files you will change, the project's `AGENTS.md` / `CLAUDE.md`, its ADRs, and `.ai/rules` if it has one), then write it in the format below.
- **Reformat**: the user gives an existing plan path. Rewrite it into the format below in place. Carry every fact over: each file, column, method, test case, and constraint in the old plan appears in the new one. The old plan's implementation order gives the steps; move each file's rows into the step that builds them, and each test case into the step whose behaviour it proves. When the old plan is silent on a table cell (e.g. a column's default), read the code or the spec to fill it; mark it `?` only when no source answers it.

## Location

Use the location the project's instructions name, if any. Otherwise each feature has one folder, `docs/features/<YYYY-MM-DD>-<feature>/`, holding its spec `<feature>-spec.md` and its plan `<feature>-plan.md`. `<feature>` is a kebab-case slug; the date is the day the folder is created. When the feature's spec already exists, put the plan in the spec's folder. Otherwise create the folder with today's date.

## Format

Read [`skeleton.md`](skeleton.md) before writing. Its first part is the plan frame; its second part holds the table template for each file type, to place inside the steps.

The plan has these sections, in this order:

1. **Title** (`# <Feature> implementation plan`).
2. **Goal**: 2–3 sentences on what changes for the user or the system.
3. **Sources**: links to the spec, ADRs, and `CONTEXT.md` sections (if the project has one) the plan implements.
4. **Constraints**: bullets for standing rules that shape the plan (from `AGENTS.md` / `CLAUDE.md`, ADRs, `.ai/rules`, the spec, or the user).
5. **Steps**: a numbered checklist, one item per step, linking to the step's section, with a nested list linking to every file section in that step. It is the plan's table of contents and the progress record `executing-plans` ticks.
6. **At a glance**: a counts line (added, modified, deleted files), then one table of every touched file with a status marker and links to every step that touches it. The counts match the table's rows.
7. **Step sections**: `## <N>. <Step name>`, one per step, in execution order. Inside a step, a `###` heading per type group, and a `####` heading per file.
8. **Verification**: the final `##` section, outside the numbered steps.

## Steps

- **A step is a vertical slice**: one behaviour, from schema to controller, proven by the step's own tests (e.g. "Submit", "Rename and delete"). Three kinds of step are exempt: a shared foundation step (migrations, enums, or a refactor that several slices need), a Frontend step, and the last step, Docs, which updates `CONTEXT.md`, specs, and other docs once the behaviour is final.
- **Step header**: one sentence on the behaviour that exists once the step is done, then a **Run:** line with the command that proves it (`php artisan test --compact <paths>`). A step with no tests of its own names its check instead (`npm run build` for Frontend) or `—` (Docs).
- **Tests come first.** A step with behaviour opens with its **Tests** group: every test case it adds, one behaviour per row, written as the Pest test name. This is the list the user approves and the `tester` turns into the failing tests (RED). Cover the happy path, validation and authorization failures, and edge cases.
- **Tests trace to the spec.** When the spec follows the `writing-specs` format, every scenario becomes one Tests row: the scenario ID (`R1.2`) in the **Spec** column and the scenario name, unchanged, as the test name. Every scenario in the spec appears in exactly one step. A test the spec has no scenario for (an edge case found while planning) gets `—` in **Spec** and goes to Open questions in the plan summary, so the user can add it to the spec or drop it.
- **Type groups inside a step** follow this fixed order, and a step shows only the groups it has files for: Tests → Config → Migrations → Enums → Models (with factories) → DTOs / value objects → Support / domain classes → AI agents / prompts → Actions → Jobs / events → Controllers / routes (with policies, form requests, and resources) → Frontend → Docs. Inside a group, files go in dependency order: what a file uses comes before it.
- **A file touched in several steps** gets a `####` section in each of them, listing only the rows that step adds or changes.
- **Size stop.** Before writing the steps out, count them. When the plan needs more than 5 behaviour steps (the exempt kinds above don't count) or more than ~12 tests, don't write the plan: send the lead a split proposal instead, with the slices as backlog items (type, title, which spec scenarios each takes), the first slice first. The lead takes it to the user (see Item size in the `backlog` skill), and the plan is written for the first slice only. The project's `AGENTS.md` / `CLAUDE.md` may set its own limits; theirs win.

## Rules

- **One `####` section per file per step**, headed by the file path (or class name for a new class) and its status marker.
- **Status markers**: 🟢 new, 🟡 modified, 🔴 deleted. Use them on files in the at-a-glance table and section headings, and on rows (columns, methods, cases, keys) inside a modified file's tables. A file created in one step and extended in a later one is 🟢 in the first step and 🟡 after.
- **Modified files list only what changes.** Every added, modified, or removed member gets a row with its marker; unchanged members are left out.
- **Methods**: every method gets its full signature and a one-line purpose. Add numbered steps under the table only when the purpose line does not make the logic obvious.
- **Artifact without a template**: use a short bullet list under its `###` heading.
- **Anchors**: link with GitHub-style slugs (lowercase, spaces to `-`, punctuation and emoji dropped; a repeated heading gets `-1`, `-2` in document order). Repeated file headings make the numbering easy to get wrong, so generate the slugs from the heading text with a script instead of typing them, and check every link in Steps and At a glance resolves to a heading.

The plan is done when every behaviour step opens with its Tests group, every spec scenario ID appears in exactly one Tests row, every touched file appears in At a glance and in every step that changes it, every step has its **Run:** line, every table cell is filled (or `?` with the reason), and every link resolves.
