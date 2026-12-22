# Auto PR

Rules for a pipeline run when the plugin setting **Auto PR** is `on`: the user approves the spec and the plan, and you do the rest, up to an open pull request.

By turning the setting on, the user gave their explicit go-ahead to commit on the item's branch, push that branch and open one pull request per backlog item. It covers only features and bugs that go through this pipeline as a backlog item. Trivial edits and anything outside the pipeline follow the normal rules: no commit or push without asking. If the user says not to commit, push or open a pull request, their word wins over the setting.

Everything not listed here stays as in [SKILL.md](SKILL.md): the agents mode, the roles, the TDD rules and both approval gates. The run stays on while the user answers questions and gates, and ends when the pull request is open or the user stops it.

## Start

1. Run `git status`. If there are uncommitted changes that are not this item's own unfinished work, stop and ask what to do with them. Never commit, stash or discard them yourself.
2. Work on the item's own branch. `/rh:start` creates it; if the work started from a plain request, create it the same way (`<type>/<id>-<kebab-title>` from the up-to-date default branch) and add it to the item's line.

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
| The review is over: its fixes are verified, or there was nothing to fix | the fixes, the review file |

- Before each commit, read `git status` and the diff. Stage the files by name, only those this item changed; never secrets, `.env` files or build output.
- Commit only when the step's tests are green. If a commit hook fails, fix the cause; never use `--no-verify`.

## Build and review

- Run the plan in **Full** mode; don't ask Full or Partly. If the user asked for one part only, commit that part and stop there, without a pull request.
- After the last step, run the plan's Verification section, including the full test suite and the project's own checks. You run them instead of asking the user, unless the project's rules reserve them for the user; then say so in the pull request.
- Always run step 5, Review, also for a bug. Fix every **Must fix** and **Should fix** item. If the fixes changed code or tests, run the full suite again before you push.

## Pull request

1. Check that you are on the item's branch, not the default branch, and that the working tree is clean.
2. Push the branch: `git push -u origin <branch>`.
3. Open the pull request against the default branch (`gh pr create`). If the branch already has an open one, update it instead. The title follows the commit message format. Use the project's pull request template if there is one; otherwise the body has:
   - what changed, as behaviours, with links to the spec, the plan and the review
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

Leave the commits made so far on the branch and don't open the pull request. Once the user answers, continue from the same place. In a new session, `/rh:start <id>` resumes from the item's status and the first unticked step.

## Never

- Merge or approve a pull request, or turn on auto-merge.
- Push to the default branch, force-push, or rewrite pushed commits.
- Skip a gate, weaken a test, or add a backlog item without the user's yes.
