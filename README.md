# overleaf-git

Install the skill, then tell your agent (**Claude Code** or **Codex**) to write your paper into Overleaf:

```bash
git clone https://github.com/scao7/overleaf-git.git && cd overleaf-git && ./install.sh
```

(installs into `~/.claude` and `~/.codex`; restart your agent afterward)

```
> Use overleaf-git to connect https://www.overleaf.com/project/XXXX
  and draft the results section from ./experiments.
```

That's it. The agent clones your Overleaf project over Git, drafts `results.tex` from your data,
and pushes — **refresh Overleaf and it's there.** No browser, no MCP; every `git push` lands
instantly.

装好 skill，再用一句话让 agent 把论文写进 Overleaf：上面一行 clone + `./install.sh` 安装、重启
agent，然后让它连项目 + 起草。它通过 Git 直连你的 Overleaf，push 即生效，不开浏览器、不用 MCP。

## Setup

1. Overleaf → Account Settings → **Git Integration** → generate a token (`olp_…`).
2. Hand it to the agent (or run `scripts/connect.sh <url> <dir> <token>` yourself once).

## Notes

- Requires a **paid** Overleaf plan (Git integration). Free tier has no Git bridge.
- The token is stored only in your **OS keychain** — never in a file or commit. Rotate it if exposed.
- Update later with `git pull` (symlinked install picks it up automatically).

MIT
