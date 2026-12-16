---
name: commit-message
description: Create a commit message by analyzing git diffs. Use this whenever you are about to create a git commit — invoke it instead of writing `git commit -m` by hand.
allowed-tools: Bash(git status:*), Bash(git diff --staged), Bash(git commit:*), Bash(git add:*), Bash(git branch --show-current), Bash(git log:*), Bash(openspec list:*), Bash(openspec archive:*), Read, Skill, AskUserQuestion
---

## Context:

- Current git status: !`git status`
- Current git diff: !`git diff --staged`
- Current branch: !`git branch --show-current`
- Recent commits: !`git log -10 --oneline`

## Before writing the message: offer to archive OpenSpec changes

Archiving moves a change folder and updates `openspec/specs/`, which changes what gets committed — so do this check first, before analyzing the diff.

1. Run `openspec list --json`. If the command is missing or fails, or `changes` is empty, skip this section silently.
2. A change **matches** when either:
   - the files going into this commit (staged, or about to be staged for it) include anything under `openspec/changes/<name>/`, or
   - its `status` is `complete` (every task in its `tasks.md` is ticked).

   Ignore every other change.
3. For each matching change with unticked tasks (`completedTasks < totalTasks`), `Read` its `openspec/changes/<name>/tasks.md` and collect the unticked `- [ ]` tasks.
4. Ask with the **AskUserQuestion tool**, one question per matching change (up to 4 in one call). Each question must stand on its own: the change name, `<completedTasks>/<totalTasks> tasks done`, and the unticked tasks by number and title (the first 5, then "+N more"). When tasks are unticked, also say that archiving merges the change's spec deltas into `openspec/specs/` as if all of it were built. Options:
   - **Archive in this commit**
   - **Archive as a separate commit**
   - **Not yet**

   Ask every time a change matches. Never skip a change because the user answered "Not yet" earlier in the session — forgetting to archive costs more than one extra question.
5. Act on the answer:
   - **Archive in this commit** — invoke the `openspec-archive-change` skill for that change and tell it the user has already chosen to archive, including any unticked tasks (let it still ask about syncing specs). If that skill isn't available, run `openspec archive <name> --yes`. Then check `git status` and stage what the archive changed: the new `openspec/changes/archive/<date>-<name>/` folder, the removal of `openspec/changes/<name>/`, and the updated files under `openspec/specs/`. Run `git diff --staged` again — the message must describe the diff *after* archiving, and its body should mention the archived change.
   - **Archive as a separate commit** — finish this commit first (the steps below), then archive and stage the same way, and propose a second commit `docs: archive <name> and sync its specs`, again waiting for approval.
   - **Not yet** — continue without archiving.

## Message

Analyze the above staged git changes and create a commit message. Use present tense and explain "why" something has changed, not just "what" has changed.

## Commit types:
Only use one of the following types as the prefix. Do NOT add an emoji.

- `feat:` - New feature
- `fix:` - Bug fix
- `refactor:` - Refactoring code
- `docs:` - Documentation
- `style:` - Styling/formatting
- `test:` - Tests
- `perf:` - Performance improvement
- `chore:` - Maintenance tasks, config changes
- `build:` - Build system or dependency changes
- `ci:` - CI/CD pipeline changes
- `revert:` - Reverting a previous commit
- `security:` - Security fixes or patches
- `i18n:` - Internationalization / localization
- `wip:` - Work in progress
- `deps:` - Adding or removing dependencies
- `infra:` - Infrastructure changes
- `idea:` - Experimental or exploratory commits

## Format:
Use the following format for making the commit message:

```
<type>: <concise_description>
<optional_body_explaining_why>
```

Do NOT include any trailers, signatures, or footers. Specifically:
- No `Co-Authored-By:` line
- No `Signed-off-by:` line
- No "Generated with Claude Code" footer

## Output:

1. Show a summary of changes currently staged
2. Propose a commit message with the appropriate type prefix
3. Ask for confirmation before committing

DO NOT auto-commit - wait for user approval and only commit if the user says so.
