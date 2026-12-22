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

# Claude Code quick global keeps its own rules
reset; run 2; run 2; blocks "$HOME/.claude/CLAUDE.md"
grep -q workflow-worker "$HOME/.claude/CLAUDE.md" || fail "claude workflow rules"
echo OK
