#!/usr/bin/env bash
# Open a herdr workspace that builds one ready spec: Claude starts in a
# fresh worktree branched from local main and runs /spec implement, with
# Neovim beside it in the main checkout for review.
# Usage: build.sh <spec file>
set -euo pipefail

die() { echo "build: $*" >&2; exit 1; }

[ "${HERDR_ENV:-}" = 1 ] || die "not running inside herdr"
[ $# -eq 1 ] || die "usage: build.sh <spec file>"
root=$(git rev-parse --show-toplevel 2>/dev/null) || die "not in a git repository"
[ "$(git rev-parse --git-dir)" = "$(git rev-parse --git-common-dir)" ] ||
    die "run from the main checkout, not a worktree"

# Worktrees branch from local HEAD (worktree.baseRef = head), so HEAD must be main.
branch=$(git -C "$root" symbolic-ref --short HEAD 2>/dev/null) || die "HEAD is detached"
[ "$branch" = main ] || die "main checkout is on $branch, not main"

spec=$(realpath --relative-to="$root" "$1") || die "no such file: $1"
git -C "$root" ls-files --error-unmatch -- "$spec" >/dev/null 2>&1 ||
    die "$spec is not committed; worktrees only see committed files"
git -C "$root" diff --quiet HEAD -- "$spec" || die "$spec has uncommitted changes"
grep -qx 'Status: ready' "$root/$spec" || die "$spec is not Status: ready"

slug=$(basename "$spec" .md)
agent=$(printf 'build-%s' "$slug" | cut -c1-32 | sed -E 's/-+$//')

pane=$(herdr workspace create --cwd "$root" --label "build: $slug" --no-focus |
    jq -er '.result.root_pane.pane_id') || die "could not create workspace"
# A new pane's shell takes a moment to reach its prompt; until then
# agent start refuses the pane as busy.
started=
for _ in 1 2 3 4 5 6 7 8 9 10; do
    if err=$(herdr agent start "$agent" --kind claude --pane "$pane" -- --worktree "$slug" 2>&1); then
        started=1
        break
    fi
    case $err in *agent_pane_busy*) sleep 0.5 ;; *) break ;; esac
done
[ -n "$started" ] || die "could not start agent $agent in $pane: $err"

herdr agent prompt "$agent" "/spec implement $spec" --wait --until working --timeout 30000 >/dev/null ||
    die "agent $agent did not start working; look at pane $pane"

editor=$(herdr pane split "$pane" --direction right --cwd "$root" --no-focus |
    jq -er '.result.pane.pane_id') || die "could not split $pane"
herdr pane run "$editor" "nvim $(printf '%q' "$spec")" >/dev/null ||
    die "could not start nvim in $editor"

echo "$spec  agent=$agent  branch=worktree-$slug  claude=$pane  nvim=$editor"
