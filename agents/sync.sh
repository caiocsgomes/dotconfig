#!/usr/bin/env bash
# Link global agent instructions and skills into OpenCode, Claude Code, and Codex.
# Run this on a new machine, or after you add or remove a skill folder.
# Edits to AGENTS.md or existing SKILL.md files apply at once through the symlinks.

set -euo pipefail
shopt -s nullglob

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

# 1. Link global instructions to each tool's expected path.
mkdir -p "$CONFIG/opencode" "$HOME/.claude" "$HOME/.codex"
ln -sfn "$CONFIG/agents/AGENTS.md" "$CONFIG/opencode/AGENTS.md"
ln -sfn "$CONFIG/agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
ln -sfn "$CONFIG/agents/AGENTS.md" "$HOME/.codex/AGENTS.md"

# 2. Targets: ~/.agents/skills (OpenCode, Codex) and ~/.claude/skills (Claude Code).
TARGETS=("$HOME/.agents/skills" "$HOME/.claude/skills")

# 3. Sources: personal skills in ~/.config and optional local work skills outside git.
SOURCES=("$CONFIG/agents/skills" "$HOME/code/work-skills")

for target in "${TARGETS[@]}"; do
  mkdir -p "$target"

  # Remove broken symlinks left behind by deleted skills.
  for link in "$target"/*; do
    [ -L "$link" ] && [ ! -e "$link" ] && rm "$link"
  done

  # Link each skill folder that contains a SKILL.md file.
  for src in "${SOURCES[@]}"; do
    [ -d "$src" ] || continue
    for skill in "$src"/*/; do
      [ -f "${skill}SKILL.md" ] || continue
      skill="${skill%/}"
      ln -sfn "$skill" "$target/$(basename "$skill")"
    done
  done
done

echo "Synced AGENTS.md and skills."
