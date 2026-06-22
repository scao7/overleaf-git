---
name: overleaf-git
description: Read and write an Overleaf paper from your AI coding agent via Overleaf's direct Git bridge (git.overleaf.com) — no browser, no MCP, no third-party services. Use this when you've finished experiments and want to write/draft the results into a paper, edit or append LaTeX in an existing Overleaf project, or sync tables/figures/numbers into a draft and collaborate with co-authors. Pushing lands in Overleaf instantly (no manual Sync). Works in Claude Code and Codex. Requires a paid Overleaf plan with Git integration. Self-contained; guides first-time setup.
---

# overleaf-git

Drive an existing Overleaf paper as a normal local git repo. `git push` lands in Overleaf
**instantly** — no manual "Sync", no browser, no MCP. Native mode for a coding agent: local
`.tex` files + git.

**Typical flow:** you finished your experiments → you want to turn results into a paper →
use this skill to connect the Overleaf project, draft `results.tex` from your data, push, and
iterate collaboratively with co-authors.

## Self-contained — needs / downloads
- Needs only: system **`git`** (+ the user's Overleaf **Git token** on first connect).
- Downloads **nothing**: no third-party repos, npm/pip packages, or MCP servers.
- `connect.sh` clones only the **user's own Overleaf project** (you need a local copy to push from).
- Files: `SKILL.md`, `scripts/connect.sh`, `scripts/push.sh`.

## When to use
- "I'm done with experiments, draft the paper / results section into my Overleaf."
- Edit / append LaTeX, tables, figures, numbers into an existing Overleaf project.
- Continuously sync new experiment outputs into a draft (can be scheduled/unattended).

---

## Guided first-time setup — walk the user through it
Do this interactively; ask for what you don't have.

1. **Prerequisite.** Confirm the project is on a **paid Overleaf plan with Git integration**.
   If free-tier: stop and explain the bridge is unavailable (options: GitHub-sync with manual
   pull, or a community tool with cookie/ToS caveats).
2. **Project URL.** Ask for `https://www.overleaf.com/project/<24-hex-id>` (bare id also OK).
3. **Git token.** Guide: Overleaf → avatar → **Account Settings** → **Git Integration /
   Authentication Tokens** → Generate → copy (`olp_…`).
4. **Connect:** `scripts/connect.sh <project-url-or-id> <local-dir> [olp_token]`
   — extracts the id, stores the token in the OS keychain (never plaintext / never in
   `.git/config`), clones with a clean URL.
5. **Verify:** add a sentinel line to `main.tex`, push, have the user refresh Overleaf +
   Recompile and confirm it shows in the PDF, then remove it.

> Security: never put the token in a file, URL, or commit. If a token was ever pasted in chat,
> tell the user to **regenerate it in Overleaf and revoke the old one**.

## Daily loop (edit → push)
```
scripts/push.sh <local-dir> "commit message"
```
Stages, commits, **`git pull --rebase`** (absorbs edits made in the Overleaf web editor), then
pushes. The user just **refreshes Overleaf** (and Recompiles) afterward.

## Drafting results into the paper
- Read results from the experiment repo/dir (logs/csv/json/figures) — ask for its path.
- Write into a **section file** (`main.tex` does `\input{results.tex}`) so edits stay isolated.
- Commit figures too; reference with relative paths.
- Show `git diff` before pushing — the collaborative review gate.

## Gotchas
- **Branch is `main`** on the bridge (push.sh auto-detects).
- **Non-fast-forward** = edited in the Overleaf web editor since last pull → `pull --rebase`
  then push (push.sh does this).
- **Push is instant, no manual Sync** — the whole advantage over Overleaf's GitHub-sync.
- Don't `\input` an unverified heavy file into `main.tex` mid-draft; land the section first.
- If `latexmk`/`tectonic` is installed, pre-compile before push to catch errors cheaply.
