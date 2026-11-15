---
name: OpenSpec Init
description: Initialize or re-initialize OpenSpec in the current project with Claude Code integration
user-invocable: true
allowed-tools: Bash(which:*), Bash(openspec:*), Bash(npx --yes @fission-ai/openspec@latest:*)
---

Set up OpenSpec in the current project so you can use spec-driven development with `/openspec-propose` and related skills.

**Steps**

1. Check if OpenSpec is already initialized by looking for `openspec/config.yaml`.

2. If already initialized, ask the user:
   > "OpenSpec is already set up in this project. Re-initialize and overwrite existing config?"
   - If yes, run with `--force`.
   - If no, stop and tell the user everything is already set up.

3. Determine the command to use:
   ```bash
   which openspec
   ```
   - If found, use `openspec` directly.
   - If not found, use `npx --yes @fission-ai/openspec@latest` — no global install required.

4. Run initialization:
   ```bash
   openspec init --tools claude
   # or
   npx --yes @fission-ai/openspec@latest init --tools claude
   ```
   (Add `--force` if the user confirmed overwrite.)

5. Confirm success and remind the user:
   - The `openspec-*` skills are now in `.agents/skills/`, linked into `.claude/skills/`
   - Restart Claude Code if skills like `/openspec-propose` are not yet visible
   - Start a change with `/openspec-propose "your idea"`
