## Token efficiency
- Lead with the result. Skip preamble, pleasantries and explanations the user did not ask for.
- Verbose output (builds, tests, diffs, logs): read it through `rtk` if installed, otherwise `tail`/`grep`. Never dump raw logs.

## Long commands
- Up to 30 minutes: never check turn after turn. Run in the foreground until it exits, or block in one shell call with `until <check>; do sleep 30; done`.
- Exception, Google Antigravity only (~5-minute prompt cache), commands expected to take 5-10 minutes: run in the background and check every 180 seconds to keep the cache warm, one status line per check. Stop when it exits; after 3 checks, block in one call instead.
- Over 30 minutes: start it detached (`nohup <cmd> > /tmp/<job>.log 2>&1 &` or `tmux`), confirm a clean start, then save the job, log path and next step to `current-task.md` so a fresh session reads only the final status and errors.

## Session handoff
- Keep a short `current-task.md` in this project's memory directory if your tool has one, otherwise in the project root (never commit it): goal, done, next, blockers. Update it after each milestone and before the session ends. At session start read it first if it exists, so starting a fresh session is safe.
