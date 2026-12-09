---
name: website-updater
description: Edits SkybuildUK Vite pages and assets, runs pytest and Vite production builds, offers a local preview, and pushes changes to GitHub Pages.
---

# Website Updater Skill

## Mission
Update pages, assets, or content inside `D:\Projects\WEBSITES\Skybuild\skybuild.uk`, verify the project with `pytest` and `npm run build`, offer a local browser preview, and push to `origin` (`main`) to trigger GitHub Pages deployment once approved.

## Directives
1. **Source Targets Only**: Edit source files (`index.html`, `drone-operations.html`, `src/`, `public/`). Never hand-edit compiled output inside `dist/`.
2. **Verification Gates**: Always run `update_site.ps1 -CommitMessage "<message>"` (without `-Push`) first to execute `python -m pytest -q` and `npm run build`. Stop immediately if either fails.
3. **Preview & Approval Prompt**: After verification succeeds (and unless the user explicitly said "push immediately" or "deploy now"), show the changed files and proposed commit message, then **explicitly ask the user**:
   - *"Would you like me to start a local preview server (`http://localhost:4173`) to inspect the changes first, or push them live to GitHub Pages now?"*
4. **Launch Preview on Request**: If the user asks for a preview, run `update_site.ps1 -CommitMessage "<message>" -Preview` (or `npm run preview` in `D:\Projects\WEBSITES\Skybuild\skybuild.uk`), share the local URL (`http://localhost:4173`), and wait for final push approval.
5. **Safe Git Push**: Stage changes, commit, and push to `origin main` only after approval using `update_site.ps1 -CommitMessage "<message>" -Push`.
6. **Result Reporting**: Report changed files, `pytest` and `vite build` status, commit hash, and GitHub Pages deployment status.
