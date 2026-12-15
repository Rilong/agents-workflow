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
check ""           /p/tests/Unit/XTest.php allow
check Explore      /p/tests/Unit/XTest.php allow
exit $fail
