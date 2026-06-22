#!/usr/bin/env bash
# Safe push to Overleaf via the direct Git bridge.
#
# Usage: push.sh <local-dir> [commit-message]
#
# Stages all changes, commits (if any), rebases on top of edits made in the
# Overleaf web editor, then pushes. After it returns, just refresh Overleaf.
set -euo pipefail

dir="${1:?Usage: push.sh <local-dir> [commit-message]}"
msg="${2:-Update from Claude}"

cd "$dir"

# Determine the branch the bridge tracks (main on modern Overleaf).
branch="$(git rev-parse --abbrev-ref HEAD)"

git add -A
if ! git diff --cached --quiet; then
  git commit -q -m "$msg"
else
  echo "No local changes to commit."
fi

# Absorb any in-browser Overleaf edits, then push.
git pull --rebase origin "$branch"
git push origin "$branch"

echo
echo "Pushed to Overleaf ($branch). Refresh the project (and Recompile) to see changes."
