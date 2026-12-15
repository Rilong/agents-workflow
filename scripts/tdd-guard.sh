#!/usr/bin/env bash
# PreToolUse guard for the TDD roles:
#   tester    may write only under tests/
#   developer may write anywhere except tests/
#   ba        may write only under docs/
# Other agents and the main session are not restricted here.
# This is a guardrail against mistakes, not a security boundary (Bash can still write files).

set -euo pipefail

if ! command -v jq >/dev/null 2>&1; then
  echo "rh tdd-guard: jq not found, role guard skipped" >&2
  exit 0
fi

input="$(cat)"
agent_type="$(jq -r '.agent_type // empty' <<<"$input")"
[ -z "$agent_type" ] && exit 0

role="${agent_type##*:}" # "rh:tester" -> "tester"
file="$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty' <<<"$input")"
[ -z "$file" ] && exit 0

root="${CLAUDE_PROJECT_DIR:-$(jq -r '.cwd // empty' <<<"$input")}"
rel="${file#"$root"/}"
rel="${rel#./}"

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
esac

exit 0
