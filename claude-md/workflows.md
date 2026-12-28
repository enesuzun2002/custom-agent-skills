## Workflows and subagents
- Ultracode/Workflow scripts: EVERY `agent()` call must pass `agentType: 'workflow-worker'` (Haiku). Omitting it runs the agent on the session model, which wastes usage. Only the single final review may use `model: 'opus'`. Check the script for this before launching.
- When dispatching with the Agent tool, always pass `subagent_type: "workflow-worker"` (Haiku). Without it, the subagent inherits the session model, which may be Sonnet.
- Waiting on long tasks (renders, builds, runs): never poll with /loop or ScheduleWakeup; each wake-up costs a full model turn. Use `run_in_background` Bash, which notifies on exit, or a Bash `until <check>; do sleep 30; done` loop inside one call.
