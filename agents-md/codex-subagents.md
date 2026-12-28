## Subagents
- Give reading, searching and mechanical edits to a cheap subagent (an installed agent set to `gpt-6-luna`, such as `workflow-worker` or `codebase-memory-scout`). Keep planning and review on this session's model.
- Name the agent when you spawn one. An agent without a `model` inherits this session's model, which is the expensive one.
- If a cheap subagent fails or returns poor work once, do the work yourself instead of retrying it.
