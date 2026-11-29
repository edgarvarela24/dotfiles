#!/bin/sh
# Claude Code PreToolUse(Bash) hook: deny git commands that skip git hooks.
# Hooks are the verification layer; a failing hook means fix the problem, not bypass it.
cmd=$(jq -r '.tool_input.command // empty')

deny() {
  jq -n --arg r "$1" \
    '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
  exit 0
}

reason="Bypassing git hooks is not allowed. Fix what the hook rejected instead."

printf '%s' "$cmd" | grep -q 'git' || exit 0

if printf '%s' "$cmd" | grep -Eq -- '--no-verify'; then
  deny "$reason"
fi

# Changing core.hooksPath disables hooks: `-c core.hooksPath=...`, setting a value, or --unset.
# Reading it (`git config core.hooksPath`, `--get`) is fine.
if printf '%s' "$cmd" | grep -Eq -- 'core\.hooksPath=|--unset[^;&|]*core\.hooksPath|core\.hooksPath[[:space:]]+[^[:space:];&|)]'; then
  deny "$reason"
fi

# -n is short for --no-verify on commit, possibly bundled (-qn, -nm).
# Only inspect the git commit segment so `sed -n` / `head -n` elsewhere don't trip it.
if printf '%s' "$cmd" | grep -Eo 'git[^;&|]*[[:space:]]commit[^;&|]*' \
    | grep -Eq '(^|[[:space:]])-[a-zA-Z]*n[a-zA-Z]*([[:space:]]|$)'; then
  deny "$reason"
fi

exit 0
