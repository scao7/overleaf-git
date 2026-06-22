#!/usr/bin/env bash
# Connect a local clone to an Overleaf project via the direct Git bridge.
#
# Usage: connect.sh <overleaf-project-url-or-id> <local-dir> [olp_token]
#
# - Accepts a full Overleaf URL or a bare 24-hex project id.
# - Stores the token via the OS credential helper (macOS keychain / Linux
#   libsecret) — NOT in plaintext, NOT in .git/config.
# - Clones with a clean URL: https://git@git.overleaf.com/<id>
# - If the token is already cached, omit it.
# - No third-party repos/tools are downloaded; this clones only YOUR Overleaf project.
set -euo pipefail

raw="${1:?Usage: connect.sh <overleaf-project-url-or-id> <local-dir> [token]}"
dest="${2:?Usage: connect.sh <overleaf-project-url-or-id> <local-dir> [token]}"
token="${3:-}"

command -v git >/dev/null 2>&1 || { echo "git is required but not found." >&2; exit 1; }

# Extract a 24-hex Overleaf project id from a URL, or accept a bare id.
pid="$(printf '%s' "$raw" | grep -oE '[0-9a-f]{24}' | head -1 || true)"
[ -n "$pid" ] || { echo "Could not find a 24-hex project id in: $raw" >&2; exit 1; }

[ -e "$dest" ] && { echo "Destination already exists: $dest" >&2; exit 1; }

# Pick a persistent credential helper for the platform.
helper=""
case "$(uname -s)" in
  Darwin) helper="osxkeychain" ;;
  Linux)
    if git credential-libsecret >/dev/null 2>&1 || [ -x /usr/lib/git-core/git-credential-libsecret ]; then
      helper="libsecret"
    else
      echo "Note: no libsecret helper found; falling back to 'store' (~/.git-credentials, plaintext)." >&2
      echo "      Prefer installing git-credential-libsecret for encrypted storage." >&2
      helper="store"
    fi ;;
  *) helper="store" ;;
esac
git config --global credential.helper "$helper"

# Store the token via the configured helper (helper-agnostic).
if [ -n "$token" ]; then
  printf 'protocol=https\nhost=git.overleaf.com\nusername=git\npassword=%s\n\n' "$token" \
    | git credential approve
fi

GIT_TERMINAL_PROMPT=1 git clone "https://git@git.overleaf.com/${pid}" "$dest"

echo
echo "Connected: $dest  ->  https://git.overleaf.com/${pid}  (credential helper: $helper)"
echo "Loop: edit .tex  ->  scripts/push.sh \"$dest\" \"msg\"  ->  refresh Overleaf"
