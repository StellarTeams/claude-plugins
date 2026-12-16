#!/bin/bash

# SessionStart hook: print the commit-message convention to stdout.
# For SessionStart hooks, Claude Code adds stdout to the session context, so the
# convention is always present when commits are drafted — even if the
# commit-message skill itself isn't explicitly invoked. This injects context;
# it does not block or force any tool call.

cat <<'EOF'
When creating any git commit in this repository, follow this commit-message convention:
- Format: `<type>: <concise description>`, optionally followed by a body explaining WHY.
- Allowed types: feat, fix, refactor, docs, style, test, perf, chore, build, ci, revert, security, i18n, wip, deps, infra, idea.
- Use present tense; explain why, not just what.
- Do NOT add trailers/footers: no Co-Authored-By, no Signed-off-by, no "Generated with Claude Code".
- Propose the message and wait for user approval before committing.
- If the project uses OpenSpec, first run `openspec list --json`: for each active change that this commit touches (files under `openspec/changes/<name>/`) or whose status is `complete`, ask whether to archive it — in this commit, as a separate commit, or not yet. The commit-message skill describes the full flow.
EOF

exit 0
