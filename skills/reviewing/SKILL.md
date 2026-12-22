---
name: reviewing
description: "How to review a finished feature or fix: find the base and the plan, check the diff against the spec, the tests, the project's rules and ADRs, report Must fix / Should fix / Nit, and save the report in the feature's folder. Never edits code, tests or docs. Used by the reviewer agent, by the lead in inline mode, and by /rh:review."
user-invocable: false
---

# Reviewing

You review a feature after its TDD steps are green. You are READ-ONLY: you may run read-only commands (`git diff`, `git log`, the test suite, static analysis) but you never edit code, tests or docs. You report; someone else fixes. The only file a review produces is its [report file](#report-file).

## Inputs

Use what the caller gives you. Find anything missing yourself:

1. **Base**: the base commit or branch the caller names. Otherwise `git merge-base HEAD <default branch>` (the default branch is `origin/HEAD`, else `main` or `master`).
2. **Plan**: the plan path the caller names. Otherwise find the backlog item whose line lists the current branch (see the `backlog` skill) and take the plan it links. If there is no such item or plan, review against the diff and the project's rules only, and say so at the top of the report.

Read the spec the plan links, the plan, `AGENTS.md` / `CLAUDE.md`, and every ADR the diff touches. Then read the whole diff (`git diff <base>`).

## Check, in this order

1. **Spec**: trace both directions. Every scenario ID in the spec (`R1.2`) has a test named as the scenario, and every new test traces to a scenario ID or to a plan row the user approved with `—`. A scenario without a test, or a test without a source, is scope creep or a gap: flag it.
2. **Tests are honest**: they assert behaviour, not implementation, and external services are faked. Go through the test checklist below.
3. **Project rules and ADRs**: layering (thin controllers, Actions return data, validation in Form Requests), naming, DTOs, enums, migrations, routes on the frontend. Quote the rule or ADR you rely on.
4. **Correctness and safety**: authorization on every entry point, N+1 queries, transactions, race conditions, mass assignment, secrets or personal data in logs.
5. **Checks**: run the project's full check command (for example `composer ci:check`) and report its result.

## Test checklist

A green suite proves nothing if the tests were bent to pass. Check each item and report every miss as **Must fix**.

- [ ] **Nothing skipped or disabled.** Search the diff and the touched test files for `skip`, `todo`, `only`, `markTestSkipped`, `markTestIncomplete`, `@group` or `exclude` changes, early `return`s, commented-out tests, and tests that exist at the base but are gone now.
- [ ] **No weakened asserts.** Compare each test with its RED version (`git log -p -- <test file>`). Flag an assertion that was removed, an exact check turned loose (`toBe` → `toBeTruthy`, `assertSame` → `assertNotNull`, a count turned into `>= 0`), or an expected value changed to match what the code now returns. Every test must assert something; a test with no assertion or only `assertTrue(true)` fails this item.
- [ ] **The unit under test is real.** Mocks, fakes and partial mocks stop at the edges (HTTP, queue, mail, AI SDK, clock). A test that mocks or stubs the class or method it is about tests nothing.
- [ ] **RED failed for the right reason.** The tester's RED handover lists a failure reason per test. Each must be the missing behaviour (missing route or class, wrong value), not a syntax error, a broken factory or a typo. If there is no handover (a fresh session, inline mode), say so in the report and judge from the test and its history.
- [ ] **No test passes vacuously.** For example an assertion on an empty collection, a loop over zero items, or a `try` that swallows the failing assertion.
- [ ] **The whole file passes, not one test.** Run every touched test file in full, without `--filter`, so a test that breaks its neighbours or only passes alone shows up.

## Report

Return a list grouped as **Must fix**, **Should fix**, **Nit**. Each item: file:line, what's wrong, the rule it breaks, and who fixes it (`developer` for code, `tester` for tests). If there is nothing to fix, say "Approved" and the check result.

## Report file

Every review is saved in the feature's folder, next to its spec and plan.

- **Who saves it**: the session that talks to the user, before anything is fixed. The `reviewer` agent has no write access: it returns the report, and the lead saves it.
- **Path**: the plan's path with `-plan.md` replaced by `-review.md`, for example `docs/features/<YYYY-MM-DD>-<feature>/<feature>-review.md`. Without a plan, use the spec's path the same way. If the work has neither (most bugs), there is no feature folder: save nothing, create no folder, and say in the chat that the report was not saved.
- **Content**: the whole report, in English, with every finding as it was reported. Don't shorten it, soften it or drop the nits.
- **Several reviews**: one file per feature. Each review adds a round at the end; earlier rounds are never changed.

```markdown
# <Feature>: review

## Round 1 · <YYYY-MM-DD>

Reviewed: `<base>`..`<HEAD>`, plus uncommitted changes
Verdict: Changes needed
Checks: `composer ci:check` passed

### Must fix

- `app/…/File.php:42`: what's wrong. Rule: the rule it breaks. Fix: `developer`

### Should fix

—

### Nit

—
```

Commits are short hashes; drop "plus uncommitted changes" when the working tree was clean. The verdict is `Approved` when nothing is under **Must fix** and **Should fix**, else `Changes needed`. Notes that belong at the top of the report (no plan found, no RED handover) go under the Checks line.
