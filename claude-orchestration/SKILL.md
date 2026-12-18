---
name: claude-orchestration
description: Claude Code only. The main model orchestrates and reviews; token-heavy research and implementation go to cheaper subagents (haiku for read-only/single-file mechanical work, sonnet for multi-file or complex work) when that saves tokens and rate-limit budget.
---

# Claude Orchestration Skill

## Trigger Context
Load this skill for research or implementation tasks in Claude Code. It applies to the main session (typically Opus) and governs how work is split, delegated, and reviewed. If you are a subagent, do your task directly and don't spawn further agents.

## 1. Token & Rate-Limit Economics
Delegation saves tokens and flagship quota only when it moves bulk work to a faster/cheaper model and keeps verbose output out of the main context. It costs tokens because every subagent starts with no context and has to re-read files, and because the main session pays for writing the brief and reading the report.

- **Saves:** Reading many files, searching, fetching docs, writing large amounts of code, and fix-the-build iterations, done by `haiku`/`sonnet` with only a short report coming back.
- **Wastes:** Delegating a task smaller than its brief, re-reading in the main session what an agent already read, long reports full of code or logs, and retrying a weak model on a task it can't do.
- **Parallel agents** save wall-clock time, not tokens, and spike concurrent RPM. Run independent units in small batches rather than launching many agents at once.

## 2. When to Delegate
Delegate when the subagent's work (reading, searching, iterating, writing) is clearly larger than the brief plus the report. Typical cases:
- Research across many files or external docs.
- Implementation that touches several files or needs build/test iterations.
- Mechanical changes repeated across the codebase (splits, moves, renames).

Do it in the main session when:
- The change is small and in files already in your context.
- It's a review fix (section 7).
- The step needs the user (questions, approvals) or is an outward action (commit, push, publish).

## 3. Choosing the Model
Set `model` on every Agent call, using the aliases `haiku`, `sonnet`, or `opus` rather than versioned IDs.

| Use | Model | Examples |
| :--- | :--- | :--- |
| Read-only research or single-file mechanical work | `haiku` | Finding files and usages; looking up a known API in official docs; single-file boilerplate copying an existing repo pattern; renames and moves; running commands and summarizing output. |
| Complex or multi-file work | `sonnet` | Any edit touching 2+ files or complex syntax; multi-file features; debugging with an unknown cause; poorly documented APIs; changes needing judgment within the brief; comparing options with tradeoffs. |
| Rare | `opus` | Only after a sonnet attempt failed for lack of reasoning, not for lack of context. Fix the brief first. |

**Rule of thumb:** If the task is read-only or an exact single-file mechanical change with no open decisions, use `haiku`. Default to `sonnet` for any edit touching 2+ files or requiring design judgment.
**Escalate, don't retry:** If a `haiku` agent fails or returns poor work once, hand the unit to `sonnet` with the findings instead of retrying `haiku`.

**Workflow scripts:** every `agent()` call must set its model explicitly, preferably through a custom agent file with `model: haiku` passed as `agentType`. An agent started without one inherits the session model, which is usually the expensive one. Reserve the flagship model for a single final review.

Agent types: `Explore` for read-only codebase searches, `general-purpose` for implementation and web research, `Plan` when a large change needs a design first.

## 4. Splitting & Launching
1. **Plan first:** Break the task into units with clear inputs, outputs, and file ownership. Research comes before the implementation that depends on it.
2. **Right-size units:** Prefer one agent per coherent unit (a feature, a batch of similar files) over many tiny agents; each spawn re-pays the startup, context, and RPM cost.
3. **Cap parallel concurrency:** Launch at most 2–3 independent units in a single message; if there are more, batch them sequentially so concurrent subagents don't trigger upstream rate limits.
4. **No overlapping edits:** Parallel implementers own disjoint files. If two units must touch the same files, run them in sequence or give each `isolation: "worktree"` and merge the results yourself.
5. **Don't duplicate:** Once a unit is delegated, don't do it yourself. Subagents notify you when they finish; don't poll, and never guess at a pending result. Never wait on long tasks (renders, builds, runs) with `/loop` or `ScheduleWakeup`, since each wake-up costs a full model turn; use a `run_in_background` command, which notifies on exit, or one shell `until <check>; do sleep 30; done` loop.
6. **Reuse context:** Send follow-ups to the agent that already did the work with `SendMessage` instead of starting a new one.

## 5. Writing Briefs
A subagent knows only what the brief says. Keep briefs complete but short:
1. **Goal:** what done looks like, in one or two sentences.
2. **Context:** file paths to read (not pasted file contents), what's already ruled out, and facts already established, so it doesn't rediscover them.
3. **Rules:** "Read and follow the relevant skills in `.claude/skills/`", "Read targeted line ranges instead of whole large files, and never repeat an identical failing command or edit", plus the specific rules that matter for this unit.
4. **Scope:** the files it may change and what's out of scope. No commits, pushes, dependency upgrades, or unrelated refactors.
5. **Verification:** the commands to run before reporting (e.g., `dart run build_runner build --delete-conflicting-outputs`, `flutter analyze`, `flutter test`).
6. **Report format:** concise, under ~200 words unless asked otherwise: files changed, verification commands and their pass/fail result (only the relevant error lines on failure), decisions made, open questions. No code or full logs in the report; the diff is in the repo. For research: the answer, sources, versions, and what it couldn't confirm.

Give facts and goals, not your guess at the answer: an agent handed a hypothesis tends to confirm it.

## 6. Verification
Agents run the verification commands and report results. The main session re-runs them once per batch, after all agents in that batch finish and before reporting to the user, instead of after every agent.

## 7. Review & Fix
The main session reviews delegated work before reporting, scaled to risk:
1. **Start cheap:** `git diff --stat`, the agent's report, and the batch verification run.
2. **Logic changes** (business logic, state, data flow, security, auth): read the full diff of those files.
3. **Mechanical changes** (moves, splits, renames, boilerplate): rely on the checks, grep for rule violations (e.g., files with multiple widget classes), and read a sample of the diff. Read more only if the sample or checks show problems.
4. **Fix only what needs it:** bugs, rule violations, missing requirements, failing checks. Don't rewrite working code to match your own style.
5. **Small fixes yourself, large rework back:** Fix a few lines directly. Send larger problems, with specific findings, to the same agent via `SendMessage`, or to `sonnet` if a `haiku` agent's work needed judgment.
6. **Report honestly:** what was delegated, what you fixed in review, what was verified, and anything left unverified.

## 8. Session Handoff
Keep a short `current-task.md` in the project's memory directory: goal, done, next, blockers. Update it after each milestone and before the session ends, and read it first in a new session. This makes `/clear` safe instead of dragging one long session along.
