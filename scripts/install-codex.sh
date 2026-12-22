#!/usr/bin/env bash
# Copy the Codex version of the workflow into a project.
#   scripts/install-codex.sh /path/to/project
# Agents go to <project>/.codex/agents/, skills to <project>/.agents/skills/.
# Re-run after updating this repo. Existing files with the same names are overwritten.
set -euo pipefail

target="${1:?usage: install-codex.sh /path/to/project}"
here="$(cd "$(dirname "$0")/.." && pwd)"

mkdir -p "$target/.codex/agents" "$target/.agents/skills"
cp "$here"/.codex/agents/*.toml "$target/.codex/agents/"
for skill in "$here"/skills/*/; do
  name="$(basename "$skill")"
  rm -rf "$target/.agents/skills/$name"
  cp -R "$skill" "$target/.agents/skills/$name"
done

# Codex has no plugin settings: fix the agents mode to plain subagents, Auto PR off.
find "$target/.agents/skills" -name '*.md' -exec sed -i.bak \
  -e 's/\${user_config\.agents_mode}/subagents/g' \
  -e 's/\${user_config\.inline_review}/subagent/g' \
  -e 's/\${user_config\.auto_pr}/off/g' {} \;
find "$target/.agents/skills" -name '*.md.bak' -delete

if [ ! -f "$target/.codex/config.toml" ]; then
  cp "$here/.codex/config.toml" "$target/.codex/config.toml"
fi

echo "Installed Codex agents and skills into $target"
