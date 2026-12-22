#!/usr/bin/env bash
# Role guard for the TDD agents, run as a PreToolUse and PostToolUse hook.
#
# File edits (Write, Edit, MultiEdit, NotebookEdit), checked before the edit:
#   tester    may write only under tests/
#   developer may write anywhere except tests/
#   ba        may write only under docs/
#   reviewer  may write only the review file, *-review.md
#
# Bash, developer only: tests/ is frozen during GREEN and REFACTOR.
#   PreToolUse  copies tests/ to a snapshot.
#   PostToolUse compares tests/ with the snapshot. If the command changed,
#               added or deleted anything there (sed -i, >, tee, cp, mv, rm,
#               git checkout, a script...), it restores tests/ from the
#               snapshot and tells the developer the change was reverted.
#
# Other agents and the main session are not restricted here.
# This is a guardrail against mistakes, not a security boundary.

set -euo pipefail

if ! command -v jq >/dev/null 2>&1; then
  echo "rh tdd-guard: jq not found, role guard skipped" >&2
  exit 0
fi

input="$(cat)"
agent_type="$(jq -r '.agent_type // empty' <<<"$input")"
[ -z "$agent_type" ] && exit 0

role="${agent_type##*:}" # "rh:tester" -> "tester"
event="$(jq -r '.hook_event_name // "PreToolUse"' <<<"$input")"
tool="$(jq -r '.tool_name // empty' <<<"$input")"
root="${CLAUDE_PROJECT_DIR:-$(jq -r '.cwd // empty' <<<"$input")}"

deny() {
  jq -n --arg reason "$1" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: $reason
    }
  }'
  exit 0
}

# --- Bash: freeze tests/ for the developer ---------------------------------

if [ "$tool" = "Bash" ]; then
  [ "$role" = "developer" ] || exit 0
  [ -n "$root" ] || exit 0
  tests="$root/tests"

  session="$(jq -r '.session_id // "nosession"' <<<"$input")"
  call="$(jq -r '.tool_use_id // "nocall"' <<<"$input")"
  state="${TMPDIR:-/tmp}/rh-tdd-guard/${session//\//_}/${call//\//_}"

  case "$event" in
    PreToolUse)
      rm -rf "$state"
      mkdir -p "$state"
      if [ -d "$tests" ]; then
        cp -a "$tests" "$state/tests"
      else
        touch "$state/absent"
      fi
      ;;
    PostToolUse)
      [ -d "$state" ] || exit 0
      changed=""
      if [ -f "$state/absent" ]; then
        [ -e "$tests" ] && changed="tests/ (created)"
      elif [ ! -d "$tests" ]; then
        changed="tests/ (deleted)"
      else
        changed="$(diff -rq "$state/tests" "$tests" 2>&1 \
          | sed -e "s#$state/tests#tests#g" -e "s#$tests#tests#g" | head -n 20 || true)"
      fi

      if [ -n "$changed" ]; then
        rm -rf "$tests"
        [ -d "$state/tests" ] && cp -a "$state/tests" "$tests"
        rm -rf "$state"
        jq -n --arg reason "TDD: tests/ is frozen during GREEN and REFACTOR. Your last command changed it, so tests/ was restored to how it was before the command:
$changed
Never change tests to make them pass. If a test looks wrong, message tester with the reason." '{
          decision: "block",
          reason: $reason
        }'
        exit 0
      fi
      rm -rf "$state"
      ;;
  esac
  exit 0
fi

# --- File edits ------------------------------------------------------------

[ "$event" = "PreToolUse" ] || exit 0
file="$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$input")"
[ -z "$file" ] && exit 0

rel="${file#"$root"/}"
rel="${rel#./}"

case "$role" in
  tester)
    [[ "$rel" == tests/* ]] || deny "TDD: tester writes only under tests/. '$rel' is application code: describe the needed change in your handover to developer."
    ;;
  developer)
    [[ "$rel" == tests/* ]] && deny "TDD: developer never edits tests ('$rel'). If a test looks wrong, message tester with the reason."
    ;;
  ba)
    [[ "$rel" == docs/* ]] || deny "ba writes only plan and spec files under docs/ ('$rel')."
    ;;
  reviewer)
    [[ "$rel" == *-review.md ]] || deny "reviewer writes only the review file, <feature>-review.md ('$rel'). Report the finding instead of fixing it."
    ;;
esac

exit 0
