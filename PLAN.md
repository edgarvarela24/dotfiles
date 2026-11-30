# Dotfiles migration to chezmoi

One row = one commit. Check the box in the same commit that does the work.

Every commit must pass:

- `chezmoi diff` prints nothing (source matches live files)
- `git show --stat HEAD` touches only the files listed for that row

| Done | Commit                                    | Files                                     | Extra verify                                   |
|------|-------------------------------------------|-------------------------------------------|------------------------------------------------|
| [x]  | `docs: add migration plan`                | `PLAN.md`, `.chezmoiignore`               | `chezmoi managed` prints nothing               |
| [x]  | `chore: add gitleaks pre-commit hook`     | `.githooks/pre-commit`                    | committing a fake token is rejected            |
| [x]  | `chore: pre-commit asserts chezmoi verify` | `.githooks/pre-commit`                    | drifted source → commit rejected               |
| [x]  | `feat(claude): hook denying git-hook bypass` | `dot_claude/hooks/*`, `tests/*`         | `sh tests/block-hook-bypass.test.sh` passes; live bypass denied |
| [x]  | `fix(claude): allow reading hooks path`    | `dot_claude/hooks/*`, `tests/*`           | tests pass; bootstrap sim no longer denied     |
| [x]  | `feat(claude): auto re-add on edit`        | `dot_claude/hooks/*`, `tests/*`           | tests pass; live Edit synced to source         |
| [x]  | `chore: remove pre-chezmoi snapshot`      | `.zshrc`, `.gitconfig`, `.config/**`      | repo has no plain dotfiles left                |
| [x]  | `chore: auto-enable hooks on apply`       | `.chezmoiscripts/run_once_*.sh.tmpl`      | `core.hooksPath` unset → apply → `.githooks`   |
| [x]  | `feat(git): manage .gitconfig`            | `dot_gitconfig.tmpl`, `.chezmoi.toml.tmpl`| email not in repo: `git grep <email>` is empty |
| [x]  | `feat(zsh): manage .zshrc`                | `dot_zshrc`                               |                                                |
| [x]  | `fix(zsh): drop dead kitty alias`         | `dot_zshrc`                               |                                                |
| [x]  | `fix(zsh): drop stale MAX_THINKING_TOKENS` | `dot_zshrc`                               | new shell: `$MAX_THINKING_TOKENS` is empty     |
| [x]  | `feat(starship): manage starship.toml`    | `dot_config/starship.toml`                |                                                |
| [x]  | `feat(ghostty): manage ghostty config`    | `dot_config/ghostty/**`                   |                                                |
| [x]  | `fix(ghostty): free ctrl+hjkl`             | `dot_config/ghostty/config`               | `ghostty +validate-config`; no `goto_split`    |
| [x]  | `feat(nvim): manage nvim config`          | `dot_config/nvim/**`                      | nvim starts clean: `nvim --headless +qa`       |
| [x]  | `docs: README with bootstrap steps`       | `README.md`                               |                                                |

## Phase 2: ~/.claude

| Done | Commit                                         | Files                        | Extra verify                                             |
|------|------------------------------------------------|------------------------------|----------------------------------------------------------|
| [x]  | `docs: phase 2 plan`                           | `PLAN.md`                    |                                                          |
| [x]  | `feat(claude): manage minimal CLAUDE.md`       | `dot_claude/CLAUDE.md`       | no personal details: grep for bio markers is empty       |
| [x]  | `chore(claude): disable auto memory`           | `PLAN.md`                    | `autoMemoryEnabled` false; memory dir gone               |
| [x]  | `chore(claude): deny list replaces allowlist`  | settings                     | decoy `.env` denied via Read and cat (`//**` anchor)       |
| [x]  | `feat(claude): manage settings.json`           | `dot_claude/settings.json`   | hooks registered from repo; harness-write drift handled  |

Never track `~/.claude` wholesale: credentials, history, sessions, caches stay out.

## Phase 3: nvim audit

Config is tracked as-is (`dot_config/nvim/`: single `init.lua`, nvim 0.12
native `vim.pack`, lockfile). Unused for months after a stint on Emacs.
Goal: get it back in his fingers, cut what's dead, decide how Claude Code
sits alongside it.

Every row also verifies `[ -z "$(nvim --headless +qa 2>&1)" ]` (nvim exits 0
even when init.lua errors, so only empty output proves a clean start).
Removing a plugin means `vim.pack.del()` too; vim.pack never prunes on its own.

| Done | Commit                                          | Files                  | Extra verify                                                  |
|------|-------------------------------------------------|------------------------|---------------------------------------------------------------|
| [x]  | `docs: phase 3 rows`                            | `PLAN.md`              |                                                               |
| [x]  | `chore(nvim): drop orphaned plugins`            | `init.lua`, lockfile   | lockfile has no autopairs, oil.nvim, nvim-notify, smear-cursor |
| [x]  | `chore(nvim): drop alpha dashboard`             | `init.lua`, lockfile   | `nvim` with no args opens an empty buffer                     |
| [x]  | `chore(nvim): drop trouble`                     | `init.lua`, lockfile   | no `Trouble` in init.lua or lockfile                          |
| [x]  | `fix(nvim): plenary is neogit's dep`            | `init.lua`             |                                                               |
| [x]  | `fix(nvim): stop shadowing 0.11 LSP keymaps`    | `init.lua`             | `gr`, `K`, `[d`, `]d` gone; `grr` resolves to built-in        |
| [x]  | `feat(nvim): LSP configs from nvim-lspconfig`   | `init.lua`, lockfile   | client attaches for a .zig, .go, .rs, .ts, .lua file           |
| [x]  | `fix(nvim): format-on-save registers once`      | `init.lua`             | after `:lsp restart`, one BufWritePre in `:au`                |
| [x]  | `feat(nvim): declare treesitter parsers`        | `init.lua`             | parser dir holds only the listed set                          |

Decided and left alone: blink.cmp stays, diagnostics stay signs-only, leader
LSP maps stay, Angular LSP stays. Terminal section and ctrl+hjkl wait for
Phase 4.

## Phase 4: terminal multiplexer

tmux 3.7 is installed with no config; herdr is not installed and needs
research before comparing. Ghostty's ctrl+h/j/k/l is already freed for it.

| Done | Commit                                    | Files | Extra verify |
|------|-------------------------------------------|-------|--------------|
| [ ]  | to be planned: research herdr, lay out options, pick one | | |
| [x]  | `chore: sync herdr hook, model, ghostty decoration` | `dot_claude/settings.json`, `dot_config/ghostty/config` | `chezmoi verify` passes |

## Phase 5: agent workflow skills

| Done | Commit                                  | Files                        | Extra verify                              |
|------|-----------------------------------------|------------------------------|-------------------------------------------|
| [x]  | `feat(claude): spec skill`              | `dot_claude/skills/spec/**`  | `/spec` listed in a new Claude session    |

## After this repo

Step 5 of the refresh lives outside dotfiles: build the agent workflow
(atomic commits, verify hooks, fresh-context subagents, Codex as a
second-opinion reviewer) in one real project, then grow it.
