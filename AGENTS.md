# overleaf-git — agent instructions

This repo is an Agent Skill (see `SKILL.md`) usable by Claude Code and Codex. If your agent
does not load Agent Skills, this file gives the same guidance.

**Purpose:** read/write an existing Overleaf paper via Overleaf's direct Git bridge. Use it
when the user has finished experiments and wants to draft results into a paper, edit LaTeX in
an Overleaf project, or sync tables/figures into a draft. `git push` lands in Overleaf
instantly — no browser, no MCP.

**Setup (guide the user):**
1. Requires a paid Overleaf plan with Git integration. Get a token: Overleaf → Account
   Settings → Git Integration / Authentication Tokens → Generate (`olp_…`).
2. Connect: `scripts/connect.sh <overleaf-project-url-or-id> <local-dir> [olp_token]`
   (stores the token in the OS keychain, never plaintext; clones a clean URL).

**Edit loop:** edit `.tex` in the local clone → `scripts/push.sh <local-dir> "message"` →
user refreshes Overleaf. `push.sh` rebases on web-editor edits before pushing.

**Rules:** branch is `main`; never write the token to a file/URL/commit; if a token was
exposed, tell the user to rotate it; keep agent edits in a `\input`-ed section file to avoid
clobbering co-authors.
