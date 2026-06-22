# overleaf-git

**Write your paper into Overleaf from your AI coding agent — over Git, no browser, no MCP.**
**用 AI 编程助手通过 Git 直接读写 Overleaf 论文 —— 不开浏览器、不用 MCP。**

A self-contained [Agent Skill](https://developers.openai.com/codex/skills) that works in both
**Claude Code** and **Codex**. You finished your experiments and want to turn the results into
a paper? Connect your Overleaf project and let the agent draft, push, and iterate with you —
every `git push` lands in Overleaf **instantly** (no manual Sync).

做完实验、想把结果写成论文时，用它连上你的 Overleaf 项目：助手帮你起草 `results.tex`、推送、
和合作者反复迭代。每次 `git push` **立即生效**，无需手动 Sync。

---

## Why / 为什么

Overleaf has a **direct Git bridge** (`git.overleaf.com/<id>`) on paid plans. That turns your
paper into an ordinary git repo — exactly what a coding agent is best at. This skill wraps it
with secure token storage and a safe push helper.

| | This skill (direct Git bridge) | Browser / fetch automation | Overleaf's GitHub sync |
|---|---|---|---|
| Push lands in Overleaf | 🟢 instantly, no manual Sync | 🟡 one HTTP hop | 🔴 **manual pull each time** |
| Stability | 🟢 official, stable | 🔴 breaks on UI/endpoint change | 🟢 official |
| Version control | 🟢 full git history/diff/branches | 🔴 none | 🟢 git |
| Browser / extra creds | 🟢 none (git token only) | 🔴 logged-in browser session | 🟡 GitHub account |
| Cost | 🔴 paid Overleaf (Git integration) | 🟢 free tier | 🔴 paid |

中文：付费版 Overleaf 自带 **Git 直连桥**，把论文变成普通 git 仓库——这正是编程助手的主场。
相比浏览器自动化（脆、有 ToS 风险）和 GitHub 同步（每次要手动 pull），直连桥**稳定、有版本控制、
push 即生效**。代价是需要付费档的 Git integration。

## Requirements / 前置

- A **paid Overleaf plan with Git integration** (the bridge). Free tier has no bridge.
- `git` installed. macOS (Keychain) or Linux (libsecret) for secure token storage.
- Claude Code and/or Codex.

## Install / 安装

Clone the repo, then drop it into your agent's skills folder (symlink keeps it updated):

```bash
git clone https://github.com/scao7/overleaf-git.git
cd overleaf-git
./install.sh          # symlinks into ~/.claude/skills and ~/.codex/skills (whichever exist)
```

Or install manually / 或手动安装:

```bash
# Claude Code
ln -s "$PWD" ~/.claude/skills/overleaf-git
# Codex
ln -s "$PWD" ~/.codex/skills/overleaf-git
```

Restart the agent. The skill auto-triggers when you ask to write to Overleaf.
重启助手即可；当你说"把结果写进 Overleaf"时会自动触发。

## Quick start / 快速上手

1. In Overleaf: **Account Settings → Git Integration / Authentication Tokens → Generate**
   (a token like `olp_…`). 在 Overleaf 账户设置里生成 Git token。
2. Tell your agent: *"Use overleaf-git to connect my Overleaf project
   https://www.overleaf.com/project/XXXX and draft the results section from ./experiments."*
3. The agent runs:
   ```bash
   scripts/connect.sh https://www.overleaf.com/project/XXXX ~/my-paper olp_XXXX
   # edit .tex ...
   scripts/push.sh ~/my-paper "draft results section"
   ```
4. Refresh Overleaf — your changes are there. 刷新 Overleaf 就能看到。

## Security / 安全

- The token is stored **only in your OS keychain** (`git credential approve`) — never in a
  file, a remote URL, or a commit. Token 只进系统钥匙串，绝不落明文。
- A token grants full read/write to the project — treat it like a password. **Rotate it** in
  Overleaf if it was ever exposed. 一旦泄露，去 Overleaf 重新生成并吊销旧的。

## How it works / 原理

`connect.sh` extracts the 24-hex project id from the URL, caches the token in the keychain, and
`git clone`s `https://git@git.overleaf.com/<id>` with a clean (token-free) remote URL.
`push.sh` stages → commits → `git pull --rebase` (to absorb edits made in the Overleaf web
editor) → `git push`. That's it — plain git against Overleaf's own bridge.

## License

MIT — see [LICENSE](LICENSE).
