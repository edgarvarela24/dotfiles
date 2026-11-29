#!/bin/sh
# Tests for dot_claude/hooks/executable_chezmoi-re-add.sh
# Run: sh tests/chezmoi-re-add.test.sh
# Uses a throwaway HOME and source dir; never touches the real chezmoi setup.
hook="$(cd "$(dirname "$0")/.." && pwd)/dot_claude/hooks/executable_chezmoi-re-add.sh"
fail=0

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
export HOME="$T/home"
mkdir -p "$HOME/.config/chezmoi" "$T/src"
printf 'sourceDir = "%s"\n' "$T/src" > "$HOME/.config/chezmoi/chezmoi.toml"
echo "plain v1" > "$T/src/dot_plain"
echo "tmpl {{ .chezmoi.os }}" > "$T/src/dot_tmpl.tmpl"
chezmoi apply
echo "unmanaged" > "$HOME/.unmanaged"

run() {
  jq -n --arg f "$1" '{tool_name:"Edit",tool_input:{file_path:$f}}' | sh "$hook" 2>"$T/stderr"
}

check() {
  if [ "$2" = "$3" ]; then echo "ok    $1"; else echo "FAIL  $1: want [$3], got [$2]"; fail=1; fi
}

# managed plain file: live edit lands in source
echo "plain v2" > "$HOME/.plain"
run "$HOME/.plain"; code=$?
check "managed file exits 0" "$code" 0
check "managed file re-added to source" "$(cat "$T/src/dot_plain")" "plain v2"

# unmanaged file: ignored, source untouched
run "$HOME/.unmanaged"; code=$?
check "unmanaged file exits 0" "$code" 0
check "unmanaged file not added" "$(ls "$T/src" | grep -c unmanaged)" 0

# template-managed file: source untouched, Claude told to edit the template
echo "hand edit" > "$HOME/.tmpl"
run "$HOME/.tmpl"; code=$?
check "template exits 2 (feeds back to Claude)" "$code" 2
check "template source untouched" "$(cat "$T/src/dot_tmpl.tmpl")" "tmpl {{ .chezmoi.os }}"
check "template stderr names source path" "$(grep -c 'dot_tmpl.tmpl' "$T/stderr")" 1

# no file_path in payload
echo '{"tool_name":"Edit","tool_input":{}}' | sh "$hook"; code=$?
check "missing file_path exits 0" "$code" 0

exit $fail
