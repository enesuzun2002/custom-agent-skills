---
name: external-cli-subagents
description: Delegate token-heavy, well-scoped work (research, bulk edits, mechanical changes) to an installed `codex` or `opencode` CLI run headlessly as a subagent, so the main session's tokens are spent only on the brief and the short report.
---

# External CLI Subagents Skill

## Trigger Context
Load when a task is large, mechanical, or read-heavy and `codex` or `opencode` is installed. Works from any harness that can run shell commands. If you are yourself a delegated run, do the task directly and never spawn another CLI.

## 1. Detect First
Run `command -v codex opencode`. Use whichever exists; if both, prefer the one the user names, else `codex`. If neither exists, say so and do the work yourself. Never install or log in on the user's behalf.

## 2. When It Pays
Delegate when the child's reading, searching, and iterating clearly outweigh the brief plus report. Do it yourself when the change is small, files are already in your context, or the step needs the user or is an outward action (commit, push, publish).

## 3. Invocation
Run from the project root, in the background for anything long (`run_in_background` or `&` plus `wait`), never polling in a model loop.

**Codex** (final message only goes to a file; its logs stay out of your context):
- Read-only research: `codex exec -s read-only --ephemeral -o /tmp/out.md "<brief>" >/dev/null 2>&1`
- Edits: `codex exec -s workspace-write --ephemeral -o /tmp/out.md "<brief>" >/dev/null 2>&1`
- Add `-m <model>` to pick a cheaper model; add `--skip-git-repo-check` outside a git repo.

**OpenCode**:
- `opencode run -m <provider/model> "<brief>" > /tmp/out.md 2>/dev/null`
- Add `--auto` only for edit tasks, since it auto-approves permissions. Use `-f <file>` to attach context.

Then read only `/tmp/out.md`. Use a unique filename per run (e.g. `mktemp`) when running in parallel.

## 4. Brief
The child knows nothing. Include: goal, file paths to read (not pasted contents), rules to follow, the files it may change and what is off limits, the verification commands to run, and the report format. Ask for under ~200 words, with no code or full logs. Do not hand it your hypothesis, only facts and the goal.

## 5. Safety
- Default to read-only. Grant write access only for a clearly scoped edit task.
- No commits, pushes, dependency changes, or network side effects in the brief. Do not bypass sandbox or approval flags (`--dangerously-bypass-approvals-and-sandbox`).
- Parallel children own disjoint files, or use separate git worktrees. Keep to 2-3 at once.
- Never put secrets in the brief.

## 6. Review
Treat the report as a claim. Check `git diff --stat`, re-run the verification commands once, read the full diff for logic, security, or data-flow changes, and sample mechanical ones. Fix small problems yourself; for large ones, re-run the child with specific findings. If a cheap model fails once, do the work yourself or use a stronger model rather than retrying it.
