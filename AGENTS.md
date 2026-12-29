# agents-workflow

This repo is a Claude Code plugin (`rh`) and its own marketplace. See `README.md` for what it does.

## Layout

- `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`: plugin manifest and marketplace entry. Bump `version` in `plugin.json` on every change users should receive.
- `agents/*.md`: agent definitions. Plugin agents ignore `hooks`, `mcpServers` and `permissionMode` in frontmatter.
- `skills/*/SKILL.md`: process skills only. Stack-specific skills belong to Laravel Boost in each project, not here.
- `hooks/hooks.json` + `scripts/tdd-guard.sh`: role guard for file edits.

## Rules for changes

- Keep the plugin project-agnostic: no paths, module names or conventions of a specific app. Agents must defer to the project's `AGENTS.md` / `CLAUDE.md` and ADRs.
- Before committing, run `claude plugin validate .` and the guard's smoke test in `scripts/test-tdd-guard.sh`.
- Commit messages follow the `git-commit-messages` skill.
