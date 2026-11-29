# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/). Source lives at `~/Dev/dotfiles`.

## New machine

```sh
sudo dnf install -y chezmoi gitleaks
chezmoi init --source ~/Dev/dotfiles --apply https://github.com/edgarvarela24/dotfiles.git
```

`init` prompts once for git name and email. Answers are stored in
`~/.config/chezmoi/chezmoi.toml`, never in this repo. Non-interactive form
(the keys are the prompt text, not the data keys):

```sh
chezmoi init --source ~/Dev/dotfiles --apply \
  --promptString "Git name=Your Name,Git email=you@example.com" \
  https://github.com/edgarvarela24/dotfiles.git
```

`apply` also runs a one-time script that enables this repo's git hooks.

## Daily use

| Task                          | Command                         |
|-------------------------------|---------------------------------|
| Track a new file              | `chezmoi add ~/.config/foo`     |
| Pull live edits into source   | `chezmoi re-add`                |
| Edit source, push to live     | edit here, then `chezmoi apply` |
| See drift                     | `chezmoi diff`                  |

## Guardrails

- **pre-commit** (`.githooks/pre-commit`): gitleaks secret scan, and
  `chezmoi verify` so source and live files can't drift at commit time.
- **Claude Code** (`dot_claude/`): minimal CLAUDE.md; settings.json with a deny list for
  secrets and auto memory off; hooks that deny git-hook bypass and re-add
  chezmoi-managed files Claude edits. Claude Code also writes settings.json
  (`/model`, `/plugin`); when pre-commit flags that drift, run `chezmoi re-add`.
  Tests: `for t in tests/*.test.sh; do sh "$t" || break; done`
