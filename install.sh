#!/usr/bin/env bash

# Color codes for clean and premium terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Enforce script is run under Bash to prevent incompatible behavior (like read -p in zsh/sh)
if [ -z "$BASH_VERSION" ]; then
  exec bash "$0" "$@"
fi

# Determine root of the custom-flutter-skills directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
PATTERNS_FILE="$SCRIPT_DIR/ignore-patterns.txt"

echo -e "${CYAN}${BOLD}===================================================${NC}"
echo -e "${CYAN}${BOLD}   Flutter Custom AI Skills Installer & Bundler    ${NC}"
echo -e "${CYAN}${BOLD}===================================================${NC}"
echo ""

# Verify we have the skills directories
SKILLS=("riverpod-app-architecture" "getx-modelhelper-architecture" "flutter-core-ui" "forui-design" "material-design" "data-gorouter" "git-commit-standards" "token-efficiency" "flutter-hooks" "supabase-flutter" "flutter-codebase-audit" "premium-design" "claude-orchestration" "flutter-testing" "flutter-debugging" "external-cli-subagents")
for skill in "${SKILLS[@]}"; do
  if [ ! -d "$SCRIPT_DIR/$skill" ]; then
    echo -e "${RED}[Error] Could not find skill directory: $skill under $SCRIPT_DIR${NC}"
    exit 1
  fi
done

# Print the non-comment, non-empty lines of ignore-patterns.txt
read_patterns() {
  grep -v '^[[:space:]]*#' "$PATTERNS_FILE" | grep -v '^[[:space:]]*$'
}

# Append patterns to a gitignore-syntax file, skipping lines already present
write_ignore_file() {
  local file="$1" added=0
  touch "$file"
  # Never glue a pattern onto a last line that lacks its newline
  if [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ]; then
    echo >> "$file"
  fi
  while IFS= read -r pattern; do
    if ! grep -qxF -- "$pattern" "$file"; then
      echo "$pattern" >> "$file"
      added=$((added + 1))
    fi
  done < <(read_patterns)
  if [ "$added" -gt 0 ]; then
    echo -e "${GREEN}  Updated $file (+$added patterns)${NC}"
  else
    echo -e "${GREEN}  $file already up to date${NC}"
  fi
}

# Comment- and format-preserving JSON/JSONC editor (scripts/jsonc_merge.py), when python3 works
JSONC_TOOL="$SCRIPT_DIR/scripts/jsonc_merge.py"
HAVE_JSONC_TOOL=0
if [ -f "$JSONC_TOOL" ] && command -v python3 &>/dev/null && python3 -I -c 'import json' &>/dev/null; then
  HAVE_JSONC_TOOL=1
fi
jsonc_tool() {
  python3 -I "$JSONC_TOOL" "$@"
}

# Merge a jq filter into a JSON or JSONC file, creating it if missing.
# The jq filter defines the change. Existing files are edited as text (comments, formatting,
# and key order kept) and the edit is verified before writing. Without python3, plain JSON
# is rewritten by jq and JSONC is skipped. Unparseable files and unexpected structures are
# left untouched, unchanged results are not rewritten, a changed file is backed up to
# <file>.bak once per run, and content is written in place so symlinks and permissions survive.
merge_json() {
  local file="$1" filter="$2"
  shift 2
  if ! command -v jq &>/dev/null; then
    echo -e "${YELLOW}  [Skipped] jq is not installed; cannot safely merge $file${NC}"
    return 1
  fi
  local src tmp
  src="$(mktemp)"
  tmp="$(mktemp)"
  if [ ! -s "$file" ]; then
    echo '{}' > "$src"
  elif [ "$HAVE_JSONC_TOOL" -eq 1 ] && jsonc_tool parse "$file" > "$src" 2>/dev/null; then
    :
  elif [ "$HAVE_JSONC_TOOL" -eq 0 ] && jq empty "$file" &>/dev/null; then
    cat "$file" > "$src"
  else
    rm -f "$src" "$tmp"
    if [ "$HAVE_JSONC_TOOL" -eq 0 ] && [[ "$file" == *.jsonc ]]; then
      echo -e "${YELLOW}  [Skipped] Editing $file (JSONC) needs python3; left unchanged. Add the setting by hand.${NC}"
    else
      echo -e "${YELLOW}  [Skipped] $file is not valid JSON/JSONC (or needs python3 to read comments); left unchanged. Add the setting by hand.${NC}"
    fi
    return 1
  fi
  if ! jq "$@" "$filter" "$src" > "$tmp" 2>/dev/null; then
    rm -f "$src" "$tmp"
    echo -e "${YELLOW}  [Skipped] $file has an unexpected structure; left unchanged. Add the setting by hand.${NC}"
    return 1
  fi
  if [ -s "$file" ] && jq -e --slurpfile new "$tmp" '. == $new[0]' "$src" &>/dev/null; then
    rm -f "$src" "$tmp"
    echo -e "${GREEN}  $file already up to date${NC}"
    return 0
  fi
  rm -f "$src"
  # Edit the existing text in place of a full rewrite, so comments and formatting survive
  if [ -s "$file" ] && [ "$HAVE_JSONC_TOOL" -eq 1 ]; then
    local edited
    edited="$(mktemp)"
    if ! jsonc_tool apply "$file" "$tmp" "$edited" 2>/dev/null; then
      rm -f "$tmp" "$edited"
      echo -e "${YELLOW}  [Skipped] Could not edit $file without losing content; left unchanged. Add the setting by hand.${NC}"
      return 1
    fi
    mv "$edited" "$tmp"
  fi
  local existed=0
  [ -s "$file" ] && existed=1
  # Back up the user's original once per run; skip files this run created or already backed up
  if [ "$existed" -eq 1 ] && [[ "$CREATED_FILES$BACKED_UP_FILES" != *"|$file|"* ]]; then
    cp -p "$file" "$file.bak"
    BACKED_UP_FILES="$BACKED_UP_FILES|$file|"
  fi
  mkdir -p "$(dirname "$file")"
  cat "$tmp" > "$file"
  rm -f "$tmp"
  if [ "$existed" -eq 0 ]; then
    CREATED_FILES="$CREATED_FILES|$file|"
    echo -e "${GREEN}  Created $file${NC}"
  elif [[ "$CREATED_FILES" == *"|$file|"* ]]; then
    echo -e "${GREEN}  Updated $file${NC}"
  else
    echo -e "${GREEN}  Updated $file (previous version saved as $file.bak)${NC}"
  fi
}

# OpenCode reads opencode.json or opencode.jsonc. Print the existing one (opencode.json wins
# when both exist), or opencode.json for a new config.
opencode_config() {
  local dir="$1"
  if [ ! -f "$dir/opencode.json" ] && [ -f "$dir/opencode.jsonc" ]; then
    echo "$dir/opencode.jsonc"
  else
    echo "$dir/opencode.json"
  fi
}
CREATED_FILES=""
BACKED_UP_FILES=""

pick_project_path() {
  echo -e "${BOLD}Install location${NC}"
  CANDS=()
  SEEN=" "
  for d in "$(pwd)" "$(pwd)"/*/ "$(pwd)"/../*/; do
    d="${d%/}"
    [ -f "$d/pubspec.yaml" ] || continue
    d="$(cd "$d" && pwd)"
    [[ "$SEEN" == *" $d "* ]] && continue
    SEEN="$SEEN$d "
    [ "${#CANDS[@]}" -lt 8 ] && CANDS+=("$d")
  done
  echo "  [0] Current directory ($(pwd))"
  i=1
  for d in "${CANDS[@]}"; do
    echo "  [$i] $d (Flutter project)"
    i=$((i + 1))
  done
  echo "  [p] Enter another path"
  read -p "Select location (default: 0): " LOC
  LOC="${LOC:-0}"
  if [ "$LOC" = "0" ]; then
    TARGET_PATH="$(pwd)"
  elif [ "$LOC" = "p" ] || [ "$LOC" = "P" ]; then
    read -p "Enter the absolute path of the project: " TARGET_PATH
  elif [[ "$LOC" =~ ^[0-9]+$ ]] && [ "$LOC" -le "${#CANDS[@]}" ]; then
    TARGET_PATH="${CANDS[$((LOC - 1))]}"
  else
    echo -e "${RED}[Error] Invalid option selected.${NC}"
    exit 1
  fi
  TARGET_PATH="$(cd "$TARGET_PATH" &>/dev/null && pwd)"
  if [ -z "$TARGET_PATH" ]; then
    echo -e "${RED}[Error] Invalid or non-existent directory path.${NC}"
    exit 1
  fi
}

# Managed rules block: everything between the markers belongs to the installer
RULES_BEGIN="<!-- custom-agent-skills:begin -->"
RULES_END="<!-- custom-agent-skills:end -->"
# Print a file without its managed block; fails when the end marker is missing, since the
# block's extent is then unknown and user content could be dropped
strip_rules_block() {
  awk -v b="$RULES_BEGIN" -v e="$RULES_END" '$0==b{skip=1} !skip{print} $0==e{skip=0} END{exit skip}' "$1"
}
# Write stdin as the managed block of a file, replacing an earlier block and keeping the rest
write_rules_block() {
  local file="$1" tmp existed=0
  tmp="$(mktemp)"
  if [ -s "$file" ]; then
    existed=1
    if ! strip_rules_block "$file" > "$tmp" || ! cp -p "$file" "$file.bak"; then
      rm -f "$tmp"
      echo -e "${YELLOW}  [Skipped] Could not safely edit $file (missing end marker or backup failed); left unchanged${NC}"
      return 1
    fi
  fi
  [ -s "$tmp" ] && [ -n "$(tail -c 1 "$tmp")" ] && echo >> "$tmp"
  { echo "$RULES_BEGIN"; cat; echo "$RULES_END"; } >> "$tmp"
  mkdir -p "$(dirname "$file")"
  cat "$tmp" > "$file"
  rm -f "$tmp"
  if [ "$existed" -eq 1 ]; then
    echo -e "${GREEN}Updated rules in $file (previous version saved as $file.bak)${NC}"
  else
    echo -e "${GREEN}Created $file with the rules${NC}"
  fi
}

# The neutral rules may put current-task.md in a project root; keep it out of every repo's commits
ignore_handoff_file() {
  local file
  command -v git &>/dev/null || return 0
  file="$(git config --global --type=path core.excludesFile 2>/dev/null)"
  file="${file:-${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore}"
  grep -qxF current-task.md "$file" 2>/dev/null && return 0
  mkdir -p "$(dirname "$file")"
  # Never glue the entry onto a last line that lacks its newline
  [ -s "$file" ] && [ -n "$(tail -c 1 "$file")" ] && echo >> "$file"
  if echo current-task.md >> "$file"; then
    echo -e "${GREEN}Added current-task.md to the global gitignore ($file)${NC}"
  else
    echo -e "${YELLOW}  [Manual] Add current-task.md to your global gitignore ($file)${NC}"
  fi
}

# Remove mode: undo selected parts of an earlier install (multi-select, nothing is touched unasked)
remove_rules_block() {
  local file="$1" tmp
  if [ ! -f "$file" ] || ! grep -qxF "$RULES_BEGIN" "$file"; then
    echo -e "${YELLOW}  No installer rules block in $file${NC}"
    return
  fi
  tmp="$(mktemp)"
  if strip_rules_block "$file" > "$tmp" && cp -p "$file" "$file.bak"; then
    cat "$tmp" > "$file"
    echo -e "${GREEN}  Removed the rules block from $file (previous version saved as $file.bak)${NC}"
  else
    echo -e "${YELLOW}  [Skipped] Could not safely edit $file (missing end marker or backup failed); left unchanged${NC}"
  fi
  rm -f "$tmp"
}
remove_dart_json() {
  local file="$1" filter="$2" tmp
  if [ ! -f "$file" ]; then echo -e "${YELLOW}  $file not found${NC}"; return; fi
  # merge_json never deletes keys (it protects comments), so plain JSON is rewritten by jq with a backup
  if command -v jq &>/dev/null && jq empty "$file" &>/dev/null; then
    tmp="$(mktemp)"
    if jq "$filter" "$file" > "$tmp" 2>/dev/null; then
      cp -p "$file" "$file.bak"; cat "$tmp" > "$file"
      echo -e "${GREEN}  Removed dart-mcp-server from $file (previous version saved as $file.bak)${NC}"
    else
      echo -e "${YELLOW}  Unexpected structure in $file; left unchanged${NC}"
    fi
    rm -f "$tmp"
  else
    echo -e "${YELLOW}  [Manual] $file has comments or jq is missing; delete the dart-mcp-server entry by hand${NC}"
  fi
}
# Codex custom agents (codex-agents/*.toml) go to $CODEX_HOME/agents; the codebase-memory
# template has a placeholder for the MCP binary path, filled in here
CODEX_AGENTS_DIR="${CODEX_HOME:-$HOME/.codex}/agents"
install_codex_agents() {
  local inc_worker="$1" inc_cbm="$2" cbm_bin f name tmp
  cbm_bin="$(command -v codebase-memory-mcp 2>/dev/null || true)"
  [ -n "$cbm_bin" ] || cbm_bin="$HOME/.local/bin/codebase-memory-mcp"
  mkdir -p "$CODEX_AGENTS_DIR"
  for f in "$SCRIPT_DIR"/codex-agents/*.toml; do
    name="$(basename "$f")"
    case "$name" in
      workflow-worker.toml) [[ "$inc_worker" =~ ^[Yy]$ ]] || continue ;;
      codebase-memory*) [[ "$inc_cbm" =~ ^[Yy]$ ]] || continue ;;
    esac
    tmp="$(mktemp)"
    sed "s|__CBM_BIN__|$cbm_bin|" "$f" > "$tmp"
    if [ -f "$CODEX_AGENTS_DIR/$name" ] && ! cmp -s "$tmp" "$CODEX_AGENTS_DIR/$name"; then
      cp -p "$CODEX_AGENTS_DIR/$name" "$CODEX_AGENTS_DIR/$name.bak"
      echo -e "${YELLOW}  Existing $name saved as $name.bak${NC}"
    fi
    cat "$tmp" > "$CODEX_AGENTS_DIR/$name"
    rm -f "$tmp"
    echo -e "${GREEN}Installed $name to $CODEX_AGENTS_DIR${NC}"
  done
}
# Set the top-level model in config.toml (the orchestrator); the first table ends the top level
set_codex_model() {
  local model="$1" file="${CODEX_HOME:-$HOME/.codex}/config.toml" tmp
  mkdir -p "$(dirname "$file")"
  if [ ! -f "$file" ]; then
    printf 'model = "%s"\n' "$model" > "$file"
  else
    cp -p "$file" "$file.bak"
    tmp="$(mktemp)"
    if awk '/^\[/{exit} /^model[[:space:]]*=/{f=1} END{exit !f}' "$file"; then
      awk -v m="$model" '/^\[/{t=1} !t && !d && /^model[[:space:]]*=/{print "model = \"" m "\""; d=1; next} {print}' "$file" > "$tmp"
    else
      { printf 'model = "%s"\n' "$model"; cat "$file"; } > "$tmp"
    fi
    cat "$tmp" > "$file"; rm -f "$tmp"
  fi
  echo -e "${GREEN}Orchestrator model set to $model in $file (previous version saved as $file.bak)${NC}"
}
remove_agents() {
  local dir="$1" found=() f
  for f in "$dir"/workflow-worker.md "$dir"/codebase-memory*.md "$dir"/workflow-worker.toml "$dir"/codebase-memory*.toml; do [ -f "$f" ] && found+=("$f"); done
  if [ "${#found[@]}" -eq 0 ]; then echo -e "${YELLOW}  No installer agents in $dir${NC}"; return; fi
  printf '    %s\n' "${found[@]}"
  builtin read -p "  Delete these files? They may be edited copies. (y/n, default: n): " CONFIRM
  if [[ "${CONFIRM:-n}" =~ ^[Yy]$ ]]; then rm -f "${found[@]}"; echo -e "${GREEN}  Deleted${NC}"; fi
}
run_remove() {
  echo ""
  echo -e "${BOLD}Remove${NC} (several numbers allowed, e.g. 1 4)"
  echo "  [1] Dart MCP server - Claude Code global (all projects)"
  echo "  [2] Dart MCP server - Claude Code, one project (.mcp.json)"
  echo "  [3] Dart MCP server - OpenCode (global config and one project)"
  echo "  [4] Claude Code rules block - global (~/.claude/CLAUDE.md)"
  echo "  [5] Claude Code rules block - one project (CLAUDE.md)"
  echo "  [6] Installer agents - global (~/.claude/agents)"
  echo "  [7] Installer agents - one project (.claude/agents)"
  echo "  [8] Rules block - Codex, OpenCode and Antigravity global files"
  echo "  [9] Rules block - one project (AGENTS.md)"
  echo "  [10] Installer agents - Codex (~/.codex/agents)"
  builtin read -p "Select (default: none): " CHOICES
  [ -z "$CHOICES" ] && { echo "Nothing selected."; return; }
  if [[ " $CHOICES " =~ [[:space:]](2|3|5|7|9)[[:space:]] ]]; then echo ""; pick_project_path; fi
  local DART_JSON='del(.mcpServers["dart-mcp-server"])' DART_OC='del(.mcp["dart-mcp-server"])'
  local c
  for c in $CHOICES; do
    case $c in
      1)
        if command -v claude &>/dev/null && claude mcp get dart-mcp-server &>/dev/null; then
          claude mcp remove --scope user dart-mcp-server &>/dev/null \
            && echo -e "${GREEN}  Removed dart-mcp-server from Claude Code (all projects)${NC}" \
            || echo -e "${YELLOW}  [Manual] Run: claude mcp remove --scope user dart-mcp-server${NC}"
        else
          echo -e "${YELLOW}  dart-mcp-server is not registered globally in Claude Code${NC}"
        fi
        ;;
      2) remove_dart_json "$TARGET_PATH/.mcp.json" "$DART_JSON" ;;
      3)
        OCG="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
        [ -f "$OCG/opencode.json" ] || [ -f "$OCG/opencode.jsonc" ] && remove_dart_json "$(opencode_config "$OCG")" "$DART_OC"
        [ -f "$TARGET_PATH/opencode.json" ] || [ -f "$TARGET_PATH/opencode.jsonc" ] && remove_dart_json "$(opencode_config "$TARGET_PATH")" "$DART_OC"
        ;;
      4) remove_rules_block "$HOME/.claude/CLAUDE.md" ;;
      5) remove_rules_block "$TARGET_PATH/CLAUDE.md" ;;
      6) remove_agents "$HOME/.claude/agents" ;;
      7) remove_agents "$TARGET_PATH/.claude/agents" ;;
      8)
        remove_rules_block "${CODEX_HOME:-$HOME/.codex}/AGENTS.md"
        remove_rules_block "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/AGENTS.md"
        remove_rules_block "$HOME/.gemini/GEMINI.md"
        ;;
      9) remove_rules_block "$TARGET_PATH/AGENTS.md" ;;
      10) remove_agents "$CODEX_AGENTS_DIR" ;;
      *) echo -e "${RED}  Unknown choice: $c${NC}" ;;
    esac
  done
  echo ""
  echo -e "${GREEN}${BOLD}Done.${NC}"
}

# Quick global: print the global output format of every supported tool found on this machine.
# Claude Code goes first so OpenCode sees the CLAUDE.md it may fall back to.
# ~/.claude alone proves nothing, because the OpenCode install creates it too.
detect_global_formats() {
  { command -v claude &>/dev/null || [ -f "$HOME/.claude.json" ]; } && echo 8
  { command -v codex &>/dev/null || [ -d "${CODEX_HOME:-$HOME/.codex}" ]; } && echo 11
  { command -v opencode &>/dev/null || [ -d "${XDG_CONFIG_HOME:-$HOME/.config}/opencode" ]; } && echo 13
  { command -v agy &>/dev/null || command -v antigravity &>/dev/null || [ -d "$HOME/.gemini/config" ] || [ -d "$HOME/.gemini/antigravity-cli" ]; } && echo 6
  return 0
}
run_quick_global() {
  local fmt name formats failed=0
  formats="$(detect_global_formats)"
  if [ -z "$formats" ]; then
    echo -e "${RED}[Error] Found none of Claude Code, Codex, OpenCode or Antigravity. Use Custom to install anyway.${NC}"
    return 1
  fi
  for fmt in $formats; do
    case $fmt in 8) name="Claude Code" ;; 11) name="Codex" ;; 13) name="OpenCode" ;; 6) name="Antigravity" ;; esac
    echo -e "\n${CYAN}${BOLD}=== $name ===${NC}"
    # One run per tool: the rest of this script handles a single output format
    if ! bash "$SCRIPT_DIR/install.sh" --quick-global "$fmt"; then
      echo -e "${RED}[Error] $name setup failed.${NC}"
      failed=1
    fi
  done
  return "$failed"
}

# 1. Install mode: presets answer every later question with its recommended default
if [ "$1" = "--quick-global" ]; then
  # Internal: one tool of a quick global run
  MODE=2
else
echo -e "${BOLD}1. Install Mode${NC}"
echo "  [1] Quick local   - Claude Code, one project (.claude/), recommended defaults"
echo "  [2] Quick global  - every detected tool (Claude Code, Codex, OpenCode, Antigravity), all projects"
echo "  [3] Custom        - choose the tool, location and every skill yourself"
echo "  [4] Remove        - uninstall things this installer set up (Dart MCP server, rules, agents)"
read -p "Select mode (1-4, default: 1): " MODE
MODE="${MODE:-1}"
fi

QUICK=0
OUT_FORMAT=""
case $MODE in
  1) OUT_FORMAT=7; QUICK=1 ;;
  2)
    [ "$1" = "--quick-global" ] || { run_quick_global; exit; }
    OUT_FORMAT="$2"; QUICK=1
    ;;
  3)
    echo ""
    echo -e "${BOLD}Choose the tool and output format${NC}"
    echo "  [1] .cursorrules (Cursor IDE)"
    echo "  [2] .windsurfrules (Windsurf IDE)"
    echo "  [3] .clinerules (Cline, Roo Code)"
    echo "  [4] .github/copilot-instructions.md (GitHub Copilot)"
    echo "  [5] .agents/skills/ (Antigravity IDE & Codex - Local Project)"
    echo "  [6] ~/.gemini/config/skills/ (Antigravity Global - CLI & IDE)"
    echo "  [7] .claude/skills/ + agents (Claude Code - Local Project)"
    echo "  [8] ~/.claude/skills/ + agents (Claude Code - Global)"
    echo "  [9] AGENTS.md (OpenCode & Codex)"
    echo "  [10] CLAUDE.md (Claude Code)"
    echo "  [11] ~/.agents/skills/ (Codex - Global)"
    echo "  [12] .claude/skills/ (OpenCode - Local Project)"
    echo "  [13] ~/.claude/skills/ (OpenCode - Global)"
    read -p "Select format (1-13, default: 7): " OUT_FORMAT
    OUT_FORMAT="${OUT_FORMAT:-7}"
    ;;
  4) run_remove; exit 0 ;;
  *) echo -e "${RED}[Error] Invalid option selected.${NC}"; exit 1 ;;
esac

OUT_FILE=""
case $OUT_FORMAT in
  1) OUT_FILE=".cursorrules" ;;
  2) OUT_FILE=".windsurfrules" ;;
  3) OUT_FILE=".clinerules" ;;
  4) OUT_FILE=".github/copilot-instructions.md" ;;
  5) OUT_FILE=".agents" ;;
  6) OUT_FILE="global-agents" ;;
  7) OUT_FILE=".claude" ;;
  8) OUT_FILE="global-claude" ;;
  9) OUT_FILE="AGENTS.md" ;;
  10) OUT_FILE="CLAUDE.md" ;;
  11) OUT_FILE="global-codex" ;;
  12) OUT_FILE=".claude" ;;
  13) OUT_FILE="global-claude" ;;
  *)
    echo -e "${RED}[Error] Invalid option selected.${NC}"
    exit 1
    ;;
esac
echo ""

# Location: global Claude Code/OpenCode installs use $HOME; everything else needs a project
# (ignore rules and settings are written there). Detected Flutter projects are offered as choices.
if [[ "$OUT_FORMAT" =~ ^(8|13)$ ]] || [ "$MODE" = "2" ]; then
  TARGET_PATH="$HOME"
else
  pick_project_path
fi
echo -e "${GREEN}Using target path: $TARGET_PATH${NC}"
echo ""

# Per-mode defaults. Quick local = Flutter skills only; quick global = generic (non-Flutter) skills only.
DEF_FLUTTER=y; DEF_GENERIC=y; DEF_ARCH=1; DEF_DESIGN=2; DEF_CBM=n
[ "$MODE" = "1" ] && DEF_GENERIC=n
[ "$MODE" = "2" ] && { DEF_FLUTTER=n; DEF_ARCH=3; DEF_DESIGN=3; }
# The codebase-memory agents are useless without their MCP server
[ "$MODE" = "2" ] && { command -v codebase-memory-mcp &>/dev/null || [ -x "$HOME/.local/bin/codebase-memory-mcp" ]; } && DEF_CBM=y

# Quick modes answer every remaining question with its default: read keeps the variable empty
if [ "$QUICK" -eq 1 ]; then
  echo -e "${YELLOW}Quick mode: using recommended defaults for all remaining questions.${NC}"
  # Only the interactive prompts (read -p) are answered; file-reading loops keep the real read
  read() { if [ "$1" = "-p" ]; then printf -v "${@: -1}" ''; else builtin read "$@"; fi; }
fi

# Choose rules/skills to include
echo -e "${BOLD}2. Select Skills to Include${NC}"
echo -e "Architecture and design system are single-choice so contradicting rules are never installed together."
echo ""

SELECTED_SKILLS=()

# 1. Architecture (mutually exclusive)
echo "  Architecture:"
echo "    [1] Riverpod App Architecture"
echo "    [2] GetX & ModelHelper Architecture"
echo "    [3] None"
read -p "  Select architecture (1-3, default: $DEF_ARCH): " ARCH
ARCH="${ARCH:-$DEF_ARCH}"
case $ARCH in
  1) SELECTED_SKILLS+=("riverpod-app-architecture") ;;
  2) SELECTED_SKILLS+=("getx-modelhelper-architecture") ;;
  3) ;;
  *) echo -e "${RED}[Error] Invalid option selected.${NC}"; exit 1 ;;
esac

# 2. Design system (mutually exclusive, both build on flutter-core-ui)
echo "  Design system:"
echo "    [1] ForUI"
echo "    [2] Material 3"
echo "    [3] None"
read -p "  Select design system (1-3, default: $DEF_DESIGN): " DESIGN
DESIGN="${DESIGN:-$DEF_DESIGN}"
case $DESIGN in
  1) SELECTED_SKILLS+=("flutter-core-ui" "forui-design") ;;
  2) SELECTED_SKILLS+=("flutter-core-ui" "material-design") ;;
  3)
    read -p "  Include Flutter Core UI Baseline? (y/n, default: $DEF_FLUTTER): " INC_CORE_UI
    INC_CORE_UI="${INC_CORE_UI:-$DEF_FLUTTER}"
    if [[ "$INC_CORE_UI" =~ ^[Yy]$ ]]; then
      SELECTED_SKILLS+=("flutter-core-ui")
    fi
    ;;
  *) echo -e "${RED}[Error] Invalid option selected.${NC}"; exit 1 ;;
esac

# 2b. Premium design direction (builds on the UI baseline)
if [[ " ${SELECTED_SKILLS[*]} " == *" flutter-core-ui "* ]]; then
  read -p "  Include Premium Design direction (restrained, non-generic visual style)? (y/n, default: n): " INC_PREMIUM
  INC_PREMIUM="${INC_PREMIUM:-n}"
  if [[ "$INC_PREMIUM" =~ ^[Yy]$ ]]; then
    SELECTED_SKILLS+=("premium-design")
  fi
fi

# 3. Data, Routing & Networking (GoRouter, Dio, Hive)
read -p "  Include Data, Routing & Networking (GoRouter, Dio, Hive)? (y/n, default: $DEF_FLUTTER): " INC_DATA
INC_DATA="${INC_DATA:-$DEF_FLUTTER}"
if [[ "$INC_DATA" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("data-gorouter")
fi

# 3b. Supabase Backend
read -p "  Include Supabase Backend (auth, database, storage, edge functions)? (y/n, default: n): " INC_SUPABASE
INC_SUPABASE="${INC_SUPABASE:-n}"
if [[ "$INC_SUPABASE" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("supabase-flutter")
fi

# 4. Flutter Hooks (defaults on only alongside Riverpod)
HOOKS_DEFAULT="n"
if [ "$ARCH" = "1" ] && [ "$DEF_FLUTTER" = "y" ]; then
  HOOKS_DEFAULT="y"
fi
read -p "  Include Flutter Hooks? (y/n, default: $HOOKS_DEFAULT): " INC_HOOKS
INC_HOOKS="${INC_HOOKS:-$HOOKS_DEFAULT}"
if [[ "$INC_HOOKS" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("flutter-hooks")
fi

# 5. Git Commit Standards
read -p "  Include Git Commit Standards? (y/n, default: $DEF_GENERIC): " INC_GIT
INC_GIT="${INC_GIT:-$DEF_GENERIC}"
if [[ "$INC_GIT" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("git-commit-standards")
fi

# 6. Codebase Audit (on demand)
read -p "  Include Codebase Audit (duplication, rule compliance, dead code)? (y/n, default: $DEF_FLUTTER): " INC_AUDIT
INC_AUDIT="${INC_AUDIT:-$DEF_FLUTTER}"
if [[ "$INC_AUDIT" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("flutter-codebase-audit")
fi

# 6b. Testing
read -p "  Include Testing (unit, widget, integration tests and mocking)? (y/n, default: $DEF_FLUTTER): " INC_TESTING
INC_TESTING="${INC_TESTING:-$DEF_FLUTTER}"
if [[ "$INC_TESTING" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("flutter-testing")
fi

# 6c. Debugging
read -p "  Include Debugging (analyzer, runtime and layout errors, hot reload)? (y/n, default: $DEF_FLUTTER): " INC_DEBUGGING
INC_DEBUGGING="${INC_DEBUGGING:-$DEF_FLUTTER}"
if [[ "$INC_DEBUGGING" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("flutter-debugging")
fi

# 7. Claude Orchestration (Claude Code only)
if [[ "$OUT_FORMAT" =~ ^(7|8|10)$ ]]; then
  read -p "  Include Claude Orchestration (subagent delegation, Claude Code only)? (y/n, default: $DEF_GENERIC): " INC_ORCH
  INC_ORCH="${INC_ORCH:-$DEF_GENERIC}"
  if [[ "$INC_ORCH" =~ ^[Yy]$ ]]; then
    SELECTED_SKILLS+=("claude-orchestration")
  fi
fi

# External CLI Subagents (codex / opencode)
read -p "  Include External CLI Subagents (delegate to codex/opencode CLI)? (y/n, default: $DEF_GENERIC): " INC_EXT
INC_EXT="${INC_EXT:-$DEF_GENERIC}"
if [[ "$INC_EXT" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("external-cli-subagents")
fi

# 8. Token Efficiency & Command Wrapping (rtk)
read -p "  Include Token Efficiency & rtk Command Wrapping? (y/n, default: $DEF_GENERIC): " INC_EFFICIENCY
INC_EFFICIENCY="${INC_EFFICIENCY:-$DEF_GENERIC}"
if [[ "$INC_EFFICIENCY" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("token-efficiency")
fi

if [ ${#SELECTED_SKILLS[@]} -eq 0 ]; then
  echo -e "${YELLOW}[Warning] No skills selected. Exiting without changes.${NC}"
  exit 0
fi

echo ""

# claude-orchestration relies on Claude Code's Agent tool; drop it for other harnesses
if [[ " ${SELECTED_SKILLS[*]} " == *" claude-orchestration "* ]] && [[ ! "$OUT_FORMAT" =~ ^(7|8|10)$ ]]; then
  FILTERED=()
  for skill in "${SELECTED_SKILLS[@]}"; do
    [ "$skill" != "claude-orchestration" ] && FILTERED+=("$skill")
  done
  SELECTED_SKILLS=("${FILTERED[@]}")
  echo -e "${YELLOW}[Skipped] claude-orchestration only works with Claude Code (options 7, 8, 10).${NC}"
  if [ ${#SELECTED_SKILLS[@]} -eq 0 ]; then
    echo -e "${YELLOW}[Warning] No skills left to install. Exiting without changes.${NC}"
    exit 0
  fi
fi

# Install one OpenCode plugin file or setting. Identical files are left alone; a different one is
# saved as <file>.bak before it is replaced. A .json/.jsonc sibling takes precedence, so it is left alone.
install_opencode_file() {
  local src="$1" dst="$2" other=""
  case "$dst" in
    *.json) other="${dst}c" ;;
    *.jsonc) other="${dst%c}" ;;
  esac
  if [ -n "$other" ] && [ -f "$other" ]; then
    echo -e "${YELLOW}  [Skipped] $other takes precedence over $dst; left unchanged${NC}"
    return
  fi
  if [ -f "$dst" ] && cmp -s "$src" "$dst"; then
    echo -e "${GREEN}  $dst already up to date${NC}"
    return
  fi
  [ -f "$dst" ] && cp -p "$dst" "$dst.bak"
  cat "$src" > "$dst"
  echo -e "${GREEN}  Installed $dst${NC}"
}

# OpenCode global (option 13): the plugins, their settings, and their registration in opencode.json.
# Only these files are written; the rest of the OpenCode config folder is never copied or touched.
if [ "$OUT_FORMAT" -eq 13 ]; then
  OCG="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
  read -p "  Install the OpenCode plugins and their settings (oh-my-opencode-slim, DCP, rtk, cbm-augment, cc-safety-net, ponytail)? (y/n, default: y): " INC_PLUGINS
  INC_PLUGINS="${INC_PLUGINS:-y}"
  if [[ "$INC_PLUGINS" =~ ^[Yy]$ ]]; then
    mkdir -p "$OCG/plugins"
    install_opencode_file "$SCRIPT_DIR/opencode/oh-my-opencode-slim.json" "$OCG/oh-my-opencode-slim.json"
    install_opencode_file "$SCRIPT_DIR/opencode/dcp.jsonc" "$OCG/dcp.jsonc"
    install_opencode_file "$SCRIPT_DIR/opencode/plugins/rtk.ts" "$OCG/plugins/rtk.ts"
    # cbm-augment calls the codebase-memory binary by absolute path; fill it in from this machine
    CBM_BIN="$(command -v codebase-memory-mcp || true)"
    [ -z "$CBM_BIN" ] && [ -x "$HOME/.local/bin/codebase-memory-mcp" ] && CBM_BIN="$HOME/.local/bin/codebase-memory-mcp"
    if [ -n "$CBM_BIN" ]; then
      CBM_TMP="$(mktemp)"
      sed "s|__CBM_BIN__|$CBM_BIN|" "$SCRIPT_DIR/opencode/plugins/cbm-augment.ts" > "$CBM_TMP"
      install_opencode_file "$CBM_TMP" "$OCG/plugins/cbm-augment.ts"
      rm -f "$CBM_TMP"
    else
      echo -e "${YELLOW}  [Skipped] cbm-augment: codebase-memory-mcp not found${NC}"
    fi
    # Npm plugins are added to the existing list; other plugins and settings stay as they are
    merge_json "$(opencode_config "$OCG")" '.plugins = ((.plugins // []) as $e | $e + (["oh-my-opencode-slim@latest", "cc-safety-net", "@tarquinen/opencode-dcp@latest", "@dietrichgebert/ponytail@latest"] - $e))'
  fi
fi

if [ "$OUT_FORMAT" -eq 5 ] || [ "$OUT_FORMAT" -eq 7 ] || [ "$OUT_FORMAT" -eq 12 ]; then
  if [ "$OUT_FORMAT" -eq 5 ]; then
    DEST_DIR="$TARGET_PATH/.agents/skills"
    AGENT_NAME="Antigravity & Codex"
  elif [ "$OUT_FORMAT" -eq 12 ]; then
    DEST_DIR="$TARGET_PATH/.claude/skills"
    AGENT_NAME="OpenCode"
  else
    DEST_DIR="$TARGET_PATH/.claude/skills"
    AGENT_NAME="Claude Code"
  fi
  mkdir -p "$DEST_DIR"
  echo -e "\n${BLUE}Installing selected skills to $AGENT_NAME local directory: $DEST_DIR...${NC}"

  for skill in "${SELECTED_SKILLS[@]}"; do
    echo -e "${GREEN}Copying $skill to $DEST_DIR/$skill...${NC}"
    rm -rf "$DEST_DIR/$skill"
    cp -R "$SCRIPT_DIR/$skill" "$DEST_DIR/"
  done
  echo -e "${GREEN}[Success] Skills successfully installed into $DEST_DIR!${NC}"
elif [ "$OUT_FORMAT" -eq 6 ] || [ "$OUT_FORMAT" -eq 8 ] || [ "$OUT_FORMAT" -eq 11 ] || [ "$OUT_FORMAT" -eq 13 ]; then
  if [ "$OUT_FORMAT" -eq 6 ]; then
    DEST_DIR_CONFIG="$HOME/.gemini/config/skills"
    AGENT_NAME="Antigravity"
  elif [ "$OUT_FORMAT" -eq 11 ]; then
    DEST_DIR_CONFIG="$HOME/.agents/skills"
    AGENT_NAME="Codex"
  elif [ "$OUT_FORMAT" -eq 13 ]; then
    DEST_DIR_CONFIG="$HOME/.claude/skills"
    AGENT_NAME="OpenCode"
  else
    DEST_DIR_CONFIG="$HOME/.claude/skills"
    AGENT_NAME="Claude Code"
  fi

  mkdir -p "$DEST_DIR_CONFIG"

  echo -e "\n${BLUE}Installing selected skills to $AGENT_NAME global directory...${NC}"

  for skill in "${SELECTED_SKILLS[@]}"; do
    echo -e "${GREEN}Copying $skill to global config directory...${NC}"
    rm -rf "$DEST_DIR_CONFIG/$skill"
    cp -R "$SCRIPT_DIR/$skill" "$DEST_DIR_CONFIG/"
  done
  echo -e "${GREEN}[Success] Skills successfully installed globally into $DEST_DIR_CONFIG!${NC}"
else
  DEST_PATH="$TARGET_PATH/$OUT_FILE"
  DEST_DIR="$(dirname "$DEST_PATH")"

  # Create output directory if it doesn't exist (e.g. .github/)
  mkdir -p "$DEST_DIR"

  # Compile selected rules
  echo -e "\n${BLUE}Compiling selected rules into $DEST_PATH...${NC}"

  # The bundle replaces the whole file. Numbered so a later run cannot overwrite the first backup
  if [ -s "$DEST_PATH" ]; then
    n=1
    while [ -e "$DEST_PATH.bak-$n" ]; do n=$((n + 1)); done
    BUNDLE_BACKUP="$DEST_PATH.bak-$n"
    if ! cp -p "$DEST_PATH" "$BUNDLE_BACKUP"; then
      echo -e "${RED}[Error] Could not back up $DEST_PATH; left unchanged.${NC}"
      exit 1
    fi
    echo -e "${YELLOW}Existing $OUT_FILE saved as $BUNDLE_BACKUP${NC}"
  fi

  # Start writing to destination file
  echo "# Custom Flutter AI Coding Skills" > "$DEST_PATH"
  echo "# Generated on $(date)" >> "$DEST_PATH"
  printf -- "# Enforcing project design, routing, architecture and commit standards\n\n" >> "$DEST_PATH"

  for skill in "${SELECTED_SKILLS[@]}"; do
    SKILL_FILE="$SCRIPT_DIR/$skill/SKILL.md"
    echo -e "${GREEN}Adding $skill...${NC}"
    echo -e "\n---" >> "$DEST_PATH"
    cat "$SKILL_FILE" >> "$DEST_PATH"
    echo -e "\n" >> "$DEST_PATH"
  done

  echo -e "${GREEN}[Success] Skills successfully bundled and written to $DEST_PATH!${NC}"

  # Codex stops reading AGENTS.md after project_doc_max_bytes (32 KiB by default)
  if [ "$OUT_FORMAT" -eq 9 ] && [ "$(wc -c < "$DEST_PATH")" -gt 32768 ]; then
    echo -e "${YELLOW}[Warning] $OUT_FILE is larger than 32 KiB. Codex truncates it by default; use option 5 or 11 (skill folders) or raise project_doc_max_bytes in ~/.codex/config.toml.${NC}"
  fi
fi

# Claude Code subagents (agents/) use Claude-only frontmatter (model aliases, mcpServers); offered only for Claude Code targets 7 and 8
if [[ "$OUT_FORMAT" =~ ^(7|8)$ ]] && [ -d "$SCRIPT_DIR/agents" ]; then
  if [ "$OUT_FORMAT" -eq 7 ]; then AGENTS_DEST="$TARGET_PATH/.claude/agents"; else AGENTS_DEST="$HOME/.claude/agents"; fi
  echo ""
  read -p "  Install the cheap workflow-worker subagent (Haiku, for Workflow scripts)? (y/n, default: $DEF_GENERIC): " INC_WORKER
  INC_WORKER="${INC_WORKER:-$DEF_GENERIC}"
  read -p "  Install the codebase-memory subagents (needs codebase-memory-mcp)? (y/n, default: $DEF_CBM): " INC_CBM
  INC_CBM="${INC_CBM:-$DEF_CBM}"
  { [[ "$INC_WORKER" =~ ^[Yy]$ ]] || [[ "$INC_CBM" =~ ^[Yy]$ ]]; } && mkdir -p "$AGENTS_DEST"
  [[ "$INC_WORKER" =~ ^[Yy]$ ]] && cp "$SCRIPT_DIR/agents/workflow-worker.md" "$AGENTS_DEST/" && echo -e "${GREEN}Installed workflow-worker to $AGENTS_DEST${NC}"
  [[ "$INC_CBM" =~ ^[Yy]$ ]] && cp "$SCRIPT_DIR"/agents/codebase-memory*.md "$AGENTS_DEST/" && echo -e "${GREEN}Installed codebase-memory agents to $AGENTS_DEST${NC}"
fi

# Codex custom agents: cheap workers on gpt-6-luna plus the codebase-memory agents; the orchestrator model is the user's choice
if [ "$OUT_FORMAT" -eq 11 ] && [ -d "$SCRIPT_DIR/codex-agents" ]; then
  echo ""
  read -p "  Install the cheap workflow-worker agent (gpt-6-luna) for Codex? (y/n, default: $DEF_GENERIC): " INC_CODEX_WORKER
  INC_CODEX_WORKER="${INC_CODEX_WORKER:-$DEF_GENERIC}"
  read -p "  Install the codebase-memory agents for Codex (gpt-6-luna, needs codebase-memory-mcp)? (y/n, default: $DEF_CBM): " INC_CODEX_CBM
  INC_CODEX_CBM="${INC_CODEX_CBM:-$DEF_CBM}"
  read -p "  Orchestrator model in config.toml: 1 keep, 2 gpt-6.2-sol, 3 gpt-6.3-astra (default: 2): " CODEX_ORCH
  CODEX_ORCH="${CODEX_ORCH:-2}"
  if [[ "$INC_CODEX_WORKER" =~ ^[Yy]$ || "$INC_CODEX_CBM" =~ ^[Yy]$ ]]; then
    install_codex_agents "$INC_CODEX_WORKER" "$INC_CODEX_CBM"
  fi
  case $CODEX_ORCH in
    2) set_codex_model gpt-6.2-sol ;;
    3) set_codex_model gpt-6.3-astra ;;
    1) ;;
    *) echo -e "${YELLOW}  Unknown choice; orchestrator model left unchanged${NC}" ;;
  esac
fi

# Claude Code rules: a managed block in CLAUDE.md (project for 7, ~/.claude for 8), replaced on every run
if [[ "$OUT_FORMAT" =~ ^(7|8)$ ]] && [ -d "$SCRIPT_DIR/claude-md" ]; then
  read -p "  Add the recommended Claude Code rules (workflow agents, no polling, session handoff) to CLAUDE.md? (y/n, default: $DEF_GENERIC): " INC_RULES
  INC_RULES="${INC_RULES:-$DEF_GENERIC}"
  if [[ "$INC_RULES" =~ ^[Yy]$ ]]; then
    if [ "$OUT_FORMAT" -eq 7 ]; then RULES_FILE="$TARGET_PATH/CLAUDE.md"; else RULES_FILE="$HOME/.claude/CLAUDE.md"; fi
    {
      # The workflow rules only make sense when the workflow-worker agent exists
      if [ -f "$(dirname "$RULES_FILE")/agents/workflow-worker.md" ] || [ -f "$TARGET_PATH/.claude/agents/workflow-worker.md" ] || [ -f "$HOME/.claude/agents/workflow-worker.md" ]; then
        cat "$SCRIPT_DIR/claude-md/workflows.md"
        echo
      fi
      cat "$SCRIPT_DIR/claude-md/handoff.md"
    } | write_rules_block "$RULES_FILE"
  fi
fi

# Codex, OpenCode and Antigravity: tool-neutral rules in the instruction file each one always loads
if [[ "$OUT_FORMAT" =~ ^(5|6|9|11|12|13)$ ]] && [ -f "$SCRIPT_DIR/agents-md/rules.md" ]; then
  CLAUDE_FALLBACK=""
  case $OUT_FORMAT in
    6) RULES_FILE="$HOME/.gemini/GEMINI.md" ;;
    11) RULES_FILE="${CODEX_HOME:-$HOME/.codex}/AGENTS.md" ;;
    12) RULES_FILE="$TARGET_PATH/AGENTS.md"; CLAUDE_FALLBACK="$TARGET_PATH/CLAUDE.md" ;;
    13) RULES_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/opencode/AGENTS.md"; CLAUDE_FALLBACK="$HOME/.claude/CLAUDE.md" ;;
    *) RULES_FILE="$TARGET_PATH/AGENTS.md" ;;
  esac
  # OpenCode reads CLAUDE.md only while AGENTS.md is missing, so creating one would hide the user's rules
  if [ -n "$CLAUDE_FALLBACK" ] && [ ! -f "$RULES_FILE" ] && [ -s "$CLAUDE_FALLBACK" ]; then
    RULES_FILE="$CLAUDE_FALLBACK"
  fi
  read -p "  Add the recommended rules (concise output, no polling, session handoff) to $RULES_FILE? (y/n, default: $DEF_GENERIC): " INC_RULES
  INC_RULES="${INC_RULES:-$DEF_GENERIC}"
  if [[ "$INC_RULES" =~ ^[Yy]$ ]]; then
    if [ "$RULES_FILE" = "$CLAUDE_FALLBACK" ] && grep -qxF "$RULES_BEGIN" "$RULES_FILE"; then
      echo -e "${GREEN}  $RULES_FILE already has a rules block, which OpenCode reads; left unchanged${NC}"
    else
      {
        cat "$SCRIPT_DIR/agents-md/rules.md"
        # The subagent rules only make sense when a Codex agent is installed
        if [ "$OUT_FORMAT" -eq 11 ] && { [ -f "$CODEX_AGENTS_DIR/workflow-worker.toml" ] || [ -f "$CODEX_AGENTS_DIR/codebase-memory.toml" ]; }; then
          echo
          cat "$SCRIPT_DIR/agents-md/codex-subagents.md"
        fi
      } | write_rules_block "$RULES_FILE"
    fi
    ignore_handoff_file
  fi
fi

echo ""

# 4. Keep generated code out of the agent's context.
# Patterns live in ignore-patterns.txt and are written in each harness's native format.



PATTERNS_JSON="$(read_patterns | jq -R . | jq -s . 2>/dev/null)"

echo -e "${BOLD}4. Generated Code Exclusions${NC}"
read -p "Write ignore rules so agents skip generated files (*.g.dart, *.freezed.dart, build/, ...)? (y/n, default: $DEF_FLUTTER): " CONF_EXCLUSIONS
CONF_EXCLUSIONS="${CONF_EXCLUSIONS:-$DEF_FLUTTER}"

if [[ "$CONF_EXCLUSIONS" =~ ^[Yy]$ ]]; then
  # ripgrep honors .ignore (but git does not), covering search tools in most harnesses
  # A global install (target = $HOME) must not drop a catch-all .ignore into the home directory
  [ "$TARGET_PATH" != "$HOME" ] && write_ignore_file "$TARGET_PATH/.ignore"

  case $OUT_FORMAT in
    1) write_ignore_file "$TARGET_PATH/.cursorignore" ;;
    2) write_ignore_file "$TARGET_PATH/.codeiumignore" ;;
    3) write_ignore_file "$TARGET_PATH/.clineignore" ;;
    5|6)
      write_ignore_file "$TARGET_PATH/.geminiignore"
      # Option 5 is shared with Codex; only touch the global Antigravity settings when Antigravity is set up
      if [ "$OUT_FORMAT" -eq 6 ] || [ -d "$HOME/.gemini" ]; then
        merge_json "$HOME/.gemini/antigravity-cli/settings.json" \
          '.ignorePatterns = ((.ignorePatterns // []) as $e | $e + ($p - $e)) | .verbosity //= "low"' \
          --argjson p "$PATTERNS_JSON"
      fi
      ;;
    7|8|10)
      # Deny rules block the Read tool outright, not just search
      merge_json "$TARGET_PATH/.claude/settings.json" \
        '.permissions.deny = ((.permissions.deny // []) as $e | $e + (($p | map("Read(" + . + ")")) - $e))' \
        --argjson p "$PATTERNS_JSON"
      ;;
    9|12|13)
      OC_DIR="$TARGET_PATH"
      [ "$OUT_FORMAT" -eq 13 ] && OC_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
      mkdir -p "$OC_DIR"
      # OpenCode wildcards treat * as any characters; add a root-relative variant for top-level matches
      # Existing rules (including "*") keep their values; only missing patterns are added as deny
      if OC_FILE="$(opencode_config "$OC_DIR")"; then
        merge_json "$OC_FILE" \
          '.permission.read = ((.permission.read // {} | if type == "string" then {"*": .} else . end) as $e | {"*": "allow"} + $e + ([$p[] | gsub("\\*\\*"; "*") | ., ltrimstr("*/")] | map({(.): "deny"}) | add | with_entries(select(.key as $k | $e | has($k) | not))))' \
          --argjson p "$PATTERNS_JSON"
      fi
      ;;
  esac
fi

echo ""

# 5. Dart MCP server and format-on-edit hook
echo -e "${BOLD}5. Dart Tooling${NC}"
read -p "Configure the official Dart MCP server (analyze, runtime errors, widget tree, hot reload)? (y/n, default: $DEF_FLUTTER): " CONF_MCP
CONF_MCP="${CONF_MCP:-$DEF_FLUTTER}"

if [[ "$CONF_MCP" =~ ^[Yy]$ ]]; then
  if ! command -v dart &>/dev/null; then
    echo -e "${YELLOW}  [Note] dart is not on PATH; the server will start once the Dart/Flutter SDK is installed.${NC}"
  fi
  OPENCODE_MCP_FILTER='.mcp["dart-mcp-server"] //= {"type": "local", "command": ["dart", "mcp-server"], "enabled": true}'
  print_codex_mcp() {
    echo -e "${YELLOW}  [Manual] Codex: add to ~/.codex/config.toml:${NC}"
    echo '    [mcp_servers.dart-mcp-server]'
    echo '    command = "dart"'
    echo '    args = ["mcp-server"]'
  }

  case $OUT_FORMAT in
    1)
      merge_json "$TARGET_PATH/.cursor/mcp.json" \
        '.mcpServers["dart-mcp-server"] //= {"command": "dart", "args": ["mcp-server"]}'
      ;;
    7|10)
      merge_json "$TARGET_PATH/.mcp.json" \
        '.mcpServers["dart-mcp-server"] //= {"command": "dart", "args": ["mcp-server"]}'
      ;;
    12)
      OC_FILE="$(opencode_config "$TARGET_PATH")" && merge_json "$OC_FILE" "$OPENCODE_MCP_FILTER"
      ;;
    13)
      echo -e "${YELLOW}  [Skipped] The Dart MCP server is project-only; global OpenCode is left unchanged. Add it with option 12 or 9 (per project).${NC}"
      ;;
    8)
      echo -e "${YELLOW}  [Skipped] The Dart MCP server is project-only; Claude Code global is left unchanged. Add it with option 7 (per project).${NC}"
      ;;
    9)
      # AGENTS.md serves both OpenCode (project opencode.json) and Codex (global TOML, left to the user)
      OC_FILE="$(opencode_config "$TARGET_PATH")" && merge_json "$OC_FILE" "$OPENCODE_MCP_FILTER"
      print_codex_mcp
      ;;
    5|6)
      # Antigravity reads MCP servers only from its global config (no per-project file).
      # Option 5 is shared with Codex; only touch Antigravity's config when Antigravity is set up.
      if [ "$OUT_FORMAT" -eq 6 ] || [ -d "$HOME/.gemini" ]; then
        merge_json "$HOME/.gemini/config/mcp_config.json" \
          '.mcpServers["dart-mcp-server"] //= {"command": "dart", "args": ["mcp-server"]}'
      fi
      if [ "$OUT_FORMAT" -eq 5 ]; then
        print_codex_mcp
      fi
      ;;
    11)
      print_codex_mcp
      ;;
    *)
      echo -e "${YELLOW}  [Manual] Add an MCP server in your IDE settings: command \"dart\", args [\"mcp-server\"]${NC}"
      ;;
  esac
fi

# Quick global: the Dart MCP server is project-only, so a global entry from an earlier run is removed
if [ "$MODE" = "2" ]; then
  case $OUT_FORMAT in
    8)
      if command -v claude &>/dev/null && claude mcp get dart-mcp-server &>/dev/null; then
        if claude mcp remove --scope user dart-mcp-server &>/dev/null; then
          echo -e "${GREEN}  Removed the global dart-mcp-server from Claude Code (project installs keep it)${NC}"
        else
          echo -e "${YELLOW}  [Manual] Run: claude mcp remove --scope user dart-mcp-server${NC}"
        fi
      fi
      ;;
    13)
      OCG_FILE="$(opencode_config "${XDG_CONFIG_HOME:-$HOME/.config}/opencode")"
      if [ -f "$OCG_FILE" ] && grep -q 'dart-mcp-server' "$OCG_FILE"; then
        remove_dart_json "$OCG_FILE" 'del(.mcp["dart-mcp-server"])'
      fi
      ;;
  esac
fi

# Claude Code only: format each .dart file the agent edits (generated files excluded)
if [[ "$OUT_FORMAT" =~ ^(7|8|10)$ ]]; then
  read -p "Add a Claude Code hook that runs dart format on every .dart file the agent edits? (y/n, default: $DEF_FLUTTER): " CONF_FORMAT
  CONF_FORMAT="${CONF_FORMAT:-$DEF_FLUTTER}"
  if [[ "$CONF_FORMAT" =~ ^[Yy]$ ]]; then
    FORMAT_CMD='f=$(jq -r ".tool_input.file_path // empty"); case "$f" in *.g.dart|*.freezed.dart|*.mocks.dart|*.gr.dart) ;; *.dart) dart format "$f" >/dev/null 2>&1 ;; esac; exit 0'
    merge_json "$TARGET_PATH/.claude/settings.json" \
      '.hooks.PostToolUse = ((.hooks.PostToolUse // []) | if any(.[]; any(.hooks[]?; .command == $cmd)) then . else . + [{"matcher": "Edit|Write|MultiEdit", "hooks": [{"type": "command", "command": $cmd}]}] end)' \
      --arg cmd "$FORMAT_CMD"
  fi
fi

echo ""
echo -e "${GREEN}${BOLD}Setup completed successfully! Happy agentic coding!${NC}"
