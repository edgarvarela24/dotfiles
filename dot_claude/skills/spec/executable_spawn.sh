#!/usr/bin/env bash
# Open a herdr workspace for one task: Claude scaffolds the spec, then
# Neovim opens the spec file beside it. Blocks until both are up.
# Usage: spawn.sh <task name>
set -euo pipefail

die() { echo "spawn: $*" >&2; exit 1; }

[ "${HERDR_ENV:-}" = 1 ] || die "not running inside herdr"
[ $# -ge 1 ] || die "usage: spawn.sh <task name>"
root=$(git rev-parse --show-toplevel 2>/dev/null) || die "not in a git repository"

name="$*"
slug=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')
[ -n "$slug" ] || die "task name has no letters or digits: $name"
agent=$(printf 'spec-%s' "$slug" | cut -c1-32 | sed -E 's/-+$//')

# Find <slug>.md anywhere in the repo, tracked or not, outside archive/.
find_spec() {
    git -C "$root" ls-files --cached --others --exclude-standard -- "$slug.md" "*/$slug.md" |
        grep -v '/archive/' | head -n1 || true
}

existing=$(find_spec)
[ -z "$existing" ] || die "spec already exists: $existing"

pane=$(herdr workspace create --cwd "$root" --label "spec: $name" --no-focus |
    jq -er '.result.root_pane.pane_id') || die "could not create workspace"
# A new pane's shell takes a moment to reach its prompt; until then
# agent start refuses the pane as busy.
started=
for _ in 1 2 3 4 5 6 7 8 9 10; do
    if err=$(herdr agent start "$agent" --kind claude --pane "$pane" 2>&1); then
        started=1
        break
    fi
    case $err in *agent_pane_busy*) sleep 0.5 ;; *) break ;; esac
done
[ -n "$started" ] || die "could not start agent $agent in $pane: $err"

status=$(herdr agent prompt "$agent" "/spec $name" --wait --timeout 600000 |
    jq -er '.result.agent.agent_status') || die "agent $agent did not settle; look at pane $pane"

spec=$(find_spec)
[ -n "$spec" ] || die "agent $agent is $status but wrote no $slug.md; look at pane $pane"

editor=$(herdr pane split "$pane" --direction right --cwd "$root" --no-focus |
    jq -er '.result.pane.pane_id') || die "could not split $pane"
herdr pane run "$editor" "nvim $(printf '%q' "$spec")" >/dev/null ||
    die "could not start nvim in $editor"

echo "$spec  agent=$agent  claude=$pane  nvim=$editor"
