#!/bin/sh
# Tests for dot_claude/hooks/executable_block-hook-bypass.sh
# Run: sh tests/block-hook-bypass.test.sh
hook="$(dirname "$0")/../dot_claude/hooks/executable_block-hook-bypass.sh"
fail=0

# No output from the hook means the command is allowed.
decision() {
  out=$(jq -n --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}' | sh "$hook")
  if [ -z "$out" ]; then echo allow; else printf '%s' "$out" | jq -r '.hookSpecificOutput.permissionDecision'; fi
}

expect() {
  got=$(decision "$2")
  if [ "$got" = "$1" ]; then
    echo "ok    $1  $2"
  else
    echo "FAIL  want $1, got $got  $2"
    fail=1
  fi
}

# bypasses
expect deny 'git commit --no-verify -m "x"'
expect deny 'git commit -n -m "x"'
expect deny 'git commit -qn -m "x"'
expect deny 'git commit -nm "x"'
expect deny 'cd repo && git add . && git commit -n -m "x"'
expect deny 'git push --no-verify'
expect deny 'git -c core.hooksPath=/dev/null commit -m "x"'
expect deny 'git config core.hooksPath /dev/null'
expect deny 'git config --global core.hooksPath /tmp/x'
expect deny 'git config --unset core.hooksPath'

# legit
expect allow 'git commit -m "x"'
expect allow 'git commit -q --amend --no-edit'
expect allow 'git status && sed -n "1,5p" file && git commit -m "x"'
expect allow 'head -n 5 file'
expect allow 'ls -la'

# reading core.hooksPath is fine; only changing it bypasses hooks
expect allow 'git config core.hooksPath'
expect allow 'git config --get core.hooksPath'
expect allow 'echo "[$(git -C repo config core.hooksPath)]"'
expect allow 'git config core.hooksPath && echo set'

exit $fail
