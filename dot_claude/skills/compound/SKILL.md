---
name: compound
description: End-of-session retro that turns this session's mistakes and review findings into lasting fixes (tests, lint rules, hooks, script checks, skill or template edits). Use only when the user invokes `/compound`.
disable-model-invocation: true
---

# Compound

Every mistake that got through, or nearly did, should leave behind something that catches it next time. The user owns which fixes land.

## 1. Collect from the session

Go back over this conversation and list what went wrong, each with its evidence (the command, the error text, the turn):

- Tool calls that failed, were refused or blocked, or needed retries.
- Claims you made and later retracted or corrected.
- Work you handed back to the user that the flow should have done or told them about up front.
- Points where a spec, skill, or instruction left you guessing, or was wrong about the code.
- Checks that passed but proved nothing, or that you had to redo.
- Missing context: files, branches, or state that were not where you expected.

Leave out anything that cost nothing and could not recur.

## 2. Ask the user

Show the list. Then ask, in one question: what did they catch in review, and what did they make you change? Add their answers to the list as they gave them. "Nothing" is a fine answer.

## 3. Propose a fix for each item

Put each fix at the strongest layer that fits, in this order:

1. A test or lint rule in the project.
2. A hook (`~/.claude/settings.json` or the project's).
3. A check in a script that fails loudly (for example a precondition in a skill's script).
4. An edit to a skill, a spec template, or a project doc.
5. A line in a CLAUDE.md, only when nothing above can hold it.

For each item give the fix, its layer, and the file it touches. Where there is more than one reasonable fix, lay them all out with pros and cons, unranked, and let the user pick. Say plainly when an item is not worth a fix.

Items outside the user's control (Claude Code or harness behavior) get no fix here: offer to draft feedback for them instead.

## 4. Apply what the user approves

One fix per commit, in the repo it belongs to: the project, or dotfiles at `~/Dev/dotfiles` (chezmoi source; run `chezmoi apply` on the changed target afterwards). For each one:

1. Make the change.
2. Prove it: show the new check failing on the mistake it targets, then passing. A check that cannot fail is not a fix.
3. Commit only that change. Leave unrelated uncommitted work in the repo alone.
4. Pause for review, unless the user said to finish without pausing.

Do not push unless asked.

## 5. Report

List each item and what happened to it: fixed (commit), declined, or sent as feedback.
