#!/usr/bin/env bash
# Runs install.sh in a throwaway HOME and checks the rules block and bundle backups.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
unset XDG_CONFIG_HOME CODEX_HOME GIT_CONFIG_GLOBAL
export HOME="$T/home"; P="$T/proj"
B="<!-- custom-agent-skills:begin -->"
# Unanswered prompts hit end of input and take their defaults
run() { (cd "$P" && printf '%s\n' "$@" | bash "$ROOT/install.sh" >"$T/log" 2>&1) || { cat "$T/log"; exit 1; }; }
fail() { echo "FAIL: $1"; exit 1; }
reset() { rm -rf "$HOME" "$P"; mkdir -p "$HOME" "$P"; }
blocks() { [ "$(grep -cxF "$B" "$1")" = 1 ] || fail "$1 must have one block"; }

for c in "5 $P/AGENTS.md" "6 $HOME/.gemini/GEMINI.md" "9 $P/AGENTS.md" "11 $HOME/.codex/AGENTS.md" \
         "12 $P/AGENTS.md" "13 $HOME/.config/opencode/AGENTS.md"; do
  fmt="${c%% *}"; f="${c#* }"; reset
  mkdir -p "$(dirname "$f")"; printf 'my own rule' > "$f"
  run 3 "$fmt"; run 3 "$fmt"; blocks "$f"
  if [ "$fmt" = 9 ]; then grep -qx 'my own rule' "$f".bak-* || fail "9 lost the original"
  else grep -qx 'my own rule' "$f" || fail "$fmt lost user content"; fi
  [ ! -e "$HOME/.claude/agents" ] && [ ! -e "$P/.claude/agents" ] || fail "$fmt installed agents"
done

# Remove restores the file
reset; mkdir -p "$HOME/.codex"; echo mine > "$HOME/.codex/AGENTS.md"
run 3 11; run 4 8; [ "$(cat "$HOME/.codex/AGENTS.md")" = mine ] || fail "remove 8"
echo mine > "$P/AGENTS.md"; run 3 5; run 4 9; [ "$(cat "$P/AGENTS.md")" = mine ] || fail "remove 9"

# OpenCode: an existing CLAUDE.md must not be hidden by a new AGENTS.md
reset; echo mine > "$P/CLAUDE.md"; run 3 12; run 3 12
[ ! -e "$P/AGENTS.md" ] || fail "12 hid CLAUDE.md"; blocks "$P/CLAUDE.md"

# OpenCode global: plugin settings and local plugins are installed, the rest of the folder is untouched
reset; mkdir -p "$HOME/.config/opencode"; echo '{"mine": true}' > "$HOME/.config/opencode/opencode.json"
echo '{"omo": true}' > "$HOME/.config/opencode/oh-my-opencode-slim.json"; echo mine > "$HOME/.config/opencode/notes.txt"
mkdir -p "$HOME/.local/bin"; printf '#!/bin/sh\n' > "$HOME/.local/bin/codebase-memory-mcp"; chmod +x "$HOME/.local/bin/codebase-memory-mcp"
PATH="$HOME/.local/bin:$PATH" run 3 13; PATH="$HOME/.local/bin:$PATH" run 3 13
O="$HOME/.config/opencode"
cmp -s "$ROOT/opencode/oh-my-opencode-slim.json" "$O/oh-my-opencode-slim.json" || fail "13 preset not installed"
grep -qx '{"omo": true}' "$O/oh-my-opencode-slim.json.bak" || fail "13 preset .bak missing"
cmp -s "$ROOT/opencode/dcp.jsonc" "$O/dcp.jsonc" || fail "13 dcp not installed"
cmp -s "$ROOT/opencode/plugins/rtk.ts" "$O/plugins/rtk.ts" || fail "13 rtk not installed"
grep -q "const BIN = '$HOME/.local/bin/codebase-memory-mcp'" "$O/plugins/cbm-augment.ts" || fail "13 cbm path not filled"
grep -q '__CBM_BIN__' "$O/plugins/cbm-augment.ts" && fail "13 placeholder left"
[ "$(cat "$O/notes.txt")" = mine ] || fail "13 touched unrelated files"
[ -z "$(ls -d "$HOME"/.config/opencode.bak-* 2>/dev/null)" ] || fail "13 made a whole-folder copy"
[ "$(jq -c '.plugins' "$O/opencode.json")" = '["oh-my-opencode-slim@latest","cc-safety-net","@tarquinen/opencode-dcp@latest","@dietrichgebert/ponytail@latest"]' ] || fail "13 plugin list"
[ "$(jq '.mine' "$O/opencode.json")" = true ] || fail "13 lost user setting"
[ -n "$(find "$HOME/.config/opencode" -maxdepth 1 -name 'AGENTS.md' -print -quit)" ] || fail "13 wrote no rules"

# Quick global removes a global Dart MCP entry left by an earlier run and keeps the other entries
reset; mkdir -p "$HOME/.config/opencode"
echo '{"mcp": {"dart-mcp-server": {"type": "local", "command": ["dart", "mcp-server"]}, "keep": {"type": "local", "command": ["x"]}}}' > "$HOME/.config/opencode/opencode.json"
run 2
[ "$(jq -c '.mcp | keys' "$HOME/.config/opencode/opencode.json")" = '["keep"]' ] || fail "quick global kept global dart"
[ -f "$HOME/.config/opencode/opencode.json.bak" ] || fail "dart removal made no backup"

# The handoff file is ignored globally, once, in the configured file or the default one
reset; run 3 11; run 3 11
[ "$(cat "$HOME/.config/git/ignore")" = current-task.md ] || fail "default gitignore"
reset; git config --global core.excludesFile '~/my ignore'; printf '*.log' > "$HOME/my ignore"
run 3 11; run 3 11
[ "$(cat "$HOME/my ignore")" = "$(printf '*.log\ncurrent-task.md')" ] || fail "custom gitignore"
[ ! -e "$HOME/.config/git/ignore" ] || fail "wrote the wrong gitignore"

# A damaged block is left alone
reset; mkdir -p "$HOME/.codex"; printf '%s\nkeep\n' "$B" > "$HOME/.codex/AGENTS.md"
run 3 11; [ "$(tail -n 1 "$HOME/.codex/AGENTS.md")" = keep ] || fail "damaged block edited"

# Quick global: a PATH without the four tools, so only the files in HOME decide what is detected
mkdir "$T/bin"; ln -s /usr/bin/* "$T/bin/"; ln -sf /bin/* "$T/bin/"
rm -f "$T/bin/"{claude,codex,opencode,agy,antigravity,codebase-memory-mcp}
export PATH="$T/bin"
reset; if (run 2) >/dev/null; then fail "quick global without tools must fail"; fi

reset; mkdir "$HOME/.codex"; run 2
[ -f "$HOME/.agents/skills/token-efficiency/SKILL.md" ] || fail "codex skills"
[ ! -e "$HOME/.claude" ] && [ ! -e "$HOME/.gemini" ] && [ ! -e "$HOME/.config/opencode" ] || fail "undetected tool set up"

reset; touch "$HOME/.claude.json"; mkdir -p "$HOME/.codex" "$HOME/.config/opencode" "$HOME/.gemini/config"
echo mine > "$HOME/.config/opencode/AGENTS.md"
run 2; run 2
for f in .claude/CLAUDE.md .codex/AGENTS.md .config/opencode/AGENTS.md .gemini/GEMINI.md; do blocks "$HOME/$f"; done
grep -q workflow-worker "$HOME/.claude/CLAUDE.md" || fail "claude workflow rules"
for d in .claude/skills .agents/skills .gemini/config/skills; do
  for s in git-commit-standards token-efficiency external-cli-subagents; do [ -d "$HOME/$d/$s" ] || fail "$d/$s"; done
  [ ! -e "$HOME/$d/flutter-core-ui" ] || fail "flutter skill in $d"
done
[ -d "$HOME/.claude/skills/claude-orchestration" ] && [ ! -e "$HOME/.agents/skills/claude-orchestration" ] || fail "orchestration"
[ -f "$HOME/.claude/agents/workflow-worker.md" ] || fail "worker"
[ ! -e "$HOME/.claude/agents/codebase-memory.md" ] || fail "codebase-memory agents without the server"
[ -z "$(ls -A "$P")" ] || fail "quick global wrote to the project"
[ ! -e "$HOME/.ignore" ] && [ ! -e "$HOME/.geminiignore" ] || fail "ignore file in HOME"
mkdir -p "$HOME/.local/bin"; printf '#!/bin/sh\n' > "$HOME/.local/bin/codebase-memory-mcp"; chmod +x "$HOME/.local/bin/codebase-memory-mcp"
run 2; [ -f "$HOME/.claude/agents/codebase-memory.md" ] || fail "codebase-memory agents"
# Codex agents: the worker is on luna, the codebase-memory agents only when chosen, the rules gain the subagent section
reset; mkdir -p "$HOME/.codex"; run 3 11
f="$HOME/.codex/agents/workflow-worker.toml"; [ -f "$f" ] || fail "codex worker"
grep -q '^model = "gpt-6-luna"' "$f" || fail "codex worker model"
[ ! -e "$HOME/.codex/agents/codebase-memory.toml" ] || fail "codex cbm without choice"
grep -qx '## Subagents' "$HOME/.codex/AGENTS.md" || fail "codex subagent rules"
[ ! -e "$HOME/.claude/agents" ] || fail "codex installed claude agents"

# Quick global finds the binary in HOME and fills its path into the codebase-memory agents
reset; mkdir -p "$HOME/.codex" "$HOME/.local/bin"; printf '#!/bin/sh\n' > "$HOME/.local/bin/codebase-memory-mcp"; chmod +x "$HOME/.local/bin/codebase-memory-mcp"
run 2; c="$HOME/.codex/agents/codebase-memory-auditor.toml"
grep -qF "command = \"$HOME/.local/bin/codebase-memory-mcp\"" "$c" || fail "codex cbm path"
grep -q '__CBM_BIN__' "$HOME"/.codex/agents/*.toml && fail "placeholder left"
grep -q '^model = "gpt-6-luna"' "$c" || fail "codex cbm model"

# Codex defaults: the orchestrator is gpt-6.2-sol unless another choice is typed
reset; mkdir -p "$HOME/.codex"; run 3 11
grep -qx 'model = "gpt-6.2-sol"' "$HOME/.codex/config.toml" || fail "orchestrator default"

# Remove option 10 deletes only the Codex agents
run 4 10 y; [ ! -e "$HOME/.codex/agents/workflow-worker.toml" ] && [ ! -e "$c" ] || fail "remove codex agents"

# The orchestrator edit changes only the top-level model and keeps the backup
GREEN= YELLOW= RED= NC=
eval "$(sed -n '/^set_codex_model()/,/^}/p' "$ROOT/install.sh")"
reset; mkdir -p "$HOME/.codex"; printf 'model = "gpt-6-luna"\n[x]\nmodel = "keep"\n' > "$HOME/.codex/config.toml"
CODEX_HOME="$HOME/.codex" set_codex_model gpt-6.2-sol >/dev/null
[ "$(cat "$HOME/.codex/config.toml")" = "$(printf 'model = "gpt-6.2-sol"\n[x]\nmodel = "keep"')" ] || fail "orchestrator edit"
[ -f "$HOME/.codex/config.toml.bak" ] || fail "orchestrator backup"
printf '[x]\n' > "$HOME/.codex/config.toml"; CODEX_HOME="$HOME/.codex" set_codex_model gpt-6.3-astra >/dev/null
[ "$(head -n 1 "$HOME/.codex/config.toml")" = 'model = "gpt-6.3-astra"' ] || fail "orchestrator prepend"
rm -f "$HOME/.codex/config.toml"; CODEX_HOME="$HOME/.codex" set_codex_model gpt-6.2-sol >/dev/null
[ "$(cat "$HOME/.codex/config.toml")" = 'model = "gpt-6.2-sol"' ] || fail "orchestrator create"
echo OK
