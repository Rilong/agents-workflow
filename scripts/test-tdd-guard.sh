#!/usr/bin/env bash
# Smoke test for tdd-guard.sh: prints PASS/FAIL per case, exits 1 on any failure.
set -uo pipefail
guard="$(dirname "$0")/tdd-guard.sh"
fail=0

check() { # agent_type file expected(allow|deny)
  out="$(printf '{"agent_type":"%s","cwd":"/p","tool_input":{"file_path":"%s"}}' "$1" "$2" | CLAUDE_PROJECT_DIR=/p "$guard")"
  if [[ "$out" == *'"deny"'* ]]; then got=deny; else got=allow; fi
  if [ "$got" = "$3" ]; then echo "PASS $1 $2 → $got"; else echo "FAIL $1 $2 → $got (want $3)"; fail=1; fi
}

check rh:tester    /p/tests/Feature/ContactTest.php allow
check rh:tester    /p/app/Domain/Contacts/Actions/X.php deny
check rh:developer /p/app/Domain/Contacts/Actions/X.php allow
check rh:developer /p/tests/Unit/XTest.php deny
check rh:ba        /p/docs/features/x/x-plan.md allow
check rh:ba        /p/app/X.php deny
check rh:reviewer  /p/docs/features/x/x-review.md allow
check rh:reviewer  /p/docs/features/x/x-plan.md deny
check rh:reviewer  /p/app/X.php deny
check rh:reviewer  /p/tests/Unit/XTest.php deny
check ""           /p/tests/Unit/XTest.php allow
check Explore      /p/tests/Unit/XTest.php allow

# Bash freeze: developer commands that touch tests/ are reverted after they run.
proj="$(mktemp -d)"
export TMPDIR="$(mktemp -d)"
trap 'rm -rf "$proj" "$TMPDIR"' EXIT

bash_case() { # name agent_type command expected(kept|reverted)
  rm -rf "$proj/tests" "$proj/app"
  mkdir -p "$proj/tests/Unit" "$proj/app"
  echo 'expect(1)->toBe(1);' >"$proj/tests/Unit/XTest.php"
  before="$(cd "$proj" && find tests -type f -exec cat {} + | sha256sum)"
  ev() { printf '{"hook_event_name":"%s","agent_type":"%s","session_id":"s","tool_use_id":"t","cwd":"%s","tool_name":"Bash","tool_input":{"command":"x"}}' "$1" "$2" "$proj"; }
  ev PreToolUse "$2" | CLAUDE_PROJECT_DIR="$proj" "$guard" >/dev/null
  (cd "$proj" && bash -c "$3")
  out="$(ev PostToolUse "$2" | CLAUDE_PROJECT_DIR="$proj" "$guard")"
  after="$(cd "$proj" && find tests -type f -exec cat {} + 2>/dev/null | sha256sum)"
  if [[ "$out" == *'"block"'* && "$before" == "$after" ]]; then got=reverted
  elif [ -z "$out" ]; then got=kept
  else got="broken (out=$out)"; fi
  if [ "$got" = "$4" ]; then echo "PASS bash $2 $1 → $got"; else echo "FAIL bash $2 $1 → $got (want $4)"; fail=1; fi
}

bash_case "sed -i"      rh:developer "sed -i 's/1)/2)/' tests/Unit/XTest.php"      reverted
bash_case "redirect"    rh:developer "echo '' > tests/Unit/XTest.php"              reverted
bash_case "tee new"     rh:developer "echo x | tee tests/Unit/NewTest.php >/dev/null" reverted
bash_case "rm"          rh:developer "rm tests/Unit/XTest.php"                     reverted
bash_case "rm -rf dir"  rh:developer "rm -rf tests"                                reverted
bash_case "app write"   rh:developer "echo '<?php' > app/X.php"                    kept
bash_case "read tests"  rh:developer "cat tests/Unit/XTest.php >/dev/null"         kept
bash_case "tester edit" rh:tester    "echo '' > tests/Unit/XTest.php"              kept
exit $fail
