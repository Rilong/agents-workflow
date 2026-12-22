---
name: auto
description: "Take one backlog item to an open pull request: the user approves the spec and the plan, the agent does the rest, including commits, push and the PR. Only the user starts it, as /rh:auto <id>."
argument-hint: "<backlog id, e.g. 12>"
disable-model-invocation: true
---

# Auto run to a pull request

Take backlog item **#$ARGUMENTS** to an open pull request.

The user running this command is their explicit go-ahead to commit on the item's branch, push that branch and open one pull request, for this item only. If the user did not run it by name, stop: the normal rules apply (no commit, no push).

This is the `agent-orchestration` pipeline with the changes below. Everything not listed here stays the same: the agents mode, the roles, the TDD rules and both approval gates. The run stays on while the user answers questions and gates, and ends when the pull request is open or the user stops it.

## Start

1. Run `git status`. If there are uncommitted changes that are not this item's own unfinished work, stop and ask what to do with them. Never commit, stash or discard them yourself.
2. Follow the steps in [start](../start/SKILL.md) with this item's ID: its questions to the user, the branch, and the pipeline phase for the item's status.

## Gates

Both hard gates stay. End your turn and wait for the user at:

- **1a. Approve spec**
- **3. Approve** the plan and its test list

An item that is already `grilled` or `planned` has passed the gates before that status. A bug has neither gate. After gate 3 (or straight away for a bug), go on to the pull request without asking, unless a [stop](#stops) applies.

## Commits

Only the lead commits, with messages in the `git-commit-messages` format. Its rules about asking first and showing the diff first are covered by the user's go-ahead; the others stay.

| When | Commit |
|---|---|
| The spec is approved | spec, glossary terms, ADRs, backlog |
| The plan is approved | plan, backlog |
| A step is verified and its box is ticked | the step's tests and code, the plan, the backlog if it changed |
| A bug fix is verified | the reproducing test, the fix, the backlog |
| Review fixes are verified | the fixes |

- Before each commit, read `git status` and the diff. Stage the files by name, only those this item changed; never secrets, `.env` files or build output.
- Commit only when the step's tests are green. If a commit hook fails, fix the cause; never use `--no-verify`.

## Build and review

- Run the plan in **Full** mode; don't ask Full or Partly.
- After the last step, run the plan's Verification section, including the full test suite and the project's own checks. You run them instead of asking the user, unless the project's rules reserve them for the user; then say so in the pull request.
- Always run step 5, Review, also for a bug. Fix every **Must fix** and **Should fix** item. If the fixes changed code or tests, run the full suite again before you push.

## Pull request

1. Check that you are on the item's branch, not the default branch, and that the working tree is clean.
2. Push the branch: `git push -u origin <branch>`.
3. Open the pull request against the default branch (`gh pr create`). If the branch already has an open one, update it instead. The title follows the commit message format. Use the project's pull request template if there is one; otherwise the body has:
   - what changed, as behaviours, with links to the spec and the plan
   - the checks you ran and their results
   - anything the user should look at closely: decisions made during the build, review nits left open
   - follow-ups and out-of-scope points
4. Add the pull request to the item's line in the backlog, leave its status at `review`, commit and push.
5. Report to the user: the link, the test result, and the follow-ups offered as backlog items. Add only those the user approves.

If `gh` is missing or not signed in, push the branch and give the user the link to open the pull request.

The run is over. Later commits need the user's go-ahead again. The item moves to **Done** when the user says it is merged.

## Stops

Stop, say what happened with a proposed way out, and wait for the user when:

- the plan contradicts the spec, the code, the project's rules or an ADR, or a step cannot work as written
- `devil` has an objection that `ba` could not resolve
- the work needs a dependency, a migration or a module the approved plan doesn't have
- a step is still red after three attempts at GREEN, or a full-suite failure is not caused by this work
- a **Must fix** item is left after two review rounds
- a push is rejected

Leave the commits made so far on the branch and don't open the pull request. Once the user answers, continue from the same place. In a new session, `/rh:auto <id>` resumes from the item's status and the first unticked step.

## Never

- Merge or approve a pull request, or turn on auto-merge.
- Push to the default branch, force-push, or rewrite pushed commits.
- Skip a gate, weaken a test, or add a backlog item without the user's yes.
