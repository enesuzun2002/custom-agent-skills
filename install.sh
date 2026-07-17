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

echo -e "${CYAN}${BOLD}===================================================${NC}"
echo -e "${CYAN}${BOLD}   Flutter Custom AI Skills Installer & Bundler    ${NC}"
echo -e "${CYAN}${BOLD}===================================================${NC}"
echo ""

# Verify we have the skills directories
SKILLS=("riverpod-app-architecture" "getx-modelhelper-architecture" "forui-design" "material-design" "data-gorouter" "git-commit-standards" "token-efficiency" "karpathy-guidelines")
for skill in "${SKILLS[@]}"; do
  if [ "$skill" = "karpathy-guidelines" ]; then
    continue # Dynamic download, doesn't need to exist locally
  fi
  if [ ! -d "$SCRIPT_DIR/$skill" ]; then
    echo -e "${RED}[Error] Could not find skill directory: $skill under $SCRIPT_DIR${NC}"
    exit 1
  fi
done

# Ask for the target project path
echo -e "${BOLD}1. Target Project Path${NC}"
read -p "Enter the absolute path of the Flutter project you want to install skills into (default: current directory): " TARGET_PATH
TARGET_PATH="${TARGET_PATH:-$(pwd)}"

# Resolve target path to absolute path
TARGET_PATH="$(cd "$TARGET_PATH" &>/dev/null && pwd)"
if [ -z "$TARGET_PATH" ]; then
  echo -e "${RED}[Error] Invalid or non-existent directory path.${NC}"
  exit 1
fi

echo -e "${GREEN}Using target path: $TARGET_PATH${NC}"
echo ""

# Choose rules/skills to include
echo -e "${BOLD}2. Select Skills to Include${NC}"
echo -e "You can select skills one-by-one to customize this project."
echo -e "For example, you can include 'forui-design' in one project and skip it in another."
echo -e "Press [y] to include, [n] to skip."
echo ""

SELECTED_SKILLS=()

# 1. Riverpod App Architecture
read -p "  Include Riverpod App Architecture? (y/n, default: y): " INC_RIVERPOD
INC_RIVERPOD="${INC_RIVERPOD:-y}"
if [[ "$INC_RIVERPOD" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("riverpod-app-architecture")
fi

# 2. GetX & ModelHelper Architecture
read -p "  Include GetX & ModelHelper Architecture? (y/n, default: y): " INC_GETX
INC_GETX="${INC_GETX:-y}"
if [[ "$INC_GETX" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("getx-modelhelper-architecture")
fi

# 3. ForUI UI & Design System
read -p "  Include ForUI UI & Design System? (y/n, default: y): " INC_FORUI
INC_FORUI="${INC_FORUI:-y}"
if [[ "$INC_FORUI" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("forui-design")
fi

# 4. Material UI & Responsive Design (standard Material)
read -p "  Include Material UI & Responsive Design (standard Material)? (y/n, default: y): " INC_MATERIAL
INC_MATERIAL="${INC_MATERIAL:-y}"
if [[ "$INC_MATERIAL" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("material-design")
fi

# 5. Data, Routing & Networking (GoRouter, Dio, Hive)
read -p "  Include Data, Routing & Networking (GoRouter, Dio, Hive)? (y/n, default: y): " INC_DATA
INC_DATA="${INC_DATA:-y}"
if [[ "$INC_DATA" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("data-gorouter")
fi

# 6. Git Commit Standards
read -p "  Include Git Commit Standards? (y/n, default: y): " INC_GIT
INC_GIT="${INC_GIT:-y}"
if [[ "$INC_GIT" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("git-commit-standards")
fi

# 7. Token Efficiency & Command Wrapping (rtk)
read -p "  Include Token Efficiency & rtk Command Wrapping? (y/n, default: y): " INC_EFFICIENCY
INC_EFFICIENCY="${INC_EFFICIENCY:-y}"
if [[ "$INC_EFFICIENCY" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("token-efficiency")
fi

# 8. Karpathy Guidelines
read -p "  Include Andrej Karpathy's AI Coding Guidelines? (y/n, default: y): " INC_KARPATHY
INC_KARPATHY="${INC_KARPATHY:-y}"
if [[ "$INC_KARPATHY" =~ ^[Yy]$ ]]; then
  SELECTED_SKILLS+=("karpathy-guidelines")
fi

if [ ${#SELECTED_SKILLS[@]} -eq 0 ]; then
  echo -e "${YELLOW}[Warning] No skills selected. Exiting without changes.${NC}"
  exit 0
fi

echo ""

# Choose configuration output format
echo -e "${BOLD}3. Choose Output Configuration Format${NC}"
echo "  [1] .cursorrules (Cursor IDE)"
echo "  [2] .windsurfrules (Windsurf IDE)"
echo "  [3] .clinerules (Cline, Roo Code)"
echo "  [4] .github/copilot-instructions.md (GitHub Copilot)"
echo "  [5] .agents/skills/ (Antigravity IDE - Local Project)"
echo "  [6] ~/.gemini/config/skills/ (Antigravity Global - CLI & IDE)"
echo "  [7] .claude/skills/ (Claude Code & OpenCode - Local Project)"
echo "  [8] ~/.claude/skills/ (Claude Code & OpenCode - Global)"
echo "  [9] AGENTS.md (OpenCode)"
echo "  [10] CLAUDE.md (Claude Code)"
read -p "Select format (1-10, default: 1): " OUT_FORMAT
OUT_FORMAT="${OUT_FORMAT:-1}"

OUT_FILE=""
case $OUT_FORMAT in
  1)
    OUT_FILE=".cursorrules"
    ;;
  2)
    OUT_FILE=".windsurfrules"
    ;;
  3)
    OUT_FILE=".clinerules"
    ;;
  4)
    OUT_FILE=".github/copilot-instructions.md"
    ;;
  5)
    OUT_FILE=".agents"
    ;;
  6)
    OUT_FILE="global-agents"
    ;;
  7)
    OUT_FILE=".claude"
    ;;
  8)
    OUT_FILE="global-claude"
    ;;
  9)
    OUT_FILE="AGENTS.md"
    ;;
  10)
    OUT_FILE="CLAUDE.md"
    ;;
  *)
    echo -e "${RED}[Error] Invalid option selected.${NC}"
    exit 1
    ;;
esac

if [ "$OUT_FORMAT" -eq 5 ] || [ "$OUT_FORMAT" -eq 7 ]; then
  if [ "$OUT_FORMAT" -eq 5 ]; then
    DEST_DIR="$TARGET_PATH/.agents/skills"
    AGENT_NAME="Antigravity"
  else
    DEST_DIR="$TARGET_PATH/.claude/skills"
    AGENT_NAME="Claude Code & OpenCode"
  fi
  mkdir -p "$DEST_DIR"
  echo -e "\n${BLUE}Installing selected skills to $AGENT_NAME local directory: $DEST_DIR...${NC}"
  
  for skill in "${SELECTED_SKILLS[@]}"; do
    if [ "$skill" = "karpathy-guidelines" ]; then
      echo -e "${GREEN}Downloading $skill from public repo...${NC}"
      mkdir -p "$DEST_DIR/$skill"
      printf -- "---\nname: karpathy-guidelines\ndescription: Enforce Andrej Karpathy's guidelines to reduce common AI coding mistakes.\n---\n\n" > "$DEST_DIR/$skill/SKILL.md"
      if command -v curl &>/dev/null; then
        curl -sSL https://raw.githubusercontent.com/multica-ai/andrej-karpathy-skills/main/CLAUDE.md >> "$DEST_DIR/$skill/SKILL.md"
      else
        wget -qO- https://raw.githubusercontent.com/multica-ai/andrej-karpathy-skills/main/CLAUDE.md >> "$DEST_DIR/$skill/SKILL.md"
      fi
    else
      echo -e "${GREEN}Copying $skill to $DEST_DIR/$skill...${NC}"
      rm -rf "$DEST_DIR/$skill"
      cp -R "$SCRIPT_DIR/$skill" "$DEST_DIR/"
    fi
  done
  echo -e "${GREEN}[Success] Skills successfully installed into $DEST_DIR!${NC}"
elif [ "$OUT_FORMAT" -eq 6 ] || [ "$OUT_FORMAT" -eq 8 ]; then
  if [ "$OUT_FORMAT" -eq 6 ]; then
    DEST_DIR_CONFIG="$HOME/.gemini/config/skills"
    AGENT_NAME="Antigravity"
  else
    DEST_DIR_CONFIG="$HOME/.claude/skills"
    AGENT_NAME="Claude Code & OpenCode"
  fi
  
  mkdir -p "$DEST_DIR_CONFIG"
  
  echo -e "\n${BLUE}Installing selected skills to $AGENT_NAME global directory...${NC}"
  
  for skill in "${SELECTED_SKILLS[@]}"; do
    if [ "$skill" = "karpathy-guidelines" ]; then
      echo -e "${GREEN}Downloading $skill from public repo...${NC}"
      mkdir -p "$DEST_DIR_CONFIG/$skill"
      printf -- "---\nname: karpathy-guidelines\ndescription: Enforce Andrej Karpathy's guidelines to reduce common AI coding mistakes.\n---\n\n" > "$DEST_DIR_CONFIG/$skill/SKILL.md"
      if command -v curl &>/dev/null; then
        curl -sSL https://raw.githubusercontent.com/multica-ai/andrej-karpathy-skills/main/CLAUDE.md >> "$DEST_DIR_CONFIG/$skill/SKILL.md"
      else
        wget -qO- https://raw.githubusercontent.com/multica-ai/andrej-karpathy-skills/main/CLAUDE.md >> "$DEST_DIR_CONFIG/$skill/SKILL.md"
      fi
    else
      echo -e "${GREEN}Copying $skill to global config directory...${NC}"
      rm -rf "$DEST_DIR_CONFIG/$skill"
      cp -R "$SCRIPT_DIR/$skill" "$DEST_DIR_CONFIG/"
    fi
  done
  echo -e "${GREEN}[Success] Skills successfully installed globally into $DEST_DIR_CONFIG!${NC}"
else
  DEST_PATH="$TARGET_PATH/$OUT_FILE"
  DEST_DIR="$(dirname "$DEST_PATH")"

  # Create output directory if it doesn't exist (e.g. .github/)
  mkdir -p "$DEST_DIR"

  # Compile selected rules
  echo -e "\n${BLUE}Compiling selected rules into $DEST_PATH...${NC}"

  # Start writing to destination file
  echo "# Custom Flutter AI Coding Skills" > "$DEST_PATH"
  echo "# Generated on $(date)" >> "$DEST_PATH"
  printf -- "# Enforcing project design, routing, architecture and commit standards\n\n" >> "$DEST_PATH"

  for skill in "${SELECTED_SKILLS[@]}"; do
    if [ "$skill" = "karpathy-guidelines" ]; then
      echo -e "${GREEN}Downloading $skill from public repo...${NC}"
      echo -e "\n---" >> "$DEST_PATH"
      echo -e "# Andrej Karpathy's AI Coding Guidelines\n" >> "$DEST_PATH"
      if command -v curl &>/dev/null; then
        curl -sSL https://raw.githubusercontent.com/multica-ai/andrej-karpathy-skills/main/CLAUDE.md >> "$DEST_PATH"
      else
        wget -qO- https://raw.githubusercontent.com/multica-ai/andrej-karpathy-skills/main/CLAUDE.md >> "$DEST_PATH"
      fi
      echo -e "\n" >> "$DEST_PATH"
    else
      SKILL_FILE="$SCRIPT_DIR/$skill/SKILL.md"
      echo -e "${GREEN}Adding $skill...${NC}"
      echo -e "\n---" >> "$DEST_PATH"
      cat "$SKILL_FILE" >> "$DEST_PATH"
      echo -e "\n" >> "$DEST_PATH"
    fi
  done

  echo -e "${GREEN}[Success] Skills successfully bundled and written to $DEST_PATH!${NC}"
fi

echo ""

# 4. Optional: Install Git Commit Hook
if [[ " ${SELECTED_SKILLS[*]} " == *" git-commit-standards "* ]]; then
  echo -e "${BOLD}4. Git Commit Hook Installation${NC}"
  read -p "Would you like to install a local Git hook in the target project to enforce lowercase, feature-scoped commit messages? (y/n, default: n): " INSTALL_HOOK
  INSTALL_HOOK="${INSTALL_HOOK:-n}"
  
  if [[ "$INSTALL_HOOK" =~ ^[Yy]$ ]]; then
    if [ ! -d "$TARGET_PATH/.git" ]; then
      echo -e "${YELLOW}[Warning] Target path is not a Git repository. Skipping Git hook setup.${NC}"
    else
      HOOK_PATH="$TARGET_PATH/.git/hooks/commit-msg"
      echo -e "${BLUE}Installing Git commit hook to $HOOK_PATH...${NC}"
      
      cat << 'EOF' > "$HOOK_PATH"
#!/usr/bin/env bash

# Commit message validator for custom-flutter-skills Git Commit Standards
COMMIT_MSG_FILE="$1"
COMMIT_MSG=$(cat "$COMMIT_MSG_FILE")

# Allow merge commits, branch checkouts, or empty commits
if [[ "$COMMIT_MSG" =~ ^Merge.* ]] || [[ "$COMMIT_MSG" =~ ^Revert.* ]] || [ -z "$COMMIT_MSG" ]; then
  exit 0
fi

# Strict Regex: <feature-name>: <short-descriptive-imperative-action>
# Must be all lowercase, starting with a scope, followed by colon, space, then action
# Must not start with feat/fix/chore/docs/test/refactor etc. in conventional style
# Format check: scope must be lowercase, description must be lowercase
PATTERN="^[a-z0-9_-]+: [a-z0-9_ -]+$"

if [[ ! "$COMMIT_MSG" =~ $PATTERN ]]; then
  echo -e "\033[0;31m[Error] Commit message does not meet the Git Commit Standards!\033[0m"
  echo -e "Your message: \033[1m$COMMIT_MSG\033[0m"
  echo -e "Expected format: \033[0;32m<feature-name>: <short-descriptive-imperative-action>\033[0m"
  echo -e "Casing rule: \033[0;33mEverything must be completely LOWERCASE.\033[0m"
  echo -e "Verb rule: \033[0;33mUse lowercase imperative verbs (e.g. 'add support', not 'added support').\033[0m"
  echo -e "Conventional commit prefixes (feat:, fix:, chore:, docs:) are \033[0;31mstrictly forbidden\033[0m."
  echo ""
  echo -e "Examples of CORRECT messages:"
  echo -e "  - \033[0;32mauthentication: add biometric login support\033[0m"
  echo -e "  - \033[0;32mworker-profile: fix availability calculation overlap\033[0m"
  echo -e "  - \033[0;32mcore: upgrade dio client interceptors\033[0m"
  exit 1
fi
EOF
      
      chmod +x "$HOOK_PATH"
      echo -e "${GREEN}[Success] Git hook installed at $HOOK_PATH! Your commits will now be validated automatically.${NC}"
    fi
  fi
fi

# 5. Optional: Lock Down Global Exclusions for Antigravity IDE
echo -e "${BOLD}5. Antigravity IDE Global Exclusions${NC}"
read -p "Would you like to configure global ignore patterns in ~/.gemini/antigravity-cli/settings.json? (y/n, default: y): " CONF_EXCLUSIONS
CONF_EXCLUSIONS="${CONF_EXCLUSIONS:-y}"

if [[ "$CONF_EXCLUSIONS" =~ ^[Yy]$ ]]; then
  CONFIG_DIR="$HOME/.gemini/antigravity-cli"
  CONFIG_FILE="$CONFIG_DIR/settings.json"
  echo -e "${BLUE}Configuring global exclusions in $CONFIG_FILE...${NC}"
  
  # Ensure the directory exists
  mkdir -p "$CONFIG_DIR"
  
  # Copy the config file directly from repository
  if cp "$SCRIPT_DIR/antigravity-settings.json" "$CONFIG_FILE"; then
    echo -e "${GREEN}[Success] Global exclusions configured successfully!${NC}"
  else
    echo -e "${RED}[Error] Failed to copy global exclusions file to $CONFIG_FILE${NC}"
  fi
fi

echo ""
echo -e "${GREEN}${BOLD}Setup completed successfully! Happy Fluttering!${NC}"

