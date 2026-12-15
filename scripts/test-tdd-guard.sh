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

check wf:tester    /p/tests/Feature/ContactTest.php allow
check wf:tester    /p/app/Domain/Contacts/Actions/X.php deny
check wf:developer /p/app/Domain/Contacts/Actions/X.php allow
check wf:developer /p/tests/Unit/XTest.php deny
check wf:ba        /p/docs/features/x/x-plan.md allow
check wf:ba        /p/app/X.php deny
check ""           /p/tests/Unit/XTest.php allow
check Explore      /p/tests/Unit/XTest.php allow
exit $fail
