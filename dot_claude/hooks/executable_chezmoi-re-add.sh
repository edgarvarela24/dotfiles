#!/bin/sh
# Claude Code PostToolUse(Edit|Write) hook: when Claude edits a chezmoi-managed
# live file, pull the change into the chezmoi source so the two never drift.
f=$(jq -r '.tool_input.file_path // empty')
[ -n "$f" ] || exit 0

# source-path fails for files chezmoi doesn't manage (including source files themselves).
src=$(chezmoi source-path "$f" 2>/dev/null) || exit 0

# re-add won't touch templates; tell Claude to edit the template instead.
case "$src" in
  *.tmpl)
    echo "$f is generated from template $src; edit the template, then run: chezmoi apply $f" >&2
    exit 2
    ;;
esac

if ! chezmoi re-add "$f"; then
  echo "chezmoi re-add failed for $f" >&2
  exit 2
fi
