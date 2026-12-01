---
name: spec
description: Scaffold a small task spec (`/spec <task name>`) or grill an existing one until it is ready to hand to an agent (`/spec grill <file>`), or scaffold one in a new herdr workspace with Neovim beside it (`/spec spawn <task name>`), or build a ready spec in a new herdr workspace and worktree (`/spec build <file>`), which runs `/spec implement <file>` there. Use when the user wants to write, review, challenge, strengthen, or build a spec or design doc for a single task.
argument-hint: "<task name> | grill <file> | spawn <task name> | build <file> | implement <file>"
---

# Spec

Arguments: `$ARGUMENTS`

Vocabulary:

- **Task**: one small change with one purpose, such as "add the `-` builtin".
- **Spec**: one file describing one task. It is the whole brief for whoever builds it, human or agent.
- **Slice**: one step inside a spec. It is a single commit that works end to end and has a check that proves it.

A spec is ready when someone with no memory of this conversation could build the task from the file alone and know when they are finished.

If the first argument is `grill`, `spawn`, `build`, or `implement`, follow the section of that name. Otherwise follow **Scaffold**. With no arguments, ask for the task name.

## Scaffold

1. Turn the task name into a kebab-case slug.
2. Use the project's existing spec directory if it has one. Otherwise use `docs/designs/`.
3. Copy [template.md](template.md) to `<dir>/<slug>.md` and fill in the title. Stop if the file already exists.
4. Read the code the task touches and draft **Current state** only: real paths and symbols, no intentions.
5. Leave every other section for the user. Report the path and stop.

Do not write code, and do not fill in decisions or slices on the user's behalf.

## Grill

The goal is to find what would make a fresh builder stall, guess, or build the wrong thing. The user owns the spec. You attack it and record their answers.

### 1. Read before judging

Read the spec, then read every file it names. Run the check commands it lists to confirm they exist and pass today.

### 2. Check it against this list

**One task?**

- The task fits one sentence without "and".
- Nothing under Desired end state depends on something that does not exist yet. A hidden prerequisite is its own task: name it and propose a separate spec. Example: "bind a variable" that quietly needs a persistent runtime.
- More than about five slices, or a diff past the budget, means it should be split. Propose the split with names.

**Current state true?**

- Every path, symbol, and behavior claimed exists in the code now. Report stale claims with `path:line`.

**End state checkable?**

- Behavior is given as concrete examples, including the error cases.
- Boundaries are decided: empty input, a single item, overflow, wrong type, the failure path.
- Ownership and lifetimes are stated wherever something is allocated or retained.

**Patterns real?**

- The code pointed at exists, and it is the pattern worth copying, not just the nearest one.

**Slices vertical?**

- Each slice changes observable behavior end to end. "Add the type", then "wire it up", then "add tests" is layering: flag it.
- Each slice has a command that fails before the change and passes after it.
- No slice depends on a later one, and each can be committed alone.

**Done when runnable?**

- Every command exists in this project. A project without a single full check command needs one first: that is a prerequisite task.
- Each example under Desired end state maps to a named test.

**Out of scope specific?**

- It names the adjacent work a builder would most likely drift into.

**Unstated assumptions?**

- For each decision the spec makes without saying so, write it as a question.

### 3. Report, then ask

1. List the findings, most blocking first, each with its evidence. Say plainly if the task is not atomic. That finding comes before all others, because a split changes the rest.
2. Ask the questions one at a time, most blocking first. Where an answer has several reasonable options, lay them all out with their trade-offs.
3. After each answer, edit the spec: move the item from Open questions to Decisions made with its reason, and fix the section it affects. Keep the user's wording elsewhere.

### 4. Verdict

Set `Status: ready` only when Open questions is empty and every check above passes. Otherwise leave it as `draft` and list what remains.

A ready spec is committed. Commit only the spec file, as `docs: <slug> spec ready`. Worktrees see only committed files, and the task's last commit moves the spec to `archive/`, so an uncommitted spec cannot be built.

Do not implement the task. Building happens in a fresh session that starts from the spec file: offer `/spec build <file>`.

## Spawn

Scaffold a task in its own herdr workspace, so it can be worked on beside the current session.

Run [spawn.sh](spawn.sh) with the task name as its arguments, in the background. It handles one task: for several, run it once per task, in parallel.

The script creates a workspace labelled `spec: <task name>`, starts Claude there with `/spec <task name>`, waits for the scaffold to finish, then opens the spec in Neovim in a pane to the right. It prints the spec path and pane ids, or fails with the pane to look at.

Report what the script printed. Do not scaffold the spec yourself, and do not read or edit the spawned spec unless asked.

When a grill ends in a split, offer to spawn the split-off tasks.

## Build

Start building a ready spec in its own herdr workspace and git worktree, beside the current session.

Run [build.sh](build.sh) with the spec file as its argument, from the main checkout. It refuses unless the main checkout is on `main` and the spec is committed, unmodified, and `Status: ready`; report the refusal as printed and stop. Otherwise it creates a workspace labelled `build: <slug>`, starts Claude there with `--worktree <slug>` and the prompt `/spec implement <file>`, and opens the spec in Neovim beside it. It prints the spec path, agent, branch, and pane ids.

Report what the script printed. Do not build the task yourself.

## Implement

Build the spec at `<file>`. It is the whole brief.

1. Read the spec and every file it names. If the session is in a worktree whose branch is behind local `main`, fast-forward first (`git merge --ff-only main`) and say so.
2. Do the slices in order without pausing between them. Each one: change, then run its check and the project's full check, then commit. Stop early only when something needs the user's decision. Review comes once, at the end. A check that cannot fail is not a check.
3. The last commit sets `Status: done` and moves the spec to `archive/` (see **After the task**), after every Done when item passes.
4. Finish with the hand-off, filled in with the real branch name:

   ```sh
   # in the main checkout
   git merge --ff-only <branch>
   git push
   # then exit the build session and let Claude Code remove the worktree
   ```

   You cannot run these yourself from inside a worktree session.

## After the task

A finished spec is history, not a brief. The last commit of the task sets `Status: done` and moves the file to `archive/` inside the spec directory. Scaffold and grill ignore `archive/`.
