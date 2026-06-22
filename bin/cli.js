#!/usr/bin/env node
// Installs the overleaf-git Agent Skill into the skills dir of every supported
// agent found on this machine (Claude Code: ~/.claude, Codex: ~/.codex).
// Usage: npx overleaf-git
'use strict';
const fs = require('fs');
const os = require('os');
const path = require('path');

const NAME = 'overleaf-git';
const pkgRoot = path.resolve(__dirname, '..');
const ITEMS = ['SKILL.md', 'AGENTS.md', 'scripts'];

function copyRecursive(src, dst) {
  const st = fs.statSync(src);
  if (st.isDirectory()) {
    fs.mkdirSync(dst, { recursive: true });
    for (const e of fs.readdirSync(src)) copyRecursive(path.join(src, e), path.join(dst, e));
  } else {
    fs.copyFileSync(src, dst);
    if (src.endsWith('.sh')) fs.chmodSync(dst, 0o755);
  }
}

const homes = [
  { dir: path.join(os.homedir(), '.claude'), label: 'Claude Code' },
  { dir: path.join(os.homedir(), '.codex'), label: 'Codex' },
];

let installed = 0;
for (const { dir, label } of homes) {
  if (!fs.existsSync(dir)) continue;
  const dest = path.join(dir, 'skills', NAME);
  fs.rmSync(dest, { recursive: true, force: true });
  fs.mkdirSync(dest, { recursive: true });
  for (const item of ITEMS) {
    const s = path.join(pkgRoot, item);
    if (fs.existsSync(s)) copyRecursive(s, path.join(dest, item));
  }
  console.log(`Installed ${NAME} for ${label}  ->  ${dest}`);
  installed++;
}

if (!installed) {
  console.error('No ~/.claude or ~/.codex found. Install Claude Code or Codex first, then run: npx overleaf-git');
  process.exit(1);
}
console.log('Done. Restart your agent so it picks up the skill.');
