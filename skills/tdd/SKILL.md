---
name: tdd
description: "Test-driven development rules for this workflow: red → green → refactor, one plan step at a time, tests written by tester before developer writes code. Use whenever writing a feature or fixing a bug test-first. Trigger — EN: TDD, test first, red green refactor, failing test, reproduce bug. Українською: TDD, спочатку тест, червоний зелений рефакторинг, тест що падає, відтворити баг."
---

# TDD

## The cycle

Every plan step goes through the same loop. Never skip a phase, never merge two.

| Phase | Who | Done when |
|---|---|---|
| **RED** | `tester` | New tests exist for the step's behaviours and fail **for the expected reason** |
| **GREEN** | `developer` | The step's tests pass with the least code that follows project rules |
| **REFACTOR** | `developer` | Code is clean, tests still green, formatter run |
| **VERIFY** | `tester` | Tester re-runs the tests, runs the module's test directory, adds any missed edge case as a new RED |

## Rules

1. **No production code without a failing test.** The only exceptions: configuration, migrations that a failing test needs (the developer adds them in GREEN), and pure frontend styling.
2. **Tests are the spec.** The developer never edits, deletes or skips a test. A disagreement goes back to the tester, and if they disagree, to the lead.
3. **One behaviour per test.** Name it as a sentence: `it('hides another user\'s contacts')`.
4. **A RED must fail for the right reason.** Missing route, missing class, wrong value: good. Syntax error, broken factory, typo: fix the test first.
5. **Smallest step that can go green.** If a step needs more than ~5 tests or touches more than one module, split it.
6. **Run the narrowest command.** During the cycle run only the step's tests (`--filter` or a path). Run the full suite once at the end of the feature.
7. **Bugs start with a reproducing test.** The tester writes a test that fails because of the bug; only then does the developer fix it.

## What to test in a Laravel + Inertia app

- **Feature tests (default)**: HTTP in, response/redirect/Inertia props and database state out. Include validation errors and authorization (guest, another user).
- **Unit tests**: an Action or a pure class with real logic, called directly.
- **Arch tests**: project-wide rules (for example "controllers don't call the AI SDK"), when the project uses them.
- **Don't test**: the framework (relationships, casts, fillable), private methods, getters with no logic.
- **Fake the edges**: `Http::fake()`, `Queue::fake()`, `Event::fake()`, `Notification::fake()`, the AI SDK's fakes. Never hit a real API.

## Frontend

Vue components are covered through Feature tests on the Inertia props they receive. Add browser or component tests only when the project has them set up and the plan asks for them.
