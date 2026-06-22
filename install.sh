#!/usr/bin/env bash
# Install the overleaf-git skill for Claude Code and/or Codex by symlinking this
# repo into the agent's skills directory. Symlinks keep it updated on `git pull`.
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
name="overleaf-git"
installed=0

install_one() {
  local home="$1" label="$2"
  [ -d "$home" ] || return 0          # only if that agent's home exists
  mkdir -p "$home/skills"
  ln -sfn "$src" "$home/skills/$name"
  echo "Installed for $label  ->  $home/skills/$name"
  installed=1
}

install_one "$HOME/.claude" "Claude Code"
install_one "$HOME/.codex"  "Codex"

if [ "$installed" -eq 0 ]; then
  echo "No ~/.claude or ~/.codex found. Install Claude Code or Codex first, then re-run." >&2
  exit 1
fi
echo "Done. Restart your agent so it picks up the skill."
