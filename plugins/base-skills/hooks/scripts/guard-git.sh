#!/bin/bash

# PreToolUse guard for Bash calls. Claude must never push automatically: any
# `git push` is intercepted and turned into an explicit confirmation prompt, so
# a human is always in the loop before anything leaves the machine. Ships with
# the plugin, so every project that installs it gets the same protection.
#
# `git commit` is intentionally NOT intercepted. Commits are local and
# reversible, and a hook can't tell a user-requested commit from a model-
# initiated one. Commits are instead governed by the behavioral commit-
# convention instruction (propose the message, wait for approval), so commits
# the user asks for run without friction while the model still never commits on
# its own.
#
# The push prompt also lists OpenSpec changes that are not archived yet.
# Archiving is easy to forget at commit time, and a push is the last moment
# before the work leaves the machine without its spec update.

# Active (not archived) OpenSpec changes, e.g. "add-x (5/7 tasks), fix-y (no tasks)".
# Prints nothing outside an OpenSpec project (`openspec list` exits non-zero
# there) or when the CLI isn't on PATH. No npx fallback: it could outlast this
# hook's timeout.
open_openspec_changes() {
  command -v openspec >/dev/null 2>&1 || return 0
  json=$(openspec list --json 2>/dev/null) || return 0
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$json" | jq -r '[.changes[]? | .name + (if (.totalTasks // 0) == 0 then " (no tasks)" else " (\(.completedTasks)/\(.totalTasks) tasks)" end)] | join(", ")' 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$json" | python3 -c 'import sys,json
cs=json.load(sys.stdin).get("changes",[])
print(", ".join(c["name"]+(" (%d/%d tasks)"%(c.get("completedTasks",0),c["totalTasks"]) if c.get("totalTasks") else " (no tasks)") for c in cs))' 2>/dev/null
  fi
}

input=$(cat)

# Pull the command string out of the PreToolUse payload. Prefer a real JSON
# parser; fall back to scanning the raw payload if none is available.
cmd=""
if command -v jq >/dev/null 2>&1; then
  cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)
elif command -v python3 >/dev/null 2>&1; then
  cmd=$(printf '%s' "$input" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)
fi
[ -z "$cmd" ] && cmd="$input"

# Match `git push` as the subcommand, allowing global options like `-C <dir>`
# or `-c key=val` between `git` and the subcommand.
if printf '%s' "$cmd" | grep -Eq '\bgit\b([[:space:]]+-[Cc][[:space:]]*[^[:space:]]+)*[[:space:]]+push\b'; then
  reason="This plugin blocks automatic git push. Claude must not push on its own — approve here only if you explicitly intend this push."
  changes=$(open_openspec_changes)
  if [ -n "$changes" ]; then
    reason="$reason OpenSpec changes not archived yet: $changes. If any is finished, archive it before pushing (openspec-archive-change)."
  fi
  # JSON-escape backslashes and quotes (change names are kebab-case, but be safe).
  reason=${reason//\\/\\\\}
  reason=${reason//\"/\\\"}
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}\n' "$reason"
  exit 0
fi

exit 0
