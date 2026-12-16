# base-skills

Git workflow and spec-driven development tools for Claude Code.

## Skills

| Skill | Trigger | Description |
|-------|---------|-------------|
| **commit-message** | Ask Claude to commit | Analyzes staged git diff and proposes a `<type>:` prefixed commit message. In OpenSpec projects it first offers to archive any change the commit touches or whose tasks are all ticked — in the same commit, as a separate one, or not yet |
| **spec** | `/spec <idea>` | Creates a git worktree from your idea, researches the change in plan mode for your approval, then hands off to `/openspec-propose` |
| **openspec-init** | `/openspec-init` | Manually initialize or re-initialize OpenSpec in the current project |
| **coding-guidelines** | Loaded by `/spec`, or on request | Behavioral guidelines that curb common LLM coding mistakes — surgical changes, simplicity, verifiable success criteria |

## Hooks

This plugin ships automation that runs without any manual setup:

**SessionStart**
- **OpenSpec auto-init** — when you start a session in a project without OpenSpec, runs `openspec init --tools claude` for you. Creates `openspec/config.yaml` and the `openspec-*` skills (e.g. `/openspec-propose`) in `.agents/skills/`, linked into `.claude/skills/`. In an already-initialized project it runs `openspec update` instead, which also migrates pre-2.0 `/opsx:*` command setups.
- **Commit convention** — injects the `<type>:` commit-message convention into context so commits follow it even when the skill isn't explicitly invoked.

**PreToolUse**
- **guard-git** — intercepts any automatic `git push` and turns it into an explicit confirmation prompt, keeping a human in the loop before anything leaves the machine. The prompt also lists OpenSpec changes that aren't archived yet (with task progress), as a last reminder before finished work is pushed without its spec update. `git commit` is left to the behavioral commit-convention instruction (propose the message, wait for approval), so user-requested commits run without friction.
- **auto-approve-openspec** — auto-approves pure `openspec` / `npx @fission-ai/openspec` calls so the spec/propose flow runs uninterrupted.
- **auto-approve-pkg** — auto-approves pure `pnpm` / `bun` calls (any subcommand) so the JS/TS inner loop runs without prompts. Commands that chain or embed others (`&&`, `|`, `$(…)`, …) are left to the normal prompt.
- **auto-approve-bin** — auto-approves a command whose first token is a path into the project's `node_modules` (e.g. `./node_modules/.bin/tsc`, `node_modules/.bin/biome`). Bare names (`tsc`), wrappers (`npx tsc`), and chained/embedded commands are left to the normal prompt.
- **auto-approve-shellcheck** — auto-approves pure `shellcheck` calls (bare or `npx [--yes] shellcheck[@version]`) — a read-only linter used constantly when developing hook scripts. Chained/embedded commands are left to the normal prompt.
- **auto-approve-fs** — auto-approves `Read` / `Write` / `Edit` / `MultiEdit` whose target resolves inside the project tree (`$CLAUDE_PROJECT_DIR`). Files outside the project still prompt.

## Install

```bash
/plugin marketplace add StellarTeams/claude-plugins
/plugin install base-skills@stellarteams
```

## Dependencies

| Dependency | How it's handled |
|-----------|-----------------|
| **@fission-ai/openspec** | Auto-run via `npx` (or global install) — no manual setup needed; provides the `openspec-*` skills (2.0+; the old `/opsx:*` commands are gone) |

**context7** is recommended but *not* required. The `coding-guidelines` skill suggests reaching for it to fetch up-to-date library docs, but no skill or hook here calls it. Install it separately if you want it:

```bash
/plugin install context7@claude-plugins-official
```

> Do not re-add context7 to this plugin's `dependencies`. Claude Code silently skips loading a plugin whose declared dependency is unresolved — so any project or worktree without context7 installed would lose every `base-skills` skill and hook with no error message.

## Usage

### Commit a change

Stage your files and ask Claude:
> "Create a commit message"

Claude will analyze the diff and propose a message like:
```
feat: add user authentication via JWT
Adds login/logout endpoints and token refresh flow to support stateless auth.
```

### Start a new feature

```
/spec Add Stripe payment support
```

This runs the full spec flow:

1. Creates a worktree at `../worktrees/my-repo-add-stripe-payment-support` on a new branch, leaving your current working tree untouched. All worktrees go in one shared, flat `worktrees/` folder next to your projects, named `<project>-<branch>`. Remove them with `git worktree remove <path>`, not by deleting the folder, so git's worktree record is cleaned up too.
2. Initializes OpenSpec in the worktree if it isn't already.
3. **Enters plan mode** to research the change against the codebase, then presents a plan for you to **review and approve**.
4. Feeds the approved plan to `/openspec-propose`, which authors `proposal.md`, `design.md`, and `tasks.md`.
5. Offers to open the worktree in WebStorm or Zed.

### Re-initialize OpenSpec

If you need to reset or update your OpenSpec setup:

```
/openspec-init
```
