---
name: review
description: "Review the current branch in this session: find its base and plan, run the reviewing checklist, report Must fix / Should fix / Nit, and save the report in the feature's folder. Fixes nothing. Run as /rh:review, for example in a fresh session."
disable-model-invocation: true
---

# Review

Review the current branch with the `reviewing` skill.

1. Take the base and the plan from the user's words after the command, if any: $ARGUMENTS. Find the rest as the `reviewing` skill's Inputs section says.
2. Run the `reviewing` skill yourself, in this session. Do not edit any code, tests or docs.
3. Save the report as the skill's Report file section says. It is the only file you write; do not commit it.
4. Report the findings in the skill's format with the path of the report file, then stop. The user decides what to fix and how.
