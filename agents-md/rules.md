## Token efficiency
- Lead with the result. Skip preamble, pleasantries and explanations the user did not ask for.
- Waiting on long tasks (renders, builds, runs): never check on them turn after turn; each check costs a full model turn. Run the command in the foreground until it exits, or block in one shell call with `until <check>; do sleep 30; done`.

## Session handoff
- Keep a short `current-task.md` in this project's memory directory if your tool has one, otherwise in the project root (never commit it): goal, done, next, blockers. Update it after each milestone and before the session ends. At session start read it first if it exists, so starting a fresh session is safe.
